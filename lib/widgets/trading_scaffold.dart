import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

class TradingNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const TradingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class TradingScaffold extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final List<TradingNavItem> items;
  final Widget body;

  const TradingScaffold({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.items,
    required this.body,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final wallet = ref.watch(portfolioProvider).wallet;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgElevated,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final active = i == currentIndex;
                return Expanded(
                  child: InkWell(
                    onTap: () => onTabSelected(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          active ? item.activeIcon : item.icon,
                          color: active ? AppColors.brand : AppColors.textMuted,
                          size: 22,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: active
                                ? AppColors.brand
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable top "wallet + brand" bar that can be placed on each tab.
class TradingTopBar extends ConsumerWidget {
  final String title;
  final List<Widget>? actions;

  const TradingTopBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolio = ref.watch(portfolioProvider);
    final wallet = portfolio.wallet;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'Balance: ',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  Text(
                    Fmt.money(wallet, compact: true),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cyan,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
