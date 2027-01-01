{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Core domain types. Money uses fixed-point arithmetic with 8 decimals
-- (Bitcoin's smallest unit) to avoid floating-point rounding errors.
module Bot.Types
    ( Balance(..)
    , BTCPrice(..)
    , BTCHeld
    , Decision(..)
    , Portfolio(..)
    , TradeTick(..)
    , Candle(..)
    , parsePrice
    , formatBalance
    , formatPrice
    ) where

import Data.Aeson (FromJSON (parseJSON), withObject, (.:))
import Data.Fixed (Fixed, HasResolution (resolution))
import Text.Read (readMaybe)

-- | Type-level marker for a resolution of 8 decimals.
data E8

instance HasResolution E8 where
    resolution _ = 100000000

type CryptoFixed = Fixed E8

-- | An amount of USDT.
newtype Balance = Balance CryptoFixed
    deriving (Show, Eq, Ord, Num, Real, Fractional)

-- | The price of one BTC in USDT.
newtype BTCPrice = BTCPrice CryptoFixed
    deriving (Show, Eq, Ord, Num, Real, Fractional)

-- | Number of BTC held. The bot only trades whole coins.
type BTCHeld = Int

data Decision = Buy | Sell | Hold
    deriving (Show, Eq)

data Portfolio = Portfolio
    { cashBalance :: !Balance
    , btcHeld :: !BTCHeld
    } deriving (Show, Eq)

-- | A single live trade reported by Binance.
newtype TradeTick = TradeTick
    { tradePrice :: BTCPrice
    } deriving (Show, Eq)

-- | Binance uses one-letter keys and sends the price (@p@) as a JSON string.
instance FromJSON TradeTick where
    parseJSON = withObject "TradeTick" $ \message -> do
        priceText <- message .: "p"
        maybe (fail $ "invalid price: " ++ priceText) (pure . TradeTick) (parsePrice priceText)

-- | The parts of a historical candle that the backtest needs.
data Candle = Candle
    { candleTimestamp :: !Integer  -- ^ Unix time in milliseconds
    , closePrice :: !BTCPrice
    } deriving (Show, Eq)

-- | Parse a decimal price, rejecting malformed and non-positive values.
parsePrice :: String -> Maybe BTCPrice
parsePrice text =
    case readMaybe text of
        Just price | price > 0 -> Just (BTCPrice price)
        _ -> Nothing

formatBalance :: Balance -> String
formatBalance (Balance amount) = show amount

formatPrice :: BTCPrice -> String
formatPrice (BTCPrice price) = show price
