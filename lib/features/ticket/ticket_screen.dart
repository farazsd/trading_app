import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../data/models/order.dart';
import '../../providers.dart';
import 'order_confirmation_screen.dart';

class TicketScreen extends ConsumerStatefulWidget {
  final String? prefillSymbol;
  const TicketScreen({super.key, this.prefillSymbol});

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  late String _symbol;
  OrderSide _side = OrderSide.buy;
  final _qtyController = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _symbol = widget.prefillSymbol ?? kStockSymbols.first;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  /// Parse quantity — only positive integers allowed
  Decimal? _parseQty() {
    final text = _qtyController.text.trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    if (n == null || n <= 0) return null;
    return Decimal.fromInt(n);
  }

  @override
  Widget build(BuildContext context) {
    final tickAsync = ref.watch(tickProvider(_symbol));
    final portfolio = ref.watch(portfolioProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Buy / Sell')),
      body: SafeArea(
        child: tickAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Price unavailable: $e')),
          data: (tick) {
            final ltp = tick.ltp;
            final qty = _parseQty();
            final orderValue =
                qty == null ? Decimal.zero : (ltp * qty);

            // Inline validation logic
            String? qtyError;
            String? balanceError;
            final holdingQty = portfolio.holdings
                .where((h) => h.symbol == _symbol)
                .fold(Decimal.zero, (a, h) => a + h.qty);

            if (qty != null) {
              if (_side == OrderSide.buy && orderValue > portfolio.wallet) {
                balanceError =
                    'Insufficient balance. Available: ₹${portfolio.wallet.toStringAsFixed(2)}';
              }
              if (_side == OrderSide.sell && qty > holdingQty) {
                balanceError =
                    'Insufficient holdings. Held: ${holdingQty.toStringAsFixed(0)}';
              }
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stock selector (locked if prefilled, else dropdown)
                  _StockSelector(
                    symbol: _symbol,
                    locked: widget.prefillSymbol != null,
                    onChange: (s) => setState(() => _symbol = s),
                  ),
                  const SizedBox(height: 16),

                  // Side toggle
                  Center(
                    child: SegmentedButton<OrderSide>(
                      segments: const [
                        ButtonSegment(
                          value: OrderSide.buy,
                          label: Text('BUY'),
                          icon: Icon(Icons.trending_up),
                        ),
                        ButtonSegment(
                          value: OrderSide.sell,
                          label: Text('SELL'),
                          icon: Icon(Icons.trending_down),
                        ),
                      ],
                      selected: {_side},
                      onSelectionChanged: (s) =>
                          setState(() => _side = s.first),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Live LTP card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('LTP',
                              style: TextStyle(color: Colors.grey)),
                          Text(
                            '₹${ltp.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quantity input
                  TextField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      border: const OutlineInputBorder(),
                      errorText: qtyError,
                      suffixIcon: (_side == OrderSide.sell &&
                              holdingQty > Decimal.zero)
                          ? Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  'Held: ${holdingQty.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Projected order value
                  Card(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _kvRow(
                            'Order Value',
                            '₹${orderValue.toStringAsFixed(2)}',
                            bold: true,
                          ),
                          const Divider(),
                          _kvRow(
                            _side == OrderSide.buy
                                ? 'Available Balance'
                                : 'Qty Held',
                            _side == OrderSide.buy
                                ? '₹${portfolio.wallet.toStringAsFixed(2)}'
                                : holdingQty.toStringAsFixed(0),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (balanceError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      balanceError,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: (_submitting ||
                              qty == null ||
                              balanceError != null)
                          ? null
                          : () => _submit(ltp, qty),
                      style: FilledButton.styleFrom(
                        backgroundColor: _side == OrderSide.buy
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(_side == OrderSide.buy
                              ? 'BUY $qty x $_symbol'
                              : 'SELL $qty x $_symbol'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kvRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(Decimal ltpSnapshot, Decimal qty) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(portfolioProvider.notifier).placeOrder(
            symbol: _symbol,
            side: _side,
            qty: qty,
            price: ltpSnapshot, // snapshot at submit time
          );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(
            symbol: _symbol,
            side: _side,
            qty: qty,
            price: ltpSnapshot,
          ),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _StockSelector extends StatelessWidget {
  final String symbol;
  final bool locked;
  final ValueChanged<String> onChange;

  const _StockSelector({
    required this.symbol,
    required this.locked,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    if (locked) {
      return Card(
        child: ListTile(
          title: const Text('Stock', style: TextStyle(fontSize: 12)),
          subtitle: Text(symbol,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: symbol,
      decoration: const InputDecoration(
        labelText: 'Stock',
        border: OutlineInputBorder(),
      ),
      items: kStockSymbols
          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChange(v);
      },
    );
  }
}