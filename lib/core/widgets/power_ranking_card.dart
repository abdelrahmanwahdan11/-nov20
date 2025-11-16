import 'package:flutter/material.dart';

import '../../data/models/power_ranking.dart';
import '../localization/app_localizations.dart';
import 'glass_card.dart';

class PowerRankingCard extends StatelessWidget {
  const PowerRankingCard({
    super.key,
    required this.ranking,
    this.onTap,
  });

  final PowerRanking ranking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trendColor = ranking.rising ? Colors.greenAccent : Colors.amberAccent;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [ranking.accentColor, ranking.accentColor.withOpacity(0.4)],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '#${ranking.position}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ranking.teamName, style: Theme.of(context).textTheme.titleMedium),
                    Text('${l10n.t('power_ranking_form')} · ${ranking.formIndex.toStringAsFixed(1)}'),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: ranking.accentColor.withOpacity(0.15),
                ),
                child: Text(l10n.t(ranking.trendLabelKey)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(ranking.badgeUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.t(ranking.summaryKey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetricBadge(label: l10n.t('power_ranking_momentum'), value: '${(ranking.momentum * 100).round()}%'),
              const SizedBox(width: 8),
              _MetricBadge(label: l10n.t('power_ranking_highlight'), value: ranking.highlightValue),
              const Spacer(),
              Icon(Icons.trending_up, color: trendColor),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withOpacity(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.white70)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
