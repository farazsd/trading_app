import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/models/holding.dart';
import '../../providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/trading_scaffold.dart';
import '../ticket/ticket_screen.dart';

enum _SortMode { pnl, symbol, currentValue }

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});
  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  _SortMode _sort = _SortMode.pnl;

  @override
  Widget build(BuildContext context) {
    final portfolio = ref.watch(portfolioProvider);
    final holdings = portfolio.holdings;
    final pricesAsync = ref.watch(latestPricesProvider);

    return Column(
      children: [
        TradingTopBar(
          title: 'Holdings',
          actions: [
            PopupMenuButton<_SortMode>(
              icon: const Icon(Icons.sort, color: AppColors.textPrimary),
              initialValue: _sort,
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _SortMode.pnl, child: Text('Sort by P&L')),
                PopupMenuItem(
                    value: _SortMode.symbol, child: Text('Sort by Symbol')),
                PopupMenuItem(
                    value: _SortMode.currentValue,
                    child: Text('Sort by Value')),
              ],
            ),
          ],
        ),
        if (holdings.isEmpty)
          const Expanded(
            child: EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              subtitle:
                  'Place a buy order from Markets or Watchlist to get started',
            ),
          )
        else
          Expanded(
            child: pricesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (prices) {
                final enriched = holdings.map((h) {
                  final ltp = prices[h.symbol]?.ltp ?? h.avgCost;
                  final curr = ltp * h.qty;
                  final inv = h.avgCost * h.qty;
                  return _Enriched(h, ltp, curr, curr - inv);
                }).toList();

                switch (_sort) {
                  case _SortMode.pnl:
                    enriched.sort((a, b) => b.pnl.compareTo(a.pnl));
                    break;
                  case _SortMode.symbol:
                    enriched
                        .sort((a, b) => a.h.symbol.compareTo(b.h.symbol));
                    break;
                  case _SortMode.currentValue:
                    enriched
                        .sort((a, b) => b.currentValue.compareTo(a.currentValue));
                    break;
                }

                return Column(
                  children: [
                    _SummaryCard(enriched: enriched),
                    Expanded(
                      child: ListView.separated(
                        itemCount: enriched.length,
                        separatorBuilder: (_, _) => const Divider(
                            height: 1, indent: 16, endIndent: 16),
                        itemBuilder: (context, i) {
                          final e = enriched[i];
                          return RepaintBoundary(
                            key: ValueKey(e.h.symbol),
                            child: _HoldingRow(
                              e: e,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TicketScreen(
                                      prefillSymbol: e.h.symbol),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Enriched {
  final Holding h;
  final Decimal ltp, currentValue, pnl;
  _Enriched(this.h, this.ltp, this.currentValue, this.pnl);
}

class _SummaryCard extends StatelessWidget {
  final List<_Enriched> enriched;
  const _SummaryCard({required this.enriched});

  @override
  Widget build(BuildContext context) {
    var invested = Decimal.zero;
    var current = Decimal.zero;
    for (final e in enriched) {
      invested += e.h.avgCost * e.h.qty;
      current += e.currentValue;
    }
    final pnl = current - invested;
    final pnlPct = invested == Decimal.zero
        ? Decimal.zero
        : (pnl / invested)
            .toDecimal(scaleOnInfinitePrecision: 6) *
            Decimal.fromInt(100);
    final isUp = pnl >= Decimal.zero;
    final color = isUp ? AppColors.up : AppColors.down;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.bgElevated,
            (isUp ? AppColors.up : AppColors.down).withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: (isUp ? AppColors.up : AppColors.down).withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Portfolio Value',
              style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(current),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  Fmt.signedPercent(pnlPct),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Metric(
                  label: 'Invested',
                  value: Fmt.money(invested, compact: true)),
              const SizedBox(width: 24),
              _Metric(label: 'P&L', value: Fmt.pnl(pnl), color: color),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _Metric({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color ?? AppColors.textPrimary)),
      ],
    );
  }
}

class _HoldingRow extends ConsumerWidget {
  final _Enriched e;
  final VoidCallback onTap;

  const _HoldingRow({required this.e, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickAsync = ref.watch(tickProvider(e.h.symbol));
    return tickAsync.maybeWhen(
      data: (tick) {
        final ltp = tick.ltp;
        final curr = ltp * e.h.qty;
        final inv = e.h.avgCost * e.h.qty;
        final pnl = curr - inv;
        final pnlPct = inv == Decimal.zero
            ? Decimal.zero
            : (pnl / inv).toDecimal(scaleOnInfinitePrecision: 6) *
                Decimal.fromInt(100);
        final isUp = pnl >= Decimal.zero;
        final color = isUp ? AppColors.up : AppColors.down;

        return InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.h.symbol,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        '${e.h.qty.toStringAsFixed(0)} @ ₹${e.h.avgCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        ltp.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Fmt.money(curr, compact: true),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Fmt.pnl(pnl),
                        style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Fmt.signedPercent(pnlPct),
                        style: TextStyle(
                          color: color.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      orElse: () => const SizedBox(height: 60),
    );
  }
}