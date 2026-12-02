import 'package:decimal/decimal.dart';

class Money {
  final Decimal value;
  const Money(this.value);

  factory Money.fromString(String s) => Money(Decimal.parse(s));
  factory Money.zero() => Money(Decimal.zero);

  Money operator +(Money o) => Money(value + o.value);
  Money operator -(Money o) => Money(value - o.value);
  Money operator *(Decimal qty) => Money(value * qty);

  String format({int decimals = 2}) =>
      '₹${value.toStringAsFixed(decimals)}';

  String toStorage() => value.toString();

  @override
  String toString() => value.toString();
}

// Helper
Decimal dec(String s) => Decimal.parse(s);