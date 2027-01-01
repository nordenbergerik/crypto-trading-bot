# Changelog for `crypto-trading-bot`

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to the
[Haskell Package Versioning Policy](https://pvp.haskell.org/).

## Unreleased

### Fixed

- Live mode reports the real error when the Binance connection fails, instead of "thread blocked indefinitely".
- The backtest trades on close prices, like the buy-and-hold figure it is compared with. It used open prices before.
- Invalid prices, in the CSV file or from Binance, are skipped instead of crashing the bot.
- A blank CSV cell no longer shifts the following columns.
- The bot waits for a full SMA window before trading.
- ROI is reported as "n/a" rather than -1 when it is undefined.
- The bot's ROI is shown even if the buy-and-hold ROI cannot be calculated.
- The (unused) crossover strategy compares both averages at the same point in time and lines up averages of different lengths.

### Changed

- Live trading and backtesting share one trading engine and one configuration.
- Renamed and reorganised modules; see the README for the new structure.
- Console output shows plain numbers, without Haskell constructor names.

### Added

- Tests for parsing, accounting, ROI, strategy, engine and backtest.

## 0.1.0.0 - YYYY-MM-DD
