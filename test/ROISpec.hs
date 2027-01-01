module ROISpec (spec) where

import Test.Hspec

import Bot.ROI (buyAndHoldROI, portfolioROI)
import Bot.Types (Portfolio (..))

spec :: Spec
spec = do
    describe "portfolioROI" $ do
        it "counts both cash and the value of held BTC" $
            portfolioROI 1000 300 (Portfolio 900 2) `shouldBe` Just 50

        it "is negative after a loss" $
            portfolioROI 1000 50 (Portfolio 700 1) `shouldBe` Just (-25)

        it "is undefined without an initial balance" $
            portfolioROI 0 100 (Portfolio 0 1) `shouldBe` Nothing

    describe "buyAndHoldROI" $ do
        it "is the relative price change in percent" $
            buyAndHoldROI 100 250 `shouldBe` Just 150

        it "is undefined if the first price is zero" $
            buyAndHoldROI 0 250 `shouldBe` Nothing
