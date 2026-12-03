import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../providers.dart';
import '../../widgets/trading_scaffold.dart';
import '../holdings/holdings_screen.dart';
import '../live_prices/live_prices_screen.dart';
import '../ticket/orders_screen.dart';
import '../watchlist/watchlist_screen.dart';

class TradingApp extends ConsumerStatefulWidget {
  const TradingApp({super.key});
  @override
  ConsumerState<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends ConsumerState<TradingApp>
    with WidgetsBindingObserver {
  int _index = 0;

  static const _items = [
    TradingNavItem(
      icon: Icons.show_chart_outlined,
      activeIcon: Icons.show_chart,
      label: 'Markets',
    ),
    TradingNavItem(
      icon: Icons.star_border_rounded,
      activeIcon: Icons.star_rounded,
      label: 'Watchlist',
    ),
    TradingNavItem(
      icon: Icons.pie_chart_outline,
      activeIcon: Icons.pie_chart,
      label: 'Holdings',
    ),
    TradingNavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Orders',
    ),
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
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        feed.pause();
        break;
      case AppLifecycleState.resumed:
        feed.resume();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trading App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: TradingScaffold(
        currentIndex: _index,
        onTabSelected: (i) => setState(() => _index = i),
        items: _items,
        body: IndexedStack(
          index: _index,
          children: const [
            LivePricesScreen(),
            WatchlistScreen(),
            HoldingsScreen(),
            OrdersScreen(),
          ],
        ),
      ),
    );
  }
}
