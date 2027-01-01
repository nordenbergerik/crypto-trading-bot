-- | Return on investment (ROI), always expressed in percent.
module Bot.ROI (portfolioROI, buyAndHoldROI) where

import Bot.Types (Balance (..), BTCPrice (..), Portfolio (..))

-- | ROI of a portfolio, valuing its BTC at the given price.
-- 'Nothing' if the initial balance is not positive, as ROI is then undefined.
portfolioROI :: Balance -> BTCPrice -> Portfolio -> Maybe Double
portfolioROI (Balance initial) (BTCPrice price) (Portfolio (Balance cash) held) =
    percentageChange (realToFrac initial) (realToFrac totalValue)
  where
    totalValue = cash + fromIntegral held * price

-- | ROI of spending everything on BTC at the first price and keeping it until
-- the last. The amount invested cancels out, so only the prices matter.
buyAndHoldROI :: BTCPrice -> BTCPrice -> Maybe Double
buyAndHoldROI firstPrice lastPrice =
    percentageChange (realToFrac firstPrice) (realToFrac lastPrice)

percentageChange :: Double -> Double -> Maybe Double
percentageChange from to
    | from > 0 = Just ((to - from) / from * 100)
    | otherwise = Nothing
