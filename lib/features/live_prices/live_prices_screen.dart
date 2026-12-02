import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../ticket/ticket_screen.dart';
import 'widgets/price_row.dart';
import 'widgets/tick_rate_control.dart';

class LivePricesScreen extends ConsumerWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Prices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Force tick',
            onPressed: () {
              // Optional debug: nudge feed (not required)
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header row for column labels
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Row(
              children: [
                Expanded(flex: 3, child: Text('SYMBOL', style: _headerStyle)),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('LTP', style: _headerStyle),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('CHG', style: _headerStyle),
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('CHG%', style: _headerStyle),
                  ),
                ),
              ],
            ),
          ),
          // List — RepaintBoundary isolates scroll repaint from ticks
          Expanded(
            child: ListView.separated(
              itemCount: kStockSymbols.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final symbol = kStockSymbols[i];
                return RepaintBoundary(
                  key: ValueKey(symbol), // symbol-based identity
                  child: PriceRow(
                    symbol: symbol,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TicketScreen(prefillSymbol: symbol),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Debug tick-rate control
          const TickRateControl(),
        ],
      ),
    );
  }
}

const _headerStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.8,
);
