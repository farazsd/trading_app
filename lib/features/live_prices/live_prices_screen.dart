import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers.dart';
import '../../widgets/trading_scaffold.dart';
import '../ticket/ticket_screen.dart';

class LivePricesScreen extends ConsumerWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const TradingTopBar(title: 'Markets'),
        _MarketHeader(),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: kStockSymbols.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, i) {
              final symbol = kStockSymbols[i];
              return RepaintBoundary(
                key: ValueKey(symbol),
                child: _MarketRow(
                  symbol: symbol,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketScreen(prefillSymbol: symbol),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        _TickRateBar(),
      ],
    );
  }
}

class _MarketHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.bgElevated,
      child: const Row(
        children: [
          Expanded(flex: 4, child: _HeaderLabel('SYMBOL')),
          Expanded(
              flex: 3,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: _HeaderLabel('LTP'))),
          Expanded(
              flex: 3,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: _HeaderLabel('CHANGE'))),
        ],
      ),
    );
  }
}

class _HeaderLabel extends StatelessWidget {
  final String text;
  const _HeaderLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _MarketRow extends ConsumerWidget {
  final String symbol;
  final VoidCallback onTap;

  const _MarketRow({required this.symbol, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickAsync = ref.watch(tickProvider(symbol));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: tickAsync.when(
          loading: () => _rowSkeleton(),
          error: (_, _) => _rowSkeleton(),
          data: (tick) {
            final isUp = tick.isUp;
            final color = isUp ? AppColors.up : AppColors.down;
            return Row(
              children: [
                // Symbol + name-ish line
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(symbol,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2)),
                      const SizedBox(height: 2),
                      Text('NSE',
                          style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textMuted,
                              letterSpacing: 0.5)),
                    ],
                  ),
                ),
                // LTP with flash
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _FlashPrice(
                      ltp: tick.ltp,
                      isUp: isUp,
                      color: color,
                    ),
                  ),
                ),
                // Change + %
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Fmt.signedPercent(tick.changePct),
                          style: TextStyle(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${isUp ? '+' : ''}${tick.change.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: color.withValues(alpha: 0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _rowSkeleton() => const SizedBox(height: 44);
}

class _FlashPrice extends StatefulWidget {
  final dynamic ltp;
  final bool isUp;
  final Color color;
  const _FlashPrice({
    required this.ltp,
    required this.isUp,
    required this.color,
  });

  @override
  State<_FlashPrice> createState() => _FlashPriceState();
}

class _FlashPriceState extends State<_FlashPrice> {
  Color? _flash;

  @override
  void didUpdateWidget(covariant _FlashPrice old) {
    super.didUpdateWidget(old);
    if (old.ltp != widget.ltp) {
      setState(() {
        _flash = (widget.isUp ? AppColors.upBg : AppColors.downBg);
      });
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _flash = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _flash ?? Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        widget.ltp.toStringAsFixed(2),
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: widget.color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _TickRateBar extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TickRateBar> createState() => _TickRateBarState();
}

class _TickRateBarState extends ConsumerState<_TickRateBar> {
  double _v = 1;

  @override
  void initState() {
    super.initState();
    _v = ref.read(feedProvider).tickRate.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.bgElevated,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          const Icon(Icons.speed, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text('${_v.toInt()}x',
              style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                min: 1,
                max: 10,
                divisions: 9,
                value: _v,
                onChanged: (v) {
                  setState(() => _v = v);
                  ref.read(feedProvider).setTickRate(v.toInt());
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}