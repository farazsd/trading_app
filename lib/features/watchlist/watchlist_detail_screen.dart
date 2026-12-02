import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import '../ticket/ticket_screen.dart';
import 'widgets/watchlist_stock_row.dart';
import 'widgets/stock_picker_sheet.dart';

class WatchlistDetailScreen extends ConsumerWidget {
  final String watchlistId;
  const WatchlistDetailScreen({super.key, required this.watchlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistsProvider);
    final watchlist = watchlists.firstWhere(
      (w) => w.id == watchlistId,
      orElse: () => throw StateError('Watchlist not found'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(watchlist.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showRenameDialog(context, ref, watchlist.id, watchlist.name),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, ref, watchlist.id, watchlist.name),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => StockPickerSheet(watchlistId: watchlist.id),
            ),
          ),
        ],
      ),
      body: watchlist.symbols.isEmpty
          ? const _EmptyState()
          : ReorderableListView.builder(
              itemCount: watchlist.symbols.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(watchlistsProvider.notifier)
                    .reorder(watchlist.id, oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final symbol = watchlist.symbols[index];
                return WatchlistStockRow(
                  key: ValueKey(symbol),   // 👈 SYMBOL as key, not index
                  symbol: symbol,
                  onRemove: () => ref
                      .read(watchlistsProvider.notifier)
                      .removeStock(watchlist.id, symbol),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketScreen(prefillSymbol: symbol),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showRenameDialog(BuildContext context, WidgetRef ref,
      String id, String currentName) async {
    final controller = TextEditingController(text: currentName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename watchlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(ctx, name);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref.read(watchlistsProvider.notifier).rename(id, result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref,
      String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('"$name" will be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(watchlistsProvider.notifier).delete(id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list_alt, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text('No stocks in this watchlist',
              style: TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Tap + to add',
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}