import 'package:flutter/material.dart';

import '../../core/controllers/live_ticker_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/dual_stat_bar.dart';
import '../../core/widgets/fan_pulse_card.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/broadcast_link.dart';
import '../../data/models/fan_pulse.dart';
import '../../data/models/live_ticker.dart';
import '../../data/models/match.dart';

class MatchDetailsScreen extends StatefulWidget {
  const MatchDetailsScreen({super.key, required this.match});
  static const routeName = '/match';

  final Match match;

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final LiveTickerController _tickerController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tickerController = LiveTickerController(widget.match);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tickerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${match.home.name} vs ${match.away.name}'),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: l10n.t('overview').toUpperCase()),
              Tab(text: l10n.t('stats').toUpperCase()),
              Tab(text: l10n.t('lineups').toUpperCase()),
              Tab(text: l10n.t('play_by_play').toUpperCase()),
            ],
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 12),
            ValueListenableBuilder<LiveTickerSnapshot>(
              valueListenable: _tickerController.notifier,
              builder: (context, snapshot, _) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _MatchHeader(match: match, snapshot: snapshot),
                );
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _OverviewTab(match: match, ticker: _tickerController.notifier),
                  _StatsTab(ticker: _tickerController.notifier),
                  const _LineupTab(),
                  _TimelineTab(match: match, ticker: _tickerController.notifier),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchHeader extends StatelessWidget {
  const _MatchHeader({required this.match, required this.snapshot});

  final Match match;
  final LiveTickerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(match.league, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _teamScore(match.home.name, snapshot.homeScore),
              Column(
                children: [
                  Chip(label: Text('${snapshot.minute}${l10n.t('minute_suffix')}')),
                  const SizedBox(height: 8),
                  Text(match.status, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  Text(match.venue),
                ],
              ),
              _teamScore(match.away.name, snapshot.awayScore),
            ],
          ),
        ],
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

class _OverviewTab extends StatefulWidget {
  const _OverviewTab({required this.match, required this.ticker});

  final Match match;
  final ValueListenable<LiveTickerSnapshot> ticker;

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  final Map<String, String> _votes = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final match = widget.match;
    final polls = fetchFanPulseForMatch(match.id);
    final streams = fetchBroadcastLinks(match.id);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: const Image(
                  image: NetworkImage('https://images.unsplash.com/photo-1461896836934-ffe607ba8211'),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Column(
                children: [
                  const Icon(Icons.play_circle_outline, size: 64, color: Colors.white),
                  Text(l10n.t('highlights')),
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
              Text(l10n.t('stadium'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: const Image(
                  image: NetworkImage('https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf'),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(match.venue),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<LiveTickerSnapshot>(
          valueListenable: widget.ticker,
          builder: (context, snapshot, _) {
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('live_momentum'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _overviewChip(l10n.t('possession'), '${snapshot.stats.possessionHome}/${snapshot.stats.possessionAway}%'),
                      _overviewChip(l10n.t('shots'), '${snapshot.stats.shotsHome}-${snapshot.stats.shotsAway}'),
                      _overviewChip(l10n.t('passes'), '${snapshot.stats.passesHome}-${snapshot.stats.passesAway}'),
                      _overviewChip(l10n.t('danger_attacks'), '${snapshot.stats.dangerHome}-${snapshot.stats.dangerAway}'),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        if (polls.isNotEmpty) ...[
          const SizedBox(height: 16),
          ...polls.map(
            (poll) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FanPulseCard(
                poll: poll,
                translate: l10n.t,
                selectedOptionId: _votes[poll.id],
                onVote: (optionId) => setState(() => _votes[poll.id] = optionId),
              ),
            ),
          ),
        ],
        if (streams.isNotEmpty) ...[
          const SizedBox(height: 8),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('broadcast_partners'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                ...streams.map(
                  (link) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        CircleAvatar(backgroundImage: NetworkImage(link.logoUrl)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(link.provider, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('${link.qualityLabel} • ${l10n.t('broadcast_language')}: ${link.language.toUpperCase()}'),
                            ],
                          ),
                        ),
                        const Icon(Icons.open_in_new, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _overviewChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _StatsTab extends StatelessWidget {
  const _StatsTab({required this.ticker});

  final ValueListenable<LiveTickerSnapshot> ticker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<LiveTickerSnapshot>(
      valueListenable: ticker,
      builder: (context, snapshot, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DualStatBar(label: l10n.t('possession'), homeValue: snapshot.stats.possessionHome.toDouble(), awayValue: snapshot.stats.possessionAway.toDouble()),
            const SizedBox(height: 16),
            DualStatBar(label: l10n.t('shots'), homeValue: snapshot.stats.shotsHome.toDouble(), awayValue: snapshot.stats.shotsAway.toDouble()),
            const SizedBox(height: 16),
            DualStatBar(label: l10n.t('passes'), homeValue: snapshot.stats.passesHome.toDouble(), awayValue: snapshot.stats.passesAway.toDouble()),
            const SizedBox(height: 16),
            DualStatBar(label: l10n.t('danger_attacks'), homeValue: snapshot.stats.dangerHome.toDouble(), awayValue: snapshot.stats.dangerAway.toDouble()),
          ],
        );
      },
    );
  }
}

class _LineupTab extends StatelessWidget {
  const _LineupTab();

  @override
  Widget build(BuildContext context) {
    final players = List.generate(11, (index) => 'Player ${index + 1}');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Container(
            height: 230,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(colors: [Color(0x3329CC6A), Color(0x3324C7D9)]),
            ),
            child: Stack(
              children: [
                for (int i = 0; i < players.length; i++)
                  Positioned(
                    left: 20.0 + (i % 4) * 70,
                    top: 16.0 + (i ~/ 4) * 70,
                    child: Column(
                      children: [
                        CircleAvatar(radius: 18, child: Text('${i + 1}')),
                        const SizedBox(height: 4),
                        const Text('PLY', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...players.map(
          (player) => ListTile(
            leading: CircleAvatar(child: Text(player.split(' ').last)),
            title: Text(player),
            subtitle: const Text('Position'),
          ),
        ),
      ],
    );
  }
}

class _TimelineTab extends StatelessWidget {
  const _TimelineTab({required this.match, required this.ticker});

  final Match match;
  final ValueListenable<LiveTickerSnapshot> ticker;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LiveTickerSnapshot>(
      valueListenable: ticker,
      builder: (context, snapshot, _) {
        if (snapshot.events.isEmpty) {
          return Center(child: Text(AppLocalizations.of(context).t('no_events')));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.events.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white12),
          itemBuilder: (context, index) {
            final event = snapshot.events[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: event.type.color(Theme.of(context).colorScheme).withOpacity(0.2),
                child: Icon(event.type.icon, color: event.type.color(Theme.of(context).colorScheme)),
              ),
              title: Text(event.description),
              subtitle: Text('${event.minute}${AppLocalizations.of(context).t('minute_suffix')}'),
              trailing: Text(event.isHome ? match.home.name : match.away.name),
            );
          },
        );
      },
    );
  }
}
