-- | Entry points for the two modes the bot can run in.
module Bot (runLiveTrading, runBacktest) where

import Bot.Backtest (runBacktest)
import Bot.LiveTrading (runLiveTrading)
