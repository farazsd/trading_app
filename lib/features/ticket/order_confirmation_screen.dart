import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Order Placed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle,
                  size: 80,
                  color: isBuy ? Colors.green : Colors.red),
              const SizedBox(height: 16),
              Text(
                '${isBuy ? 'BUY' : 'SELL'} order placed',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _row('Symbol', symbol),
                      _row('Side', isBuy ? 'BUY' : 'SELL'),
                      _row('Quantity', qty.toStringAsFixed(0)),
                      _row('Price', '₹${price.toStringAsFixed(2)}'),
                      const Divider(),
                      _row('Order Value', '₹${value.toStringAsFixed(2)}',
                          bold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}