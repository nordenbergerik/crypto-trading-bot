-- | Live market data from Binance.
module Bot.BinanceStream (streamTrades) where

import Control.Concurrent.STM (TQueue, atomically, writeTQueue)
import Control.Monad (forever)
import Data.Aeson (eitherDecodeStrict)
import Network.WebSockets (receiveData)
import System.IO (hPutStrLn, stderr)
import Wuss (runSecureClient)

import Bot.Types (TradeTick)

-- | Connect to Binance and push every BTC/USDT trade onto the queue.
--
-- Runs until the connection fails, in which case it throws. Messages that are
-- not valid trades are logged and skipped.
streamTrades :: TQueue TradeTick -> IO ()
streamTrades queue = do
    let host = "stream.binance.com"
        port = 9443
        path = "/ws/btcusdt@trade"

    putStrLn "Connecting to Binance..."
    runSecureClient host port path $ \connection -> do
        putStrLn "Connected!"
        forever $ do
            message <- receiveData connection
            case eitherDecodeStrict message of
                Right tick -> atomically $ writeTQueue queue tick
                Left err -> hPutStrLn stderr $ "Skipping unexpected Binance message: " ++ err
