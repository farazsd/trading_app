import 'dart:async';
import 'dart:math';
import 'package:decimal/decimal.dart';
import '../core/constants.dart';
import 'models/price_tick.dart';

class MarketFeed {
  MarketFeed._();
  static final MarketFeed instance = MarketFeed._();

  final _random = Random();
  final Map<String, Decimal> _currentPrices = {};
  final Map<String, Decimal> _prevClose = {};
  final Map<String, PriceTick> _latest = {};

  final _controller = StreamController<PriceTick>.broadcast();
  Stream<PriceTick> get stream => _controller.stream;

  Timer? _timer;
  int _ticksPerSecondPerStock = 1; // configurable
  bool _running = false;

  // Initialized flag so app can await
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    for (final s in kStockSymbols) {
      final p = Decimal.parse(kStartingPrices[s]!);
      _currentPrices[s] = p;
      _prevClose[s] = p;
      _latest[s] = PriceTick(
        symbol: s,
        ltp: p,
        prevClose: p,
        timestamp: DateTime.now(),
      );
    }
    _initialized = true;
    start();
  }

  void start() {
    if (_running) return;
    _running = true;
    _scheduleTimer();
  }

  void pause() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  void resume() {
    if (_running) return;
    _running = true;
    _scheduleTimer();
    // Fire one tick immediately so returning user sees fresh data
    _tickAll();
  }

  void setTickRate(int ticksPerSecondPerStock) {
    _ticksPerSecondPerStock = ticksPerSecondPerStock.clamp(1, 20);
    if (_running) {
      _timer?.cancel();
      _scheduleTimer();
    }
  }

  int get tickRate => _ticksPerSecondPerStock;

  void _scheduleTimer() {
    final intervalMs = (1000 / _ticksPerSecondPerStock).round();
    _timer = Timer.periodic(
      Duration(milliseconds: intervalMs),
      (_) => _tickAll(),
    );
  }

  void _tickAll() {
    // Emit one tick per stock on each timer fire
    for (final s in kStockSymbols) {
      _tickStock(s);
    }
  }

  void _tickStock(String symbol) {
    final prev = _currentPrices[symbol]!;
    // Random walk: +/- 0.3% per tick
    final drift = (_random.nextDouble() - 0.5) * 0.006; // -0.3%..+0.3%
    final factor = Decimal.parse((1 + drift).toStringAsFixed(6));
    var newPrice = prev * factor;

    // Prevent negative or absurd
    if (newPrice <= Decimal.zero) newPrice = Decimal.parse('0.01');

    // Round to 2 decimals (paise)
    newPrice = Decimal.parse(newPrice.toStringAsFixed(2));

    _currentPrices[symbol] = newPrice;
    final tick = PriceTick(
      symbol: symbol,
      ltp: newPrice,
      prevClose: _prevClose[symbol]!,
      timestamp: DateTime.now(),
    );
    _latest[symbol] = tick;
    _controller.add(tick);
  }

  PriceTick? latest(String symbol) => _latest[symbol];

  Decimal? latestPrice(String symbol) => _latest[symbol]?.ltp;

  void dispose() {
    pause();
    _controller.close();
  }
}
