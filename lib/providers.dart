import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'data/market_feed.dart';
import 'data/models/price_tick.dart';
import 'data/models/watchlist.dart';
import 'data/models/holding.dart';
import 'data/models/order.dart';
import 'data/storage/local_storage.dart';
import 'data/repositories/watchlist_repo.dart';
import 'data/repositories/portfolio_repo.dart';
import 'core/constants.dart';

// --- Init providers
final storageProvider = Provider<LocalStorage>((ref) {
  throw UnimplementedError();
});

final watchlistRepoProvider = Provider(
  (ref) => WatchlistRepo(ref.watch(storageProvider)),
);
final portfolioRepoProvider = Provider(
  (ref) => PortfolioRepo(ref.watch(storageProvider)),
);

// --- Market feed
final feedProvider = Provider<MarketFeed>((ref) => MarketFeed.instance);

// Per-symbol latest tick provider — StreamProvider, auto-cached
final tickProvider = StreamProvider.family<PriceTick, String>((ref, symbol) {
  final feed = ref.watch(feedProvider);
  final controller = StreamController<PriceTick>();
  // Emit current immediately
  final latest = feed.latest(symbol);
  if (latest != null) controller.add(latest);
  final sub = feed.stream
      .where((t) => t.symbol == symbol)
      .listen(controller.add);
  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });
  return controller.stream;
});

// Latest price map (for aggregate computations)
final latestPricesProvider = StreamProvider<Map<String, PriceTick>>((ref) {
  final feed = ref.watch(feedProvider);
  final map = <String, PriceTick>{
    for (final s in kStockSymbols)
      if (feed.latest(s) != null) s: feed.latest(s)!,
  };
  final controller = StreamController<Map<String, PriceTick>>();
  controller.add(Map.from(map));
  final sub = feed.stream.listen((t) {
    map[t.symbol] = t;
    controller.add(Map.from(map));
  });
  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });
  return controller.stream;
});

// --- Watchlist state
class WatchlistNotifier extends StateNotifier<List<Watchlist>> {
  final WatchlistRepo repo;
  WatchlistNotifier(this.repo) : super(repo.load());

  Future<void> _persist() async => repo.save(state);

  Future<void> create(String name) async {
    final w = Watchlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      symbols: [],
    );
    state = [...state, w];
    await _persist();
  }

  Future<void> rename(String id, String name) async {
    state = state.map((w) => w.id == id ? w.copyWith(name: name) : w).toList();
    await _persist();
  }

  Future<void> delete(String id) async {
    state = state.where((w) => w.id != id).toList();
    await _persist();
  }

  Future<void> addStock(String id, String symbol) async {
    state = state.map((w) {
      if (w.id != id) return w;
      if (w.symbols.contains(symbol)) return w;
      return w.copyWith(symbols: [...w.symbols, symbol]);
    }).toList();
    await _persist();
  }

  Future<void> removeStock(String id, String symbol) async {
    state = state
        .map(
          (w) => w.id == id
              ? w.copyWith(
                  symbols: w.symbols.where((s) => s != symbol).toList(),
                )
              : w,
        )
        .toList();
    await _persist();
  }

  Future<void> reorder(String id, int oldIndex, int newIndex) async {
    state = state.map((w) {
      if (w.id != id) return w;
      final s = [...w.symbols];
      if (newIndex > oldIndex) newIndex--;
      final item = s.removeAt(oldIndex);
      s.insert(newIndex, item);
      return w.copyWith(symbols: s);
    }).toList();
    await _persist();
  }
}

final watchlistsProvider =
    StateNotifierProvider<WatchlistNotifier, List<Watchlist>>(
      (ref) => WatchlistNotifier(ref.watch(watchlistRepoProvider)),
    );

// --- Portfolio state (wallet + holdings + orders)
class PortfolioState {
  final Decimal wallet;
  final List<Holding> holdings;
  final List<OrderRecord> orders;
  PortfolioState({
    required this.wallet,
    required this.holdings,
    required this.orders,
  });
}

class PortfolioNotifier extends StateNotifier<PortfolioState> {
  final PortfolioRepo repo;
  PortfolioNotifier(this.repo)
    : super(
        PortfolioState(
          wallet: repo.loadWallet(),
          holdings: repo.loadHoldings(),
          orders: repo.loadOrders(),
        ),
      );
Future<void> placeOrder({
  required String symbol,
  required OrderSide side,
  required Decimal qty,
  required Decimal price,
}) async {
  if (qty <= Decimal.zero) throw Exception('Invalid quantity');

  final value = price * qty;
  var wallet = state.wallet;
  var holdings = [...state.holdings];

  if (side == OrderSide.buy) {
    if (value > wallet) throw Exception('Insufficient balance');
    wallet -= value;

    final idx = holdings.indexWhere((h) => h.symbol == symbol);
    if (idx == -1) {
      holdings.add(Holding(symbol: symbol, qty: qty, avgCost: price));
    } else {
      final old = holdings[idx];
      final newQty = old.qty + qty;
      final newAvg = (((old.qty * old.avgCost) + (qty * price)) / newQty)
          .toDecimal(scaleOnInfinitePrecision: 6);
      holdings[idx] = Holding(symbol: symbol, qty: newQty, avgCost: newAvg);
    }
  } else {
    final idx = holdings.indexWhere((h) => h.symbol == symbol);
    if (idx == -1 || holdings[idx].qty < qty) {
      throw Exception('Insufficient holdings');
    }
    wallet += value;
    final old = holdings[idx];
    final newQty = old.qty - qty;
    if (newQty == Decimal.zero) {
      holdings.removeAt(idx);
    } else {
      holdings[idx] = Holding(symbol: symbol, qty: newQty, avgCost: old.avgCost);
    }
  }

  final order = OrderRecord(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    symbol: symbol, side: side, qty: qty, price: price,
    value: value, timestamp: DateTime.now(),
  );
  final orders = [order, ...state.orders];

  state = PortfolioState(wallet: wallet, holdings: holdings, orders: orders);
  await repo.saveWallet(wallet);
  await repo.saveHoldings(holdings);
  await repo.saveOrders(orders);
}
  // Future<void> placeOrder({
  //   required String symbol,
  //   required OrderSide side,
  //   required Decimal qty,
  //   required Decimal price,
  // }) async {
  //   final value = (price * qty);
  //   var wallet = state.wallet;
  //   var holdings = [...state.holdings];

  //   if (side == OrderSide.buy) {
  //     if (value > wallet) throw Exception('Insufficient balance');
  //     wallet -= value;

  //     final idx = holdings.indexWhere((h) => h.symbol == symbol);
  //     if (idx == -1) {
  //       holdings.add(Holding(symbol: symbol, qty: qty, avgCost: price));
  //     } else {
  //       final old = holdings[idx];
  //       final newQty = old.qty + qty;
  //       final newAvg = (((old.qty * old.avgCost) + (qty * price)) / newQty)
  //           .toDecimal(scaleOnInfinitePrecision: 6);
  //       holdings[idx] = Holding(symbol: symbol, qty: newQty, avgCost: newAvg);
  //     }
  //   } else {
  //     final idx = holdings.indexWhere((h) => h.symbol == symbol);
  //     if (idx == -1 || holdings[idx].qty < qty) {
  //       throw Exception('Insufficient holdings');
  //     }
  //     wallet += value;
  //     final old = holdings[idx];
  //     final newQty = old.qty - qty;
  //     if (newQty == Decimal.zero) {
  //       holdings.removeAt(idx);
  //     } else {
  //       holdings[idx] = Holding(
  //         symbol: symbol,
  //         qty: newQty,
  //         avgCost: old.avgCost,
  //       );
  //     }
  //   }

  //   final order = OrderRecord(
  //     id: DateTime.now().microsecondsSinceEpoch.toString(),
  //     symbol: symbol,
  //     side: side,
  //     qty: qty,
  //     price: price,
  //     value: value,
  //     timestamp: DateTime.now(),
  //   );
  //   final orders = [order, ...state.orders];

  //   state = PortfolioState(wallet: wallet, holdings: holdings, orders: orders);
  //   await repo.saveWallet(wallet);
  //   await repo.saveHoldings(holdings);
  //   await repo.saveOrders(orders);
  // }
}

final portfolioProvider =
    StateNotifierProvider<PortfolioNotifier, PortfolioState>(
      (ref) => PortfolioNotifier(ref.watch(portfolioRepoProvider)),
    );
