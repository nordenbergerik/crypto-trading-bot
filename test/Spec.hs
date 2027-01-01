module Main (main) where

import Test.Hspec

import qualified AccountingSpec
import qualified BacktestSpec
import qualified EngineSpec
import qualified HistoricalDataSpec
import qualified ROISpec
import qualified StrategySpec
import qualified TypesSpec

main :: IO ()
main = hspec $ do
    TypesSpec.spec
    AccountingSpec.spec
    ROISpec.spec
    StrategySpec.spec
    EngineSpec.spec
    HistoricalDataSpec.spec
    BacktestSpec.spec
