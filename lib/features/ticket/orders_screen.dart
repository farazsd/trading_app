import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/order.dart';
import '../../providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(portfolioProvider).orders;

    if (orders.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orders')),
        body: const Center(child: Text('No orders yet')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: ListView.separated(
        itemCount: orders.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final o = orders[i];
          final isBuy = o.side == OrderSide.buy;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  isBuy ? Colors.green.shade100 : Colors.red.shade100,
              child: Icon(
                isBuy ? Icons.trending_up : Icons.trending_down,
                color: isBuy ? Colors.green.shade800 : Colors.red.shade800,
                size: 20,
              ),
            ),
            title: Text(
              '${isBuy ? 'BUY' : 'SELL'} ${o.qty.toStringAsFixed(0)} ${o.symbol}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '@ ₹${o.price.toStringAsFixed(2)}  •  '
              '${_fmtTime(o.timestamp)}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Text(
              '₹${o.value.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }

  String _fmtTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${t.day}/${t.month} ${t.hour}:${t.minute.toString().padLeft(2, '0')}';
  }
}