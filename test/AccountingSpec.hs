module AccountingSpec (spec) where

import Test.Hspec

import Bot.Accounting (applyDecision)
import Bot.Types (Decision (..), Portfolio (..))

spec :: Spec
spec = describe "applyDecision" $ do
    let portfolio = Portfolio 1000 2

    it "pays the price and adds one BTC on Buy" $
        applyDecision 100.5 Buy portfolio `shouldBe` Portfolio 899.5 3

    it "receives the price and removes one BTC on Sell" $
        applyDecision 100.5 Sell portfolio `shouldBe` Portfolio 1100.5 1

    it "changes nothing on Hold" $
        applyDecision 100.5 Hold portfolio `shouldBe` portfolio
