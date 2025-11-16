import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/models/player.dart';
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
