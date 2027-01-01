# Crypto Trading Bot

A small Haskell-based crypto trading prototype focused on BTC/USDT market data, strategy evaluation, and backtesting. The project was built to explore event-driven trading logic, moving-average signals, and basic portfolio accounting in a strongly typed functional language.

## What this project does

- Connects to live Binance trade data via WebSockets
- Tracks price history and computes moving-average-based trading signals
- Simulates trades against a virtual USDT balance and BTC wallet (no real orders are placed)
- Includes a backtesting path using historical CSV market data
- Calculates portfolio ROI against the starting balance, and compares it with buy and hold in a backtest

## Project status

This is a prototype / learning project rather than a production trading system. It is intended to demonstrate functional programming, market-data processing, and strategy experimentation.

## Strategy

The bot starts with 1,000,000 simulated USDT and tracks the simple moving average (SMA) of the last 20 prices: individual trades in live mode, hourly close prices in a backtest. For each new price it:

- **buys** one BTC if the price is above the SMA and the balance covers it
- **sells** one BTC if the price is below the SMA and it holds any
- **holds** otherwise, and always until it has seen 20 prices

Trading fees and slippage are not modelled. Since the strategy trades very often, real results would be considerably worse than the reported ROI.

The starting balance, SMA period and data file are set in `src/Bot/Config.hs`.

## Tech stack

- Haskell
- Stack
- Binance WebSocket API
- CSV-based historical data analysis
- Hspec for test coverage

## Quick start

### Run the app

Run these from the project root, since the backtest data is found by a relative path:

```bash
stack build
stack exec -- crypto-trading-bot-exe
```

When prompted:

- Enter `l` for live trading (simulated; stop it with Ctrl+C)
- Enter `b` for backtesting

### Run tests

```bash
stack test
```

## Example backtest output

```
=== Simulation Complete ===
Candles processed: 56050
Buy and hold ROI (%): 781.3437555476656
Trading bot ROI (%): 969.793475
```

In live mode, the price, SMA, decision, balance, wallet and ROI are printed for every trade. If the connection to Binance fails, the bot exits with the error; it does not reconnect.

## Project structure

| Module | Responsibility |
| --- | --- |
| `app/Main.hs` | Asks which mode to run |
| `Bot.Config` | Starting balance, SMA period and data path |
| `Bot.Types` | Domain types, price parsing and formatting |
| `Bot.Strategy` | Moving averages and buy/sell/hold decisions |
| `Bot.Accounting` | Applies a decision to the portfolio |
| `Bot.Engine` | Pure trading step shared by both modes |
| `Bot.ROI` | ROI of the portfolio and of buy and hold |
| `Bot.LiveTrading` | Live mode |
| `Bot.BinanceStream` | Binance WebSocket connection |
| `Bot.Backtest` | Backtest mode |
| `Bot.HistoricalData` | Reads the historical CSV data |

## Backtest data

`data/BTCUSDT_Binance_futures_UM_hour.csv` holds hourly BTC/USDT futures candles from CryptoDataDownload, from January 2020 to June 2026. Rows that cannot be parsed are skipped. Live mode uses spot prices, which can differ slightly from futures prices.
