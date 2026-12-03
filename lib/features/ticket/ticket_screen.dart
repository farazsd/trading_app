import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/formatters.dart';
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
  final _qty = TextEditingController();

  @override
  void initState() {
    super.initState();
    _symbol = widget.prefillSymbol ?? kStockSymbols.first;
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  Decimal? _parseQty() {
    final t = _qty.text.trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null || n <= 0) return null;
    return Decimal.fromInt(n);
  }

  @override
  Widget build(BuildContext context) {
    final tickAsync = ref.watch(tickProvider(_symbol));
    final portfolio = ref.watch(portfolioProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Place Order')),
      body: tickAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tick) {
          final ltp = tick.ltp;
          final qty = _parseQty();
          final orderValue = qty == null ? Decimal.zero : ltp * qty;
          final heldQty = portfolio.holdings
              .where((h) => h.symbol == _symbol)
              .fold(Decimal.zero, (a, h) => a + h.qty);

          String? err;
          if (qty != null) {
            if (_side == OrderSide.buy && orderValue > portfolio.wallet) {
              err =
                  'Insufficient balance. Need ₹${orderValue.toStringAsFixed(2)}';
            }
            if (_side == OrderSide.sell && qty > heldQty) {
              err = 'You hold only ${heldQty.toStringAsFixed(0)} units';
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stock selector
                if (widget.prefillSymbol != null)
                  _symbolHeader()
                else
                  DropdownButtonFormField<String>(
                    initialValue: _symbol,
                    decoration: const InputDecoration(labelText: 'Stock'),
                    items: kStockSymbols
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _symbol = v);
                    },
                  ),
                const SizedBox(height: 20),

                // Buy/Sell toggle
                _sideToggle(),
                const SizedBox(height: 20),

                // Live LTP
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Live Price',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          Text(
                            '₹${ltp.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      Text(
                        Fmt.signedPercent(tick.changePct),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color:
                              tick.isUp ? AppColors.up : AppColors.down,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Quantity
                TextField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    suffixText: _side == OrderSide.sell
                        ? 'Held: ${heldQty.toStringAsFixed(0)}'
                        : null,
                  ),
                ),
                const SizedBox(height: 16),

                // Summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      _kv('Order Value', Fmt.money(orderValue), bold: true),
                      const Divider(height: 20),
                      _kv(
                        _side == OrderSide.buy
                            ? 'Available Balance'
                            : 'Qty Held',
                        _side == OrderSide.buy
                            ? Fmt.money(portfolio.wallet)
                            : heldQty.toStringAsFixed(0),
                      ),
                    ],
                  ),
                ),
                if (err != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.downBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.down.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.down, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(err,
                              style:
                                  const TextStyle(color: AppColors.down)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: (qty == null || err != null)
                      ? null
                      : () => _submit(qty),
                  style: FilledButton.styleFrom(
                    backgroundColor: _side == OrderSide.buy
                        ? AppColors.up
                        : AppColors.down,
                  ),
                  child: Text(_side == OrderSide.buy
                      ? 'BUY ${qty ?? 0} x $_symbol'
                      : 'SELL ${qty ?? 0} x $_symbol'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _symbolHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.brand.withValues(alpha: 0.15),
            AppColors.brandDark.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.brand,
            child: Text(_symbol.substring(0, 1),
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Text(_symbol,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _sideToggle() {
    return Row(
      children: [
        Expanded(
          child: _SideBtn(
            label: 'BUY',
            active: _side == OrderSide.buy,
            color: AppColors.up,
            onTap: () => setState(() => _side = OrderSide.buy),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SideBtn(
            label: 'SELL',
            active: _side == OrderSide.sell,
            color: AppColors.down,
            onTap: () => setState(() => _side = OrderSide.sell),
          ),
        ),
      ],
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        Text(v,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
      ],
    );
  }

  Future<void> _submit(Decimal qty) async {
    final fresh =
        ref.read(feedProvider).latestPrice(_symbol);
    if (fresh == null) return;
    try {
      await ref.read(portfolioProvider.notifier).placeOrder(
            symbol: _symbol,
            side: _side,
            qty: qty,
            price: fresh,
          );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(
            symbol: _symbol,
            side: _side,
            qty: qty,
            price: fresh,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
      ));
    }
  }
}

class _SideBtn extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _SideBtn({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: active ? color : AppColors.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: active ? color : AppColors.divider, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}