import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/watchlist/watchlist_screen.dart';
import 'data/market_feed.dart';
import 'data/storage/local_storage.dart';
import 'features/ticket/orders_screen.dart';
import 'providers.dart';
import 'features/live_prices/live_prices_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage();
  await storage.init();
  await MarketFeed.instance.init();

  runApp(
    ProviderScope(
      overrides: [storageProvider.overrideWithValue(storage)],
      child: const TradingApp(),
    ),
  );
}

class TradingApp extends ConsumerStatefulWidget {
  const TradingApp({super.key});
  @override
  ConsumerState<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends ConsumerState<TradingApp>
    with WidgetsBindingObserver {
  int _index = 0;

  final _screens = const [
    LivePricesScreen(),
    WatchlistScreen(),
    LivePricesScreen(),
    OrdersScreen(),
    // LivePricesScreen(),
    // HoldingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final feed = ref.read(feedProvider);
    if (state == AppLifecycleState.paused) feed.pause();
    if (state == AppLifecycleState.resumed) feed.resume();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trading App',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: Scaffold(
        body: IndexedStack(index: _index, children: _screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Live'),
            NavigationDestination(icon: Icon(Icons.list), label: 'Watchlist'),
            NavigationDestination(
              icon: Icon(Icons.pie_chart),
              label: 'Holdings',
            ),
            NavigationDestination(icon: Icon(Icons.receipt), label: 'Orders'),
          ],
        ),
      ),
    );
  }
}
