{-# LANGUAGE OverloadedStrings #-}

module TypesSpec (spec) where

import Data.Aeson (decodeStrict)
import Test.Hspec

import Bot.Types (TradeTick (..), parsePrice)

spec :: Spec
spec = do
    describe "parsePrice" $ do
        it "keeps all 8 decimals" $
            parsePrice "63547.12345678" `shouldBe` Just 63547.12345678

        it "rejects malformed and non-positive prices" $
            map parsePrice ["", "abc", "0", "-1.5"] `shouldBe` replicate 4 Nothing

    describe "TradeTick" $ do
        it "decodes a Binance trade message" $
            decodeStrict "{\"e\":\"trade\",\"s\":\"BTCUSDT\",\"p\":\"63547.01000000\",\"q\":\"0.1\"}"
                `shouldBe` Just (TradeTick 63547.01)

        it "rejects a message with an invalid price instead of crashing" $
            (decodeStrict "{\"s\":\"BTCUSDT\",\"p\":\"oops\"}" :: Maybe TradeTick)
                `shouldBe` Nothing
