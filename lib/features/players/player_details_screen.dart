import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/player.dart';
import '../comparison/comparison_screen.dart';

class PlayerDetailsScreen extends StatelessWidget {
  const PlayerDetailsScreen({super.key, required this.player});
  static const routeName = '/player';

  final Player player;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(player.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.compare_arrows),
              onPressed: () => Navigator.of(context).pushNamed(ComparisonScreen.routeName, arguments: player),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _Overview(player: player),
            _Stats(player: player),
          ],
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
                CircleAvatar(radius: 48, backgroundImage: NetworkImage(player.photoUrl)),
                const SizedBox(height: 16),
                Text(player.name, style: Theme.of(context).textTheme.headlineSmall),
                Text('${player.position} • #${player.jersey}'),
                Text(player.club),
                const SizedBox(height: 12),
                Text('2025 ${l10n.t('overview')}'),
              ],
            ),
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
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.2, crossAxisSpacing: 16, mainAxisSpacing: 16),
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
