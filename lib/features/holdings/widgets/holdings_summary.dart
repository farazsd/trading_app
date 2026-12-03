import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/holding.dart';
import '../../../providers.dart';

class HoldingsSummary extends ConsumerWidget {
  final List<Holding> holdings;
  const HoldingsSummary({super.key, required this.holdings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricesAsync = ref.watch(latestPricesProvider);

    return pricesAsync.when(
      loading: () => _buildSummary(
          invested: Decimal.zero,
          currentValue: Decimal.zero,
          pnl: Decimal.zero,
          pnlPct: Decimal.zero),
      error: (_, _) => _buildSummary(
          invested: Decimal.zero,
          currentValue: Decimal.zero,
          pnl: Decimal.zero,
          pnlPct: Decimal.zero),
      data: (prices) {
        var invested = Decimal.zero;
        var currentValue = Decimal.zero;

        for (final h in holdings) {
          final tick = prices[h.symbol];
          final ltp = tick?.ltp ?? h.avgCost;
          invested += h.avgCost * h.qty;
          currentValue += ltp * h.qty;
        }

        final pnl = currentValue - invested;
        final pnlPct = invested == Decimal.zero
            ? Decimal.zero
            : (pnl / invested)
                .toDecimal(scaleOnInfinitePrecision: 6) *
                Decimal.fromInt(100);

        return _buildSummary(
          invested: invested,
          currentValue: currentValue,
          pnl: pnl,
          pnlPct: pnlPct,
        );
      },
    );
  }

  Widget _buildSummary({
    required Decimal invested,
    required Decimal currentValue,
    required Decimal pnl,
    required Decimal pnlPct,
  }) {
    final isProfit = pnl >= Decimal.zero;
    final color = isProfit ? Colors.green.shade700 : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.06),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Invested',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              Text(
                '₹${invested.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Current Value',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              Text(
                '₹${currentValue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total P&L',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isProfit ? '+' : ''}₹${pnl.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '${isProfit ? '+' : ''}${pnlPct.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}