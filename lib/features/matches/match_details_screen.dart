import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/models/match.dart';

class MatchDetailsScreen extends StatefulWidget {
  const MatchDetailsScreen({super.key, required this.match});
  static const routeName = '/match';

  final Match match;

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> with SingleTickerProviderStateMixin {
  late final StreamController<Map<String, int>> _statStream;

  @override
  void initState() {
    super.initState();
    _statStream = StreamController.broadcast();
    Timer.periodic(const Duration(seconds: 2), (timer) {
      _statStream.add({
        'possession': 45 + timer.tick % 10,
        'shots': 5 + timer.tick,
        'passes': 300 + timer.tick * 3,
      });
    });
  }

  @override
  void dispose() {
    _statStream.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text('${match.home.name} vs ${match.away.name}')),
          body: Column(
            children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: GlassCard(
                child: Column(
                  children: [
                    Text(match.league),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _teamScore(match.home.name, match.homeScore),
                        Column(
                          children: [
                            Text(match.status, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            Text(match.venue),
                          ],
                        ),
                        _teamScore(match.away.name, match.awayScore),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            TabBar(
              tabs: [
                Tab(text: l10n.t('overview').toUpperCase()),
                Tab(text: l10n.t('stats').toUpperCase()),
                Tab(text: l10n.t('lineups').toUpperCase()),
                Tab(text: l10n.t('play_by_play').toUpperCase()),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _OverviewTab(match: match),
                  _StatsTab(stream: _statStream.stream),
                  const _LineupTab(),
                  const _TimelineTab(),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamScore(String name, int score) {
    return Column(
      children: [
        CircleAvatar(child: Text(name.substring(0, 2).toUpperCase())),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('$score', style: const TextStyle(fontSize: 32, fontFamily: 'RobotoMono')),
      ],
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.match});
  final Match match;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Stack(
            alignment: Alignment.center,
            children: const [
              Image(
                image: NetworkImage('https://images.unsplash.com/photo-1461896836934-ffe607ba8211'),
                height: 180,
                fit: BoxFit.cover,
              ),
              Icon(Icons.play_circle_outline, size: 64, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Stadium'),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: const Image(
                  image: NetworkImage('https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf'),
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(match.venue),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsTab extends StatelessWidget {
  const _StatsTab({required this.stream});
  final Stream<Map<String, int>> stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, int>>(
      stream: stream,
      builder: (context, snapshot) {
        final stats = snapshot.data ?? {'possession': 50, 'shots': 7, 'passes': 320};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: stats.entries
              .map((e) => _StatRow(label: e.key.toUpperCase(), value: e.value.toDouble(), total: 100))
              .toList(),
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value, required this.total});
  final String label;
  final double value;
  final double total;

  @override
  Widget build(BuildContext context) {
    final percent = value / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ${(percent * 100).toStringAsFixed(0)}%'),
          const SizedBox(height: 6),
          Stack(
            children: [
              Container(height: 8, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8))),
              FractionallySizedBox(
                widthFactor: percent.clamp(0, 1),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(colors: [Color(0xFF2CD9FF), Color(0xFF5D5FEF)]),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineupTab extends StatelessWidget {
  const _LineupTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(colors: [Color(0x3329CC6A), Color(0x3324C7D9)]),
            ),
            child: Stack(
              children: List.generate(
                10,
                (index) => Positioned(
                  left: (index % 5) * 60 + 12,
                  top: (index ~/ 5) * 90 + 16,
                  child: Column(
                    children: [
                      CircleAvatar(child: Text('${index + 1}')),
                      const SizedBox(height: 4),
                      const Text('PLY'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          11,
          (index) => ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text('Player ${index + 1}'),
            subtitle: const Text('Position'),
          ),
        ),
      ],
    );
  }
}

class _TimelineTab extends StatelessWidget {
  const _TimelineTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (context, index) {
        return ListTile(
          leading: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("${index * 10}'"),
            ],
          ),
          title: Text(index.isEven ? 'Goal by Home' : 'Yellow card'),
          subtitle: const Text('Assist by teammate'),
        );
      },
    );
  }
}
