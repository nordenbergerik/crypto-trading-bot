module BacktestSpec (spec) where

import Data.List.NonEmpty (fromList)
import Test.Hspec

import Bot.Backtest (BacktestReport (..), simulate)
import Bot.Config (historicalDataPath)
import Bot.HistoricalData (loadCandles)
import Bot.Types (Candle (..), Portfolio (..))

spec :: Spec
spec = describe "simulate" $ do
    it "makes no trades when the price never moves" $
        simulate (fromList (replicate 50 100))
            `shouldBe` BacktestReport (Portfolio 1000000 0) (Just 0) (Just 0)

    -- Expected values were computed independently of this code base.
    it "gives the expected result on the bundled data" $ do
        candles <- either (fail . show) pure =<< loadCandles historicalDataPath
        length candles `shouldBe` 56050
        let report = simulate (fromList (map closePrice candles))
        finalPortfolio report `shouldBe` Portfolio 5995456.75 74
        botROI report `shouldSatisfy` closeTo 969.793475
        holdROI report `shouldSatisfy` closeTo 781.3437555
  where
    closeTo expected = maybe False (\actual -> abs (actual - expected) < 1e-6)
