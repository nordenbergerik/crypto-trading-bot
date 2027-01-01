{-# LANGUAGE OverloadedStrings #-}

-- | Reading historical candles exported from CryptoDataDownload.
--
-- Expected columns:
--
-- > Unix,Date,Symbol,Open,High,Low,Close,Volume,Volume Base Asset,tradecount
module Bot.HistoricalData (loadCandles, parseCandles) where

import Control.Exception (IOException, try)
import Data.List (sortOn)
import Data.Maybe (mapMaybe)
import Data.Text (Text)
import qualified Data.Text as Text
import qualified Data.Text.IO as Text
import Text.Read (readMaybe)

import Bot.Types (Candle (..), parsePrice)

loadCandles :: FilePath -> IO (Either IOException [Candle])
loadCandles path = try (parseCandles <$> Text.readFile path)

-- | Parse the candles in a CSV file, oldest first whatever the file's order.
-- Lines that are not valid candles, including the two header lines, are skipped.
parseCandles :: Text -> [Candle]
parseCandles = sortOn candleTimestamp . mapMaybe parseCandle . Text.lines

parseCandle :: Text -> Maybe Candle
parseCandle line =
    case Text.splitOn "," line of
        (unixTime : _date : _symbol : _open : _high : _low : close : _) ->
            Candle <$> readMaybe (Text.unpack unixTime) <*> parsePrice (Text.unpack close)
        _ -> Nothing
