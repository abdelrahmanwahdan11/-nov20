import 'package:flutter/material.dart';

class DualStatBar extends StatelessWidget {
  const DualStatBar({
    super.key,
    required this.label,
    required this.homeValue,
    required this.awayValue,
    this.precision = 0,
  });

  final String label;
  final double homeValue;
  final double awayValue;
  final int precision;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = (homeValue + awayValue).clamp(1, double.infinity);
    final homeRatio = (homeValue / total).clamp(0, 1);
    final awayRatio = (awayValue / total).clamp(0, 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _valueTile(homeValue, homeRatio, colors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _valueTile(awayValue, awayRatio, colors.secondary)),
          ],
        ),
      ],
    );
  }

  Widget _valueTile(double value, double ratio, Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white12,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            height: 44,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [ratio, ratio],
                colors: [color.withOpacity(0.35), Colors.transparent],
              ),
            ),
          ),
        ),
        Text(value.toStringAsFixed(precision), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
