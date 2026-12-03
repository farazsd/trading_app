import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/watchlist/widgets/stock_picker_sheet.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../providers.dart';
import '../../widgets/empty_state.dart';
import '../ticket/ticket_screen.dart';

class WatchlistDetailScreen extends ConsumerWidget {
  final String watchlistId;
  const WatchlistDetailScreen({super.key, required this.watchlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistsProvider);
    final w = watchlists.firstWhere((w) => w.id == watchlistId);

    return Scaffold(
      appBar: AppBar(
        title: Text(w.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showModalBottomSheet(
              context: context,
              backgroundColor: AppColors.bgElevated,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (_) => StockPickerSheet(watchlistId: w.id),
            ),
          ),
        ],
      ),
      body: w.symbols.isEmpty
          ? EmptyState(
              icon: Icons.add_chart,
              title: 'Watchlist is empty',
              subtitle: 'Tap + to add stocks',
              actionLabel: 'Add Stocks',
              onAction: () => showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.bgElevated,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (_) => StockPickerSheet(watchlistId: w.id),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: w.symbols.length,
              onReorder: (oldI, newI) => ref
                  .read(watchlistsProvider.notifier)
                  .reorder(w.id, oldI, newI),
              itemBuilder: (context, i) {
                final s = w.symbols[i];
                return _WatchRow(
                  key: ValueKey(s),
                  symbol: s,
                  onRemove: () => ref
                      .read(watchlistsProvider.notifier)
                      .removeStock(w.id, s),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketScreen(prefillSymbol: s),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _WatchRow extends ConsumerWidget {
  final String symbol;
  final VoidCallback onRemove, onTap;

  const _WatchRow({
    super.key,
    required this.symbol,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickAsync = ref.watch(tickProvider(symbol));
    return Dismissible(
      key: ValueKey('d_$symbol'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.down,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onRemove(),
      child: Material(
        color: AppColors.bg,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        symbol,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      tickAsync.maybeWhen(
                        data: (t) => Text(
                          '${t.isUp ? '+' : ''}${t.change.toStringAsFixed(2)} '
                          '(${Fmt.signedPercent(t.changePct)})',
                          style: TextStyle(
                            fontSize: 11,
                            color: t.isUp ? AppColors.up : AppColors.down,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        orElse: () => const SizedBox(height: 12),
                      ),
                    ],
                  ),
                ),
                tickAsync.maybeWhen(
                  data: (t) => Text(
                    t.ltp.toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  orElse: () => const Text('—'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
