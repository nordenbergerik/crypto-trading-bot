{-# LANGUAGE OverloadedStrings #-}

module HistoricalDataSpec (spec) where

import Data.Either (isLeft)
import qualified Data.Text as Text
import Test.Hspec

import Bot.HistoricalData (loadCandles, parseCandles)
import Bot.Types (Candle (..))

spec :: Spec
spec = do
    describe "parseCandles" $ do
        it "skips the headers, uses the close price and sorts oldest first" $
            parseCandles (Text.unlines
                [ "https://www.CryptoDataDownload.com"
                , "Unix,Date,Symbol,Open,High,Low,Close,Volume,Volume Base Asset,tradecount"
                , "2000,2020-01-01 01:00:00,BTCUSDT,10,40,5,20.5,1,1,1"
                , "1000,2020-01-01 00:00:00,BTCUSDT,11,41,6,10.5,1,1,1"
                ])
                `shouldBe` [Candle 1000 10.5, Candle 2000 20.5]

        it "does not shift columns when a cell is blank" $
            parseCandles "1000,2020-01-01,BTCUSDT,,40,5,20.5,1,1,1"
                `shouldBe` [Candle 1000 20.5]

        it "skips rows that are truncated or have an invalid price" $
            parseCandles "1000,2020-01-01,BTCUSDT,10\n2000,2020-01-01,BTCUSDT,10,40,5,abc,1,1,1"
                `shouldBe` []

    describe "loadCandles" $
        it "returns an error for a missing file" $ do
            result <- loadCandles "data/does-not-exist.csv"
            result `shouldSatisfy` isLeft
