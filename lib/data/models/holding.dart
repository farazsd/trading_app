import 'package:decimal/decimal.dart';

class Holding {
  final String symbol;
  final Decimal qty;
  final Decimal avgCost;

  Holding({required this.symbol, required this.qty, required this.avgCost});

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'qty': qty.toString(),
    'avgCost': avgCost.toString(),
  };

  factory Holding.fromJson(Map<String, dynamic> j) => Holding(
    symbol: j['symbol'],
    qty: Decimal.parse(j['qty']),
    avgCost: Decimal.parse(j['avgCost']),
  );
}
