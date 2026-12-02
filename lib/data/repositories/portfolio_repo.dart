import 'package:decimal/decimal.dart';
import '../models/holding.dart';
import '../models/order.dart';
import '../storage/local_storage.dart';

class PortfolioRepo {
  final LocalStorage storage;
  PortfolioRepo(this.storage);

  Decimal loadWallet() => storage.loadWallet() != null
      ? Decimal.parse(storage.loadWallet()!)
      : Decimal.parse('1000000.00');

  Future<void> saveWallet(Decimal v) => storage.saveWallet(v.toString());

  List<Holding> loadHoldings() =>
      storage.loadHoldings().map(Holding.fromJson).toList();

  Future<void> saveHoldings(List<Holding> h) =>
      storage.saveHoldings(h.map((e) => e.toJson()).toList());

  List<OrderRecord> loadOrders() =>
      storage.loadOrders().map(OrderRecord.fromJson).toList();

  Future<void> saveOrders(List<OrderRecord> o) =>
      storage.saveOrders(o.map((e) => e.toJson()).toList());
}
