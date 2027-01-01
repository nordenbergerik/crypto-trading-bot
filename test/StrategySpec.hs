module StrategySpec (spec) where

import qualified Data.Sequence as Seq
import Test.Hspec

import Bot.Strategy
import Bot.Types (Decision (..), Portfolio (..))

spec :: Spec
spec = do
    describe "movingAverage" $ do
        it "averages the prices" $
            movingAverage (Seq.fromList [1, 2, 6]) `shouldBe` Just 3

        it "is undefined without prices" $
            movingAverage Seq.empty `shouldBe` Nothing

    describe "makeDecision" $ do
        it "buys above the SMA, even with exactly enough cash" $
            makeDecision 110 100 (Portfolio 110 0) `shouldBe` Buy

        it "holds above the SMA if it cannot afford one BTC" $
            makeDecision 110 100 (Portfolio 109 5) `shouldBe` Hold

        it "sells below the SMA" $
            makeDecision 90 100 (Portfolio 0 1) `shouldBe` Sell

        it "holds below the SMA if there is nothing to sell" $
            makeDecision 90 100 (Portfolio 1000 0) `shouldBe` Hold

        it "holds when the price equals the SMA" $
            makeDecision 100 100 (Portfolio 1000 1) `shouldBe` Hold

    describe "slidingMovingAverage" $ do
        it "averages every full window" $
            slidingMovingAverage 2 (Seq.fromList [1, 3, 5, 9]) `shouldBe` Seq.fromList [2, 4, 7]

        it "is empty if no window can be filled" $
            slidingMovingAverage 3 (Seq.fromList [1, 2]) `shouldBe` Seq.empty

        it "is empty for a non-positive window size" $
            slidingMovingAverage 0 (Seq.fromList [1, 2]) `shouldBe` Seq.empty

    describe "movingAverageCrossoverStrategy" $ do
        let crossover short long =
                movingAverageCrossoverStrategy (Seq.fromList short) (Seq.fromList long)

        it "buys on an upward cross and sells on a downward cross" $
            crossover [1, 3, 4, 1] [2, 2, 2, 2] `shouldBe` Seq.fromList [Buy, Hold, Sell]

        it "compares both averages at the same point in time" $
            -- The short SMA passes the long SMA's old value, but not its new one.
            crossover [1, 3] [2, 5] `shouldBe` Seq.fromList [Hold]

        it "lines up averages of different lengths at the newest price" $
            crossover [9, 9, 1, 3] [2, 2] `shouldBe` Seq.fromList [Buy]
