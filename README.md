# Trading App

A Flutter trading app with live mock market data, watchlists, buy/sell tickets, and a live portfolio.

## Demo Features
- **Watchlist** — multiple watchlists, add/reorder/remove stocks, persisted
- **Live Prices** — 10 stocks, live ticks with green/red flash, configurable tick rate
- **Buy/Sell Ticket** — live LTP, balance/holdings validation, decimal-safe math
- **Holdings** — live P&L, sorting (P&L / symbol / value), aggregate summary
- **Orders** — persisted order history

## Requirements
- Flutter **3.41.1** (stable)
- Dart SDK **3.11.0**

## Run

```bash
flutter clean
flutter pub get
flutter run