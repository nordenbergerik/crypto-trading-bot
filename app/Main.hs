module Main (main) where

import qualified Bot

main :: IO ()
main = do
    putStrLn "Live trading or backtesting? (l/b)"
    choice <- getLine
    case choice of
        "l" -> Bot.runLiveTrading
        "b" -> Bot.runBacktest
        _ -> putStrLn "Invalid choice. Please enter 'l' for live trading or 'b' for backtesting."
