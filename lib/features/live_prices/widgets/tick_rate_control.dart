import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers.dart';

class TickRateControl extends ConsumerStatefulWidget {
  const TickRateControl({super.key});

  @override
  ConsumerState<TickRateControl> createState() => _TickRateControlState();
}

class _TickRateControlState extends ConsumerState<TickRateControl> {
  double _value = 1;

  @override
  void initState() {
    super.initState();
    _value = ref.read(feedProvider).tickRate.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.speed, size: 18),
          const SizedBox(width: 8),
          Text(
            '${_value.toInt()} tick/s',
            style: const TextStyle(fontSize: 12),
          ),
          Expanded(
            child: Slider(
              min: 1,
              max: 10,
              divisions: 9,
              value: _value,
              label: '${_value.toInt()}',
              onChanged: (v) {
                setState(() => _value = v);
                ref.read(feedProvider).setTickRate(v.toInt());
              },
            ),
          ),
        ],
      ),
    );
  }
}
