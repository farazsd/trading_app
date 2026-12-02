import 'package:decimal/decimal.dart';

enum OrderSide { buy, sell }

class OrderRecord {
  final String id;
  final String symbol;
  final OrderSide side;
  final Decimal qty;
  final Decimal price;
  final Decimal value;
  final DateTime timestamp;

  OrderRecord({
    required this.id,
    required this.symbol,
    required this.side,
    required this.qty,
    required this.price,
    required this.value,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'qty': qty.toString(),
    'price': price.toString(),
    'value': value.toString(),
    'timestamp': timestamp.toIso8601String(),
  };

  factory OrderRecord.fromJson(Map<String, dynamic> j) => OrderRecord(
    id: j['id'],
    symbol: j['symbol'],
    side: j['side'] == 'buy' ? OrderSide.buy : OrderSide.sell,
    qty: Decimal.parse(j['qty']),
    price: Decimal.parse(j['price']),
    value: Decimal.parse(j['value']),
    timestamp: DateTime.parse(j['timestamp']),
  );
}
