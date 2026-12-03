import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

class Fmt {
  static final _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  static final _inrCompact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// ₹1,23,456.78
  static String money(Decimal d, {bool compact = false}) {
    final v = double.parse(d.toString());
    return compact ? _inrCompact.format(v) : _inr.format(v);
  }

  /// ₹1,23,456.78 (with explicit +/- for change)
  static String signedMoney(Decimal d) {
    final v = double.parse(d.toString());
    final s = _inr.format(v.abs());
    return d < Decimal.zero ? '-$s' : '+$s';
  }

  /// +0.75%
  static String signedPercent(Decimal pct) {
    final sign = pct < Decimal.zero ? '-' : '+';
    return '$sign${pct.abs().toStringAsFixed(2)}%';
  }

  /// +₹1,234.56
  static String pnl(Decimal d) {
    final sign = d < Decimal.zero ? '-' : '+';
    final v = double.parse(d.abs().toString());
    return '$sign${_inr.format(v)}';
  }

  static String time(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(t.year, t.month, t.day);
    final diff = today.difference(that).inDays;

    if (diff == 0) {
      return 'Today ${DateFormat('h:mm a').format(t)}'; // Today
    }
    if (diff == 1) {
      return 'Yesterday ${DateFormat('h:mm a').format(t)}';
    }
    return DateFormat('dd/MM/yyyy h:mm a').format(t);
  }

  /// 1.2K, 12.4L, 3.1Cr (for compact balances)
  static String compactMoney(Decimal d) {
    final v = double.parse(d.toString());
    return _inrCompact.format(v);
  }
}
