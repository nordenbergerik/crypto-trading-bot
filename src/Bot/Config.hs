-- | Settings shared by live trading and backtesting, so both modes always run
-- the same strategy from the same starting point.
module Bot.Config (initialBalance, smaPeriod, historicalDataPath) where

import Bot.Types (Balance)

-- | Simulated USDT available when the bot starts.
initialBalance :: Balance
initialBalance = 1000000

-- | Number of prices in the simple moving average (SMA): trades in live mode,
-- hourly candles in a backtest.
smaPeriod :: Int
smaPeriod = 20

-- | Hourly BTC/USDT candles, relative to the project root.
historicalDataPath :: FilePath
historicalDataPath = "data/BTCUSDT_Binance_futures_UM_hour.csv"
