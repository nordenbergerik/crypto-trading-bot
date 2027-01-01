-- | The trading logic shared by live trading and backtesting. It is pure: the
-- two modes only differ in where prices come from and what they print.
module Bot.Engine
    ( TradingState(..)
    , StepResult(..)
    , initialState
    , processPrice
    ) where

import Data.Sequence (Seq, (|>))
import qualified Data.Sequence as Seq

import Bot.Accounting (applyDecision)
import Bot.Config (initialBalance, smaPeriod)
import Bot.Strategy (makeDecision, movingAverage)
import Bot.Types (BTCPrice, Decision (..), Portfolio (..))

data TradingState = TradingState
    { portfolio :: !Portfolio
    , recentPrices :: !(Seq BTCPrice)  -- ^ At most 'smaPeriod' prices, oldest first
    } deriving (Show, Eq)

-- | What happened when a price was processed.
data StepResult = StepResult
    { stepSMA :: !(Maybe BTCPrice)  -- ^ 'Nothing' until 'smaPeriod' prices have been seen
    , stepDecision :: !Decision
    , stepState :: !TradingState
    } deriving (Show, Eq)

initialState :: TradingState
initialState = TradingState (Portfolio initialBalance 0) Seq.empty

-- | Feed one price to the bot: update the SMA, decide, and trade.
-- The bot holds until it has enough prices for a full SMA.
processPrice :: TradingState -> BTCPrice -> StepResult
processPrice (TradingState currentPortfolio previousPrices) price =
    StepResult sma decision (TradingState newPortfolio prices)
  where
    allPrices = previousPrices |> price
    prices = Seq.drop (Seq.length allPrices - smaPeriod) allPrices

    sma | Seq.length prices < smaPeriod = Nothing
        | otherwise = movingAverage prices

    decision = case sma of
        Nothing -> Hold
        Just average -> makeDecision price average currentPortfolio

    newPortfolio = applyDecision price decision currentPortfolio
