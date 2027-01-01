module EngineSpec (spec) where

import qualified Data.List as List
import qualified Data.Sequence as Seq
import Test.Hspec

import Bot.Config (initialBalance, smaPeriod)
import Bot.Engine
import Bot.Types (BTCPrice, Decision (..), Portfolio (..))

feed :: [BTCPrice] -> TradingState
feed = List.foldl' (\state price -> stepState (processPrice state price)) initialState

spec :: Spec
spec = describe "processPrice" $ do
    it "does not trade before the SMA window is full" $ do
        let rising = map fromIntegral [1 .. smaPeriod - 1]
        portfolio (feed rising) `shouldBe` Portfolio initialBalance 0

    it "trades on the price that fills the window" $ do
        let result = processPrice (feed (replicate (smaPeriod - 1) 100)) 120
        stepSMA result `shouldBe` Just 101
        stepDecision result `shouldBe` Buy
        portfolio (stepState result) `shouldBe` Portfolio (initialBalance - 120) 1

    it "keeps only the newest prices" $ do
        let prices = map fromIntegral [1 .. smaPeriod + 5]
        recentPrices (feed prices) `shouldBe` Seq.fromList (drop 5 prices)
