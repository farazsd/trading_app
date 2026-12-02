import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _kWatchlists = 'watchlists';
  static const _kWallet = 'wallet_balance';
  static const _kHoldings = 'holdings';
  static const _kOrders = 'orders';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Watchlists
  Future<void> saveWatchlists(List<Map<String, dynamic>> data) async {
    await _prefs.setString(_kWatchlists, jsonEncode(data));
  }

  List<Map<String, dynamic>> loadWatchlists() {
    final s = _prefs.getString(_kWatchlists);
    if (s == null) return [];
    return (jsonDecode(s) as List).cast<Map<String, dynamic>>();
  }

  // Wallet
  Future<void> saveWallet(String balance) async {
    await _prefs.setString(_kWallet, balance);
  }

  String? loadWallet() => _prefs.getString(_kWallet);

  // Holdings
  Future<void> saveHoldings(List<Map<String, dynamic>> data) async {
    await _prefs.setString(_kHoldings, jsonEncode(data));
  }

  List<Map<String, dynamic>> loadHoldings() {
    final s = _prefs.getString(_kHoldings);
    if (s == null) return [];
    return (jsonDecode(s) as List).cast<Map<String, dynamic>>();
  }

  // Orders
  Future<void> saveOrders(List<Map<String, dynamic>> data) async {
    await _prefs.setString(_kOrders, jsonEncode(data));
  }

  List<Map<String, dynamic>> loadOrders() {
    final s = _prefs.getString(_kOrders);
    if (s == null) return [];
    return (jsonDecode(s) as List).cast<Map<String, dynamic>>();
  }
}
