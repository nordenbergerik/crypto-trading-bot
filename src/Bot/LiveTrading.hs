-- | Simulated trading on live Binance prices. No real orders are placed.
module Bot.LiveTrading (runLiveTrading) where

import Control.Concurrent.Async (race_)
import Control.Concurrent.STM (TQueue, atomically, newTQueueIO, readTQueue)

import Bot.BinanceStream (streamTrades)
import Bot.Config (initialBalance)
import Bot.Engine (StepResult (..), TradingState (..), initialState, processPrice)
import Bot.ROI (portfolioROI)
import Bot.Types (BTCPrice, Portfolio (..), TradeTick (..), formatBalance, formatPrice)

-- | Trade until interrupted. If the connection fails, 'race_' stops the
-- trading loop and rethrows the error instead of waiting for prices forever.
runLiveTrading :: IO ()
runLiveTrading = do
    queue <- newTQueueIO
    race_ (streamTrades queue) (tradingLoop queue initialState)

tradingLoop :: TQueue TradeTick -> TradingState -> IO ()
tradingLoop queue state = do
    tick <- atomically $ readTQueue queue
    let price = tradePrice tick
        result = processPrice state price
    putStrLn $ formatStep price result
    tradingLoop queue (stepState result)

formatStep :: BTCPrice -> StepResult -> String
formatStep price (StepResult sma decision state) = unlines
    [ "Price: " ++ formatPrice price
    , "SMA: " ++ maybe "collecting prices" formatPrice sma
    , "Decision: " ++ show decision
    , "Balance: " ++ formatBalance (cashBalance newPortfolio)
    , "BTC in wallet: " ++ show (btcHeld newPortfolio)
    , "ROI (%): " ++ maybe "n/a" show (portfolioROI initialBalance price newPortfolio)
    ]
  where
    newPortfolio = portfolio state
