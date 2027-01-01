-- | Portfolio bookkeeping.
module Bot.Accounting (applyDecision) where

import Bot.Types (Balance (..), BTCPrice (..), Decision (..), Portfolio (..))

-- | Carry out a decision by trading one whole BTC at the given price.
--
-- Affordability is not checked here; 'Bot.Strategy.makeDecision' only returns
-- trades the portfolio can cover. Trading fees are not modelled.
applyDecision :: BTCPrice -> Decision -> Portfolio -> Portfolio
applyDecision (BTCPrice price) decision portfolio@(Portfolio (Balance cash) held) =
    case decision of
        Buy  -> Portfolio (Balance (cash - price)) (held + 1)
        Sell -> Portfolio (Balance (cash + price)) (held - 1)
        Hold -> portfolio
