import 'package:flutter/material.dart';

import '../../data/models/fan_pulse.dart';
import 'glass_card.dart';

class FanPulseCard extends StatelessWidget {
  const FanPulseCard({
    super.key,
    required this.poll,
    required this.translate,
    this.selectedOptionId,
    this.onVote,
  });

  final FanPulse poll;
  final String? selectedOptionId;
  final ValueChanged<String>? onVote;
  final String Function(String key) translate;

  @override
  Widget build(BuildContext context) {
    final hasVote = selectedOptionId != null;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Chip(label: Text(translate(poll.tagKey))),
              const Spacer(),
              if (poll.sponsoredBy != null)
                Text(
                  poll.sponsoredBy!,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            translate(poll.questionKey),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...poll.options.map((option) {
            final selected = selectedOptionId == option.id;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onVote == null ? null : () => onVote!(option.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white.withOpacity(0.1),
                    ),
                    gradient: selected
                        ? LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary.withOpacity(0.4),
                              Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                            ],
                          )
                        : null,
                    color: selected ? null : Colors.white.withOpacity(0.02),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        translate(option.labelKey),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: option.percent / 100,
                          minHeight: 6,
                          backgroundColor: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${option.percent.toStringAsFixed(0)}%'),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 12),
          Text(
            translate(hasVote ? 'fan_pulse_locked' : 'fan_pulse_cta'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
