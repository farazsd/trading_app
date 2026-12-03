import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/models/order.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final String symbol;
  final OrderSide side;
  final Decimal qty;
  final Decimal price;
  const OrderConfirmationScreen({
    super.key,
    required this.symbol,
    required this.side,
    required this.qty,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    final value = price * qty;
    final isBuy = side == OrderSide.buy;
    final color = isBuy ? AppColors.up : AppColors.down;

    return Scaffold(
      appBar: AppBar(title: const Text('Order')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
              ),
              child: Icon(Icons.check_rounded, size: 48, color: color),
            ),
            const SizedBox(height: 20),
            Text('Order Executed',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color)),
            const SizedBox(height: 6),
            Text('${isBuy ? 'BUY' : 'SELL'} order placed successfully',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  _row('Symbol', symbol),
                  const SizedBox(height: 10),
                  _row('Side', isBuy ? 'BUY' : 'SELL', color: color),
                  const SizedBox(height: 10),
                  _row('Quantity', qty.toStringAsFixed(0)),
                  const SizedBox(height: 10),
                  _row('Price', '₹${price.toStringAsFixed(2)}'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  _row('Order Value', Fmt.money(value), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        Text(v,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: color ?? AppColors.textPrimary,
            )),
      ],
    );
  }
}