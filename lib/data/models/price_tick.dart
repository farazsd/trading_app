import 'package:decimal/decimal.dart';

class PriceTick {
  final String symbol;
  final Decimal ltp;
  final Decimal prevClose;
  final DateTime timestamp;

  PriceTick({
    required this.symbol,
    required this.ltp,
    required this.prevClose,
    required this.timestamp,
  });

  Decimal get change => ltp - prevClose;

  Decimal get changePct {
    if (prevClose == Decimal.zero) return Decimal.zero;
    final ratio = (change / prevClose).toDecimal(scaleOnInfinitePrecision: 6);
    return ratio * Decimal.fromInt(100);
  }

  bool get isUp => change >= Decimal.zero;
}
