// import 'package:decimal/decimal.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../../providers.dart';

// class WatchlistStockRow extends ConsumerWidget {
//   final String symbol;
//   final VoidCallback onRemove;
//   final VoidCallback onTap;

//   const WatchlistStockRow({
//     super.key,
//     required this.symbol,
//     required this.onRemove,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // 👇 symbol-based stream — NOT index-based
//     final tickAsync = ref.watch(tickProvider(symbol));

//     return Dismissible(
//       key: ValueKey('dismiss_$symbol'),
//       direction: DismissDirection.endToStart,
//       background: Container(
//         color: Colors.red,
//         alignment: Alignment.centerRight,
//         padding: const EdgeInsets.only(right: 20),
//         child: const Icon(Icons.delete, color: Colors.white),
//       ),
//       onDismissed: (_) => onRemove(),
//       child: ListTile(
//         onTap: onTap,
//         title: Text(symbol,
//             style: const TextStyle(fontWeight: FontWeight.w600)),
//         subtitle: tickAsync.maybeWhen(
//           data: (tick) {
//             final isUp = tick.isUp;
//             final color =
//                 isUp ? Colors.green.shade700 : Colors.red.shade700;
//             return Text(
//               '${tick.change >= Decimal.zero ? '+' : ''}'
//               '${tick.change.toStringAsFixed(2)} '
//               '(${tick.changePct >= Decimal.zero ? '+' : ''}'
//               '${tick.changePct.toStringAsFixed(2)}%)',
//               style: TextStyle(color: color, fontSize: 12),
//             );
//           },
//           orElse: () => const Text('—'),
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             tickAsync.maybeWhen(
//               data: (tick) => Text(
//                 tick.ltp.toStringAsFixed(2),
//                 style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontFeatures: [FontFeature.tabularFigures()]),
//               ),
//               orElse: () => const Text('—'),
//             ),
//             IconButton(
//               icon: const Icon(Icons.close, size: 18),
//               onPressed: onRemove,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }