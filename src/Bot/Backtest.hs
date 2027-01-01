-- | Running the strategy on historical prices.
module Bot.Backtest (BacktestReport(..), runBacktest, simulate) where

import qualified Data.List as List
import Data.List.NonEmpty (NonEmpty, nonEmpty)
import qualified Data.List.NonEmpty as NonEmpty

import Bot.Config (historicalDataPath, initialBalance)
import Bot.Engine (StepResult (..), TradingState (..), initialState, processPrice)
import Bot.HistoricalData (loadCandles)
import Bot.ROI (buyAndHoldROI, portfolioROI)
import Bot.Types (BTCPrice, Candle (..), Portfolio)

data BacktestReport = BacktestReport
    { finalPortfolio :: Portfolio
    , botROI :: Maybe Double
    , holdROI :: Maybe Double  -- ^ Buying at the first price and never selling
    } deriving (Show, Eq)

-- | Backtest on the bundled data and print how the bot did against buy and hold.
runBacktest :: IO ()
runBacktest = do
    loaded <- loadCandles historicalDataPath
    case loaded of
        Left err -> putStrLn $ "Error reading BTC data: " ++ show err
        Right candles -> case nonEmpty (map closePrice candles) of
            Nothing -> putStrLn $ "No valid candles found in " ++ historicalDataPath
            Just prices -> putStrLn $ formatReport (length prices) (simulate prices)

-- | Trade through the prices, given oldest first. Both ROIs are measured from
-- the same prices so that they are comparable.
simulate :: NonEmpty BTCPrice -> BacktestReport
simulate prices = BacktestReport
    { finalPortfolio = endPortfolio
    , botROI = portfolioROI initialBalance lastPrice endPortfolio
    , holdROI = buyAndHoldROI (NonEmpty.head prices) lastPrice
    }
  where
    lastPrice = NonEmpty.last prices
    endPortfolio = portfolio (List.foldl' step initialState prices)
    step state price = stepState (processPrice state price)

formatReport :: Int -> BacktestReport -> String
formatReport candleCount report = unlines
    [ ""
    , "=== Simulation Complete ==="
    , "Candles processed: " ++ show candleCount
    , "Buy and hold ROI (%): " ++ formatROI (holdROI report)
    , "Trading bot ROI (%): " ++ formatROI (botROI report)
    ]
  where
    formatROI = maybe "n/a" show
