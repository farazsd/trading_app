import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/app_theme.dart';
import '../../../core/constants.dart';
import '../../../providers.dart';

class StockPickerSheet extends ConsumerWidget {
  final String watchlistId;
  const StockPickerSheet({super.key, required this.watchlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(watchlistsProvider);
    final current = lists.firstWhere((w) => w.id == watchlistId);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Add to watchlist',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: kStockSymbols.length,
                itemBuilder: (context, i) {
                  final s = kStockSymbols[i];
                  final added = current.symbols.contains(s);
                  return ListTile(
                    enabled: !added,
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.brand.withValues(alpha: 0.15),
                      child: Text(
                        s.substring(0, 1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand,
                        ),
                      ),
                    ),
                    title: Text(
                      s,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: added
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: Icon(
                      added ? Icons.check : Icons.add_circle_outline,
                      color: added ? AppColors.textMuted : AppColors.brand,
                      size: 20,
                    ),
                    onTap: added
                        ? null
                        : () async {
                            await ref
                                .read(watchlistsProvider.notifier)
                                .addStock(watchlistId, s);
                            if (context.mounted) Navigator.pop(context);
                          },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
