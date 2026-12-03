import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers.dart';

class HoldingRow extends ConsumerWidget {
  final String symbol;
  final Decimal qty;
  final Decimal avgCost;
  final VoidCallback onTap;

  const HoldingRow({
    super.key,
    required this.symbol,
    required this.qty,
    required this.avgCost,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickAsync = ref.watch(tickProvider(symbol));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: tickAsync.when(
          loading: () => _buildContent(
            ltp: avgCost,
            currentValue: qty * avgCost,
            pnl: Decimal.zero,
            pnlPct: Decimal.zero,
          ),
          error: (_, _) => _buildContent(
            ltp: avgCost,
            currentValue: qty * avgCost,
            pnl: Decimal.zero,
            pnlPct: Decimal.zero,
          ),
          data: (tick) {
            final ltp = tick.ltp;
            final currentValue = ltp * qty;
            final invested = avgCost * qty;
            final pnl = currentValue - invested;
            final pnlPct = invested == Decimal.zero
                ? Decimal.zero
                : (pnl / invested)
                    .toDecimal(scaleOnInfinitePrecision: 6) *
                    Decimal.fromInt(100);
            return _buildContent(
              ltp: ltp,
              currentValue: currentValue,
              pnl: pnl,
              pnlPct: pnlPct,
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent({
    required Decimal ltp,
    required Decimal currentValue,
    required Decimal pnl,
    required Decimal pnlPct,
  }) {
    final isProfit = pnl >= Decimal.zero;
    final color = isProfit ? Colors.green.shade700 : Colors.red.shade700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Symbol + qty
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(symbol,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    '${qty.toStringAsFixed(0)} @ ₹${avgCost.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            // LTP + current value
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${ltp.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${currentValue.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            // P&L + P&L %
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isProfit ? '+' : ''}₹${pnl.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${isProfit ? '+' : ''}${pnlPct.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
      ],
    );
  }
}