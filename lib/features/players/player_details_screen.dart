import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/injury_report.dart';
import '../../data/models/season_award.dart';
import '../../data/models/player.dart';
import '../../data/models/scouting_report.dart';
import '../../data/models/training_session.dart';
import '../comparison/comparison_screen.dart';

class PlayerDetailsScreen extends StatelessWidget {
  const PlayerDetailsScreen({super.key, required this.player});
  static const routeName = '/player';

  final Player player;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(player.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.compare_arrows),
                onPressed: () => Navigator.of(context).pushNamed(ComparisonScreen.routeName, arguments: player),
              ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(text: l10n.t('overview').toUpperCase()),
                Tab(text: l10n.t('stats').toUpperCase()),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _Overview(player: player),
              _Stats(player: player),
            ],
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.player});
  final Player player;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    InjuryReport? report;
    for (final injury in injuryReports) {
      if (injury.playerId == player.id) {
        report = injury;
        break;
      }
    }
    final focusSessions = trainingSessions.where((session) => session.club == player.club).toList();
    final honors = fetchAwardsForWinner(player.id)
        .where((award) => award.winnerType == SeasonAwardType.player)
        .toList();
    final scouting = fetchScoutingForPlayer(player.id);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Hero(
          tag: player.id,
          child: GlassCard(
            child: Column(
              children: [
                CircleAvatar(radius: 56, backgroundImage: NetworkImage(player.photoUrl)),
                const SizedBox(height: 16),
                Text(player.name, style: Theme.of(context).textTheme.headlineSmall),
                Text('${player.position} • #${player.jersey}'),
                Text(player.club),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {},
                  child: Text(l10n.t('follow')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('readiness'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(report == null ? Icons.check_circle : Icons.warning_amber_rounded,
                      color: report == null ? Colors.greenAccent : Colors.amberAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report == null ? l10n.t('injury_free') : l10n.t(report.statusKey),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(report == null
                            ? l10n.t('fitness_ready')
                            : '${l10n.t('return_expected')}: ${_formatDate(report!.returnDate)}'),
                      ],
                    ),
                  ),
                ],
              ),
              if (report != null) ...[
                const SizedBox(height: 8),
                Text(report.description),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('season_summary'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  _InfoChip(label: l10n.t('goals'), value: '${player.goals}'),
                  _InfoChip(label: l10n.t('assists'), value: '${player.assists}'),
                  _InfoChip(label: l10n.t('appearances'), value: '${player.appearances}'),
                  _InfoChip(label: l10n.t('rating'), value: player.rating.toStringAsFixed(1)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (honors.isNotEmpty)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('player_honors'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: honors
                      .map((award) => _PlayerHonorChip(
                            title: l10n.t(award.titleKey),
                            subtitle: '${l10n.t(award.highlightLabelKey)} ${award.highlightValue}',
                            metric: '${l10n.t(award.metricLabelKey)} ${award.metricValue}',
                            color: award.accentColor,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        if (honors.isNotEmpty) const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('player_profile'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text(player.club)),
                  Expanded(child: Text('Mins • ${player.appearances * 85}')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (focusSessions.isNotEmpty)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('training_sessions'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (int i = 0; i < focusSessions.length; i++) ...[
                  _TrainingFocusRow(session: focusSessions[i]),
                  if (i != focusSessions.length - 1) const Divider(height: 24),
                ],
              ],
            ),
          ),
        if (focusSessions.isNotEmpty) const SizedBox(height: 16),
        if (scouting.isNotEmpty)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('scouting_lab'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (int i = 0; i < scouting.length; i++) ...[
                  _ScoutingReportTile(report: scouting[i]),
                  if (i != scouting.length - 1) const Divider(height: 20),
                ],
              ],
            ),
          ),
        if (scouting.isNotEmpty) const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('heatmap'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: const Image(
                  image: NetworkImage('https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf'),
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrainingFocusRow extends StatelessWidget {
  const _TrainingFocusRow({required this.session});

  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = _formatDateTime(session.dateTime);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(session.title, style: Theme.of(context).textTheme.titleSmall)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.08),
              ),
              child: Text('${l10n.t('session_intensity')}: ${session.intensity}'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('${l10n.t('training_focus')}: ${session.focus}'),
        Text('${l10n.t('coach_notes')}: ${session.coachNote}', maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(date, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month • $hour:$minute';
  }
}

class _ScoutingReportTile extends StatelessWidget {
  const _ScoutingReportTile({required this.report});

  final ScoutingReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white.withOpacity(0.08),
              ),
              child: Text(l10n.t(report.tagKey)),
            ),
            const Spacer(),
            Text('${l10n.t('scouting_insight_score')}: ${report.impactScore.toStringAsFixed(0)}'),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.t(report.summaryKey)),
        const SizedBox(height: 12),
        Text(l10n.t('scouting_strengths').toUpperCase(),
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: report.strengthKeys
              .map((key) => Chip(
                    label: Text(l10n.t(key)),
                    backgroundColor: Colors.green.withOpacity(0.2),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Text(l10n.t('scouting_growth').toUpperCase(),
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: report.growthKeys
              .map((key) => Chip(
                    label: Text(l10n.t(key)),
                    backgroundColor: Colors.amber.withOpacity(0.2),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _PlayerHonorChip extends StatelessWidget {
  const _PlayerHonorChip({
    required this.title,
    required this.subtitle,
    required this.metric,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String metric;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [color.withOpacity(0.25), color.withOpacity(0.05)]),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(metric, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month';
}

class _Stats extends StatelessWidget {
  const _Stats({required this.player});
  final Player player;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = [
      MapEntry(l10n.t('goals'), '${player.goals}'),
      MapEntry(l10n.t('assists'), '${player.assists}'),
      MapEntry(l10n.t('appearances'), '${player.appearances}'),
      MapEntry(l10n.t('rating'), player.rating.toStringAsFixed(1)),
      MapEntry(l10n.t('chances_created'), '${player.chancesCreated}'),
      MapEntry(l10n.t('shots'), '${player.shots}'),
    ];
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final entry = stats[index];
        return _StatCard(label: entry.key, value: entry.value);
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
