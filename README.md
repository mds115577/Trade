# 021 Trading App (Flutter)

A Flutter mobile **trading simulation**. Watchlists, a live market overview, a
Buy/Sell order ticket and a holdings portfolio all share one mock market feed.
There is no backend, no API key and no network dependency, and user data
persists locally across restarts.

> **Simulated data.** Every price in this app is generated on the device by a
> random-walk simulator. None of it is real exchange data, and nothing here is
> investment advice.

<p>
  <img src="docs/screenshots/market.png" alt="Market screen with live sparklines" width="300">
  &nbsp;
  <img src="docs/screenshots/ticket.png" alt="Order ticket with the live price chart" width="300">
</p>

*Real captures from the iPhone 16 Pro simulator (iOS 18.3).*

## Features

| Area | What you can do |
|---|---|
| **Market** | All 10 stocks with LTP, absolute and % change versus the reference price, a green/red flash on every tick, and a live **sparkline** of each stock's recent prices against a dashed reference line. A feed status strip shows the mode, measured updates/s and advancers/decliners. A developer sheet switches the feed between Paused, Normal and Stress, and can step one batch manually while paused. |
| **Watchlists** | Multiple lists. Create, rename and delete them (delete asks for confirmation). Add stocks from a searchable picker limited to the 10 supported stocks, with duplicates rejected and explained. Reorder with a drag handle, swipe to remove (with Undo), and tap a row to trade. Lists, their order and the selected list all persist. |
| **Order ticket** | Prefilled from any Market, Watchlist or Holding row. A live **price chart** of the stock since the app opened, with the reference price and session high/low. Buy/Sell toggle, live LTP, live estimated value, and available cash (Buy) or held quantity (Sell). Errors appear inline as you type, submit is disabled while invalid or processing, and duplicate submits are refused. |
| **Confirmation** | Side, symbol, quantity, execution price, total, timestamp, order ID and the updated wallet balance. |
| **Portfolio** | Summary of current value, total P&L (₹ and %), invested and cash. Holding rows show quantity, average cost, live LTP, current value and P&L (₹ and %). Sort by P&L (default, descending), symbol or current value. Tap a row to trade (it opens on Sell). An optional "Reset simulation" is in the overflow menu. |
| **Orders** | Persisted history, newest first. BUY and SELL are distinguished by both a label and a colour. Tap an order to see its details. |

Every screen has a loading state (startup splash), an empty state with a
call to action, an error state with Retry, and its normal state.

## Tech stack and architecture

- **Flutter 3.47.0** (stable SDK build), **Dart 3.13.0**
- **Riverpod 3.5** with code generation (`riverpod_annotation` 4.0.8,
  `riverpod_generator` 4.0.10), using `Notifier`/`AsyncNotifier` and families
- **go_router 18.2**: a `StatefulShellRoute` with 4 tabs; the ticket and
  confirmation are pushed above it
- **decimal 3.2**: every money value and price
- **Hive CE 2.24** (`hive_ce_flutter`): local persistence, with no type
  adapters or code generation
- No GetX, and no `setState` for app state (widget-local state is limited to
  animation and text controllers)

The code is organised by feature, with pragmatic Clean Architecture
boundaries:

```text
lib/
  main.dart                 ProviderScope (auto-retry off) + TradingApp
  app/                      app.dart, router.dart, routes.dart, startup.dart, theme/
  core/
    constants/              stock_catalogue.dart   (10 symbols + seeds)
    market/                 market_models.dart, market_simulator.dart (pure),
                            market_feed.dart (single app-wide feed), quote_providers.dart
    money/                  decimal_helpers.dart, money_formatter.dart, quantity_parser.dart
    storage/                key_value_store.dart, hive_key_value_store.dart, storage_*.dart
    errors/, utils/         AppFailure + Result, Clock/IdGenerator, date formatting
  features/
    watchlist/              domain (entities, pure operations, repo contract) / data (codec, repo) / presentation
    trading/                domain (Order, Holding, PortfolioState, TradingEngine) / data / PortfolioController
    orders/presentation/    ticket/, confirmation/, history/
    holdings/               domain (valuation, summary, sorting) / presentation
    market/presentation/    market screen, rows, feed status and settings
  shared/widgets/           live quote cell, price flash, empty/loading/error views, …
test/                       unit, provider and widget tests (see below)
```

### Key design decisions

- **One source of truth for prices.** `MarketFeed` is a kept-alive `Notifier`
  that owns a single `Timer.periodic`, created once and never per screen or
  per stock. Each batch publishes one new immutable `Map<String, StockQuote>`
  keyed by symbol. Market, Watchlists, the ticket, holdings and order
  execution all read from it.
- **Symbol-scoped subscriptions.** `quoteProvider(symbol)` is a family that
  `select`s one entry. Symbols that did not tick keep the *same*
  `StockQuote` instance, so their cells are not notified. A widget test uses
  `debugOnRebuildDirtyWidget` to confirm that one tick rebuilds exactly one
  `LiveQuoteCell` and no `MarketRow`.
- **Charts without a chart library.** `MarketFeed` also keeps a capped
  history (300 prices per stock, in memory only) and records it in the same
  step that publishes a quote, so no tick is missed. `PriceSparkline` and
  `PriceChart` watch only their own symbol's `quoteProvider`, read the
  history, and draw it with one `CustomPainter` inside a `RepaintBoundary`.
  A tick on one stock repaints only that stock's chart (covered by the
  rebuild-scoping test). Decimal prices become `double` only as drawing
  coordinates, never for money.
- **Flash animation** is local to each cell: one `AnimationController`
  (disposed with the cell) drives only a `DecoratedBox` via `AnimatedBuilder`.
- **Sorting and aggregates.** Sorting by P&L or current value legitimately
  depends on the held symbols' prices, so `sortedHoldingSymbolsProvider`
  recomputes when those prices tick. Its result is a value-equal
  `SymbolOrder`, so the list rebuilds only when the order actually changes.
  The summary is computed from the same row valuations the list shows.
- **Stable identity.** Routes carry only symbols and order IDs. Rows are keyed
  by symbol (`ValueKey`) everywhere, including reorderable and dismissible
  rows, and the sliver list uses `findItemIndexCallback` so re-sorting moves
  rows instead of re-binding them by index.

## Prerequisites

- Flutter stable SDK. This project was developed and tested with
  **Flutter 3.47.0 / Dart 3.13.0** (`environment: sdk: ^3.13.0`).
- Xcode (for iOS) or the Android SDK (for Android), as for any Flutter app.
  No extra platform configuration is needed.

## Setup and run

```bash
flutter pub get
flutter run
```

The generated Riverpod files (`*.g.dart`) are committed, so `build_runner` is
**not** needed to run the app. Regenerate them only after changing an
annotated provider:

```bash
dart run build_runner build --delete-conflicting-outputs
```

The app is named **021 Trading** on both platforms. Its launcher icon is
drawn in code by `tool/icon/render_icon_test.dart`; the generated platform
icons are committed. To change the icon, edit that file and run:

```bash
flutter test tool/icon/render_icon_test.dart   # writes assets/icon/*.png
dart run flutter_launcher_icons                # writes iOS + Android icons
git checkout ios/Runner.xcodeproj/project.pbxproj  # undo a known tool bug
```

To start in a particular feed mode, pass a compile-time flag:

```bash
flutter run --dart-define=FEED_MODE=stress   # or: normal (default), paused
```

## Tests

```bash
flutter test
```

**113 tests**, all passing locally on Flutter 3.47.0:

| File | Covers |
|---|---|
| `test/core/money_test.dart` | Indian grouping, signs, Decimal exactness, quantity parser (empty/zero/negative/fractional/malformed/overflow), catalogue |
| `test/market/market_feed_test.dart` | Change/%/direction, positive prices on the ₹0.05 grid within the band, one-symbol isolation, seeded determinism, batch sizes, selective notification, **stress ≥ 5 ticks/s per stock and ≥ 50/s overall** (fake time), feed survives navigation, timers stop on disposal |
| `test/market/price_history_test.dart` | History order and eviction, `last` limit, read-only snapshots, feed seeds each stock and records only the symbols that tick, memory capped at 300 points after a 60 s stress run |
| `test/watchlist/*` | Create/rename/delete (incl. deleting the selected list), add, duplicate rejection, same symbol across lists, remove, exact reorder, codec, restore after restart, rollback on write failure, corrupt data |
| `test/trading/*` | Exact buy/sell values, wallet debit/credit, weighted average (4 dp half-up), partial sell keeps average, full sell removes the holding, insufficient funds/holdings without mutation, no short selling, **execution uses the latest quote at submit**, persistence failure → no success and no change, duplicate submit refused, restart, reset, codec |
| `test/holdings/holdings_test.dart` | Invested/current/P&L/P&L%, zero-investment guard, aggregates equal row sums, the three sorts, P&L sort following price changes |
| `test/widget/*` | Market shows 10 symbols; watchlist CRUD, picker, empty state, drag reorder, swipe + undo; ticket prefill, live LTP/estimate, inline validation, confirmation, failed save + retry, no-quote fallback; portfolio empty state, row fields, sort menu, partial and full sell; orders history; same LTP in two lists; navigating away and back; full app restart; corrupt-data recovery; read-failure retry; rebuild scoping (one tick rebuilds one quote cell and one sparkline); sparklines and ticket chart follow ticks and show the right high/low; stress mode with all 10 rows and all 10 holdings |

Widget tests run the real app (router, startup gate, theme) with an in-memory
store, a seeded random source and a paused feed. The feed is then driven
deterministically from the test.

## Market feed

| Mode | Interval | Symbols per batch | Rate |
|---|---|---|---|
| **Normal** (default) | 800 ms | 2–5 random symbols | ≈ 4.4 updates/s |
| **Stress** | 100 ms | all 10 | **10 ticks/s per stock, 100 updates/s** |
| **Paused** | none | none | manual "Step one batch" |

Switch modes from the **speedometer** icon on the Market screen (an
orange "STRESS MODE" banner appears while it's on) or with
`--dart-define=FEED_MODE=…`. Changing the mode reschedules the single timer
but keeps current prices.

Price model: each tick moves a stock by a whole number of ₹0.05 steps, up to
`price × volatility (10–15 bps) × scale` per tick (scale 100% in Normal, 30%
in Stress), with mild mean reversion towards the reference price. Prices are
clamped to ±10% of the reference price and stay ≥ ₹1.00. The reference
("previous close") price stays fixed for the session, so change and % change
remain meaningful. Quotes and chart history are **not persisted**: every
app launch starts a fresh session from the seeds below. Charts therefore
show "price since app opened": 300 points is about 30 s of Stress mode or
about 11 min of Normal mode per stock.

### Mock starting prices (seeds, INR)

| Symbol | Name | Seed | Volatility |
|---|---|---|---|
| RELIANCE | Reliance Industries | 1,425.00 | 12 bps |
| TCS | Tata Consultancy Services | 3,450.00 | 10 bps |
| INFY | Infosys | 1,580.00 | 12 bps |
| HDFCBANK | HDFC Bank | 985.50 | 10 bps |
| ICICIBANK | ICICI Bank | 1,385.00 | 12 bps |
| SBIN | State Bank of India | 815.00 | 15 bps |
| ITC | ITC | 425.00 | 10 bps |
| LT | Larsen & Toubro | 3,620.00 | 12 bps |
| BHARTIARTL | Bharti Airtel | 1,950.00 | 12 bps |
| AXISBANK | Axis Bank | 1,145.00 | 14 bps |

These are round, plausible simulation seeds. They are not quotes from any
exchange.

## Wallet and trading assumptions

- Currency is INR (₹), shown with 2 decimals and Indian digit grouping
  (₹10,00,000.00).
- The initial wallet is **₹1,000,000.00**. It is initialised on first launch
  and restored on later launches.
- Quantity must be a whole number from 1 to 1,000,000. Fractional input is
  rejected, never rounded.
- An order executes at the LTP read from the central feed **at the moment the
  submission is processed**. The ticket's value is labelled as an estimate,
  and the confirmation shows the actual execution price.
- A Buy debits `price × quantity` immediately and a Sell credits it
  immediately.
- Average cost is the weighted average
  `((q₀ × a₀) + (q × p)) / (q₀ + q)`, rounded half-up to **4 decimal places**.
  Selling never changes the average of the remaining shares. Selling the full
  quantity removes the holding.
- Invested value per row is `quantity × average cost`, rounded half-up to the
  paisa. Current value is `quantity × LTP` (exact). P&L % is guarded against
  division by zero. Portfolio totals are sums of the row values, so they
  always equal what the rows show.
- There is no short selling, brokerage, tax, slippage or market-hours
  restriction. This is a simplified simulation.

## Persistence

- Storage is **Hive CE**: one `Box<String>` (`trading_app_v1`) holding JSON
  documents. No adapters, codegen or native setup are needed.
- `watchlists.v1` holds all lists (id, name, ordered symbols) plus the
  selected list ID. On first launch it is "My Watchlist" with RELIANCE, TCS,
  INFY and HDFCBANK.
- `portfolio.v1` holds the wallet, holdings (symbol, quantity, average cost)
  and order history, newest first. Because these live in **one document**, a
  trade is written all-or-nothing. In-memory state is replaced only *after*
  the write succeeds. A failed write shows "Order could not be saved. No order
  was confirmed; please retry." and changes nothing.
- Watchlist edits apply optimistically, so a drag-reorder renders immediately.
  Writes are serialised, and if one fails the UI rolls back to the last
  persisted state.
- Decimals are stored as exact strings and timestamps as ISO-8601 (UTC).
  Missing optional fields get safe defaults. Unreadable data is **never
  silently discarded**: startup shows Retry, plus "Reset this data (keep
  backup)", which copies the raw value to `<key>.corrupt.<timestamp>` before
  resetting.

### Verify persistence manually

1. Create a watchlist, rename it, add stocks and drag them into a new order.
2. Place a Buy (and optionally a partial Sell).
3. Fully close the app (swipe it away), then reopen it.
4. Check that the watchlists (names, order, selected list), wallet, holdings
   and order history are restored.
5. Check that quotes start again from the seeds and keep moving. Prices are
   not restored from a snapshot.

## Verified so far, and known limitations

- **Verified:** `dart format .` (no changes), `flutter analyze` (no issues),
  and `flutter test` (113 passed) on macOS with Flutter 3.47.0. A debug build
  was compiled, installed and launched on the **iPhone 16 Pro simulator
  (iOS 18.3)**, where it showed the live feed and charts in the screenshots above.
- **Not verified:** physical iOS or Android devices, and the Android
  emulator. The Android project is standard `flutter create` output with no
  custom configuration.
- Stress-mode performance is measured in automated widget tests: 50+
  updates/s with all 10 market rows and all 10 holdings, with no exceptions.
  It has **not** been profiled with DevTools or the performance overlay on a
  device. To profile, use `flutter run --profile --dart-define=FEED_MODE=stress`
  and enable the performance overlay from DevTools.
- Order history is stored in the same document as the wallet (needed for
  atomic trades), so it is rewritten on every trade. That is fine at the
  scale of this demo; a long-lived app would page or archive old orders.
- Sorting by P&L re-sorts live, so under Stress mode rows can change places
  several times a second. This is intended, because the order stays correct.
- There is a single currency (INR) and no market hours, corporate actions or
  partial fills.
