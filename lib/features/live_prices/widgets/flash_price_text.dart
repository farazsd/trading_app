import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

class FlashPriceText extends StatefulWidget {
  final Decimal ltp;
  final bool isUp;
  final TextStyle? style;

  const FlashPriceText({
    super.key,
    required this.ltp,
    required this.isUp,
    this.style,
  });

  @override
  State<FlashPriceText> createState() => _FlashPriceTextState();
}

class _FlashPriceTextState extends State<FlashPriceText> {
  Color? _flashColor;

  @override
  void didUpdateWidget(covariant FlashPriceText old) {
    super.didUpdateWidget(old);
    if (old.ltp != widget.ltp) {
      // Flash only when price actually changed
      setState(() {
        _flashColor = widget.isUp
            ? Colors.green.withValues(alpha: 0.30)
            : Colors.red.withValues(alpha: 0.30);
      });
      // Clear after 400ms
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _flashColor = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: _flashColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        widget.ltp.toStringAsFixed(2),
        style: (widget.style ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
