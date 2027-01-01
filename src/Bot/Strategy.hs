-- | Trading signals based on simple moving averages (SMA).
--
-- All price sequences are ordered from oldest to newest.
module Bot.Strategy
    ( movingAverage
    , makeDecision
    , slidingMovingAverage
    , movingAverageCrossoverStrategy
    ) where

import Data.Sequence (Seq)
import qualified Data.Sequence as Seq

import Bot.Types (Balance (..), BTCHeld, BTCPrice (..), Decision (..), Portfolio (..))

-- | Average of all the given prices, or 'Nothing' if there are none.
movingAverage :: Seq BTCPrice -> Maybe BTCPrice
movingAverage prices
    | Seq.null prices = Nothing
    | otherwise = Just (sum prices / fromIntegral (Seq.length prices))

-- | The strategy the bot runs: buy while the price is above the SMA and we can
-- afford one BTC, sell while it is below and we have one to sell.
makeDecision :: BTCPrice -> BTCPrice -> Portfolio -> Decision
makeDecision price sma (Portfolio cash held)
    | price > sma && canAfford cash price = Buy
    | price < sma && hasBTC held = Sell
    | otherwise = Hold

canAfford :: Balance -> BTCPrice -> Bool
canAfford (Balance cash) (BTCPrice price) = cash >= price

hasBTC :: BTCHeld -> Bool
hasBTC = (> 0)

-- | The SMA of every full window of the given size. Empty if there are fewer
-- prices than that, or if the size is not positive.
slidingMovingAverage :: Int -> Seq BTCPrice -> Seq BTCPrice
slidingMovingAverage windowSize prices
    | windowSize <= 0 = Seq.empty
    | otherwise = fmap average fullWindows
  where
    average window = sum window / fromIntegral windowSize
    fullWindows = Seq.fromList
        [ Seq.take windowSize (Seq.drop start prices)
        | start <- [0 .. Seq.length prices - windowSize]
        ]

-- | Alternative strategy, not used by the bot yet: buy when the short SMA
-- crosses above the long SMA, sell when it crosses below.
--
-- The short SMA normally has more values, because its first window fills up
-- sooner. Both end at the newest price, so the surplus oldest values are
-- dropped to line them up. There is one decision per pair of adjacent points.
movingAverageCrossoverStrategy :: Seq BTCPrice -> Seq BTCPrice -> Seq Decision
movingAverageCrossoverStrategy shortSMA longSMA =
    Seq.zipWith decide points (Seq.drop 1 points)
  where
    points = Seq.zip (keepNewest shortSMA) (keepNewest longSMA)
    keepNewest averages = Seq.drop (Seq.length averages - commonLength) averages
    commonLength = min (Seq.length shortSMA) (Seq.length longSMA)

    decide (previousShort, previousLong) (currentShort, currentLong)
        | previousShort <= previousLong && currentShort > currentLong = Buy
        | previousShort >= previousLong && currentShort < currentLong = Sell
        | otherwise = Hold
