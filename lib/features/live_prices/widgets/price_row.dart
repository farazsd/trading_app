import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers.dart';
import 'flash_price_text.dart';

class PriceRow extends ConsumerWidget {
  final String symbol;
  final VoidCallback? onTap;

  const PriceRow({super.key, required this.symbol, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickAsync = ref.watch(tickProvider(symbol));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: tickAsync.when(
          data: (tick) {
            final isUp = tick.isUp;
            final change = tick.change;
            final changePct = tick.changePct;
            final changeColor = isUp
                ? Colors.green.shade700
                : Colors.red.shade700;

            return Row(
              children: [
                // Symbol
                Expanded(
                  flex: 3,
                  child: Text(
                    symbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                // LTP with flash
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FlashPriceText(
                      ltp: tick.ltp,
                      isUp: isUp,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                // Change
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${change >= Decimal.zero ? '+' : ''}'
                      '${change.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: changeColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                // Change %
                SizedBox(
                  width: 72,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${changePct >= Decimal.zero ? '+' : ''}'
                      '${changePct.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: changeColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () =>
              const SizedBox(height: 44, child: Center(child: Text('…'))),
          error: (e, _) =>
              SizedBox(height: 44, child: Center(child: Text('Err: $symbol'))),
        ),
      ),
    );
  }
}
