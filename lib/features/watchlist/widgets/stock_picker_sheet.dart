import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
import '../../../providers.dart';

class StockPickerSheet extends ConsumerWidget {
  final String watchlistId;
  const StockPickerSheet({super.key, required this.watchlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistsProvider);
    final current = watchlists.firstWhere((w) => w.id == watchlistId);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Add stock',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: kStockSymbols.length,
              itemBuilder: (context, i) {
                final symbol = kStockSymbols[i];
                final alreadyAdded = current.symbols.contains(symbol);
                return ListTile(
                  title: Text(symbol),
                  trailing: alreadyAdded
                      ? const Icon(Icons.check, color: Colors.grey)
                      : const Icon(Icons.add),
                  enabled: !alreadyAdded,
                  onTap: alreadyAdded
                      ? null
                      : () async {
                          await ref
                              .read(watchlistsProvider.notifier)
                              .addStock(watchlistId, symbol);
                          if (context.mounted) Navigator.pop(context);
                        },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}