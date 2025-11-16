import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/power_ranking.dart';
import '../../data/models/season_award.dart';
import '../../data/models/season_story.dart';
import '../../data/models/team.dart';
import '../comparison/comparison_screen.dart';

class ClubDetailsScreen extends StatelessWidget {
  const ClubDetailsScreen({super.key, required this.club});
  static const routeName = '/club';

  final Team club;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: NestedScrollView(
            headerSliverBuilder: (context, inner) {
              return [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  expandedHeight: 260,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(club.name),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(club.logoUrl, fit: BoxFit.cover),
                        Container(color: Colors.black45),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                ComparisonScreen.routeName,
                                arguments: club,
                              ),
                              child: Text(l10n.t('compare')),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  bottom: TabBar(
                    tabs: [
                      Tab(text: l10n.t('ranking')),
                      Tab(text: l10n.t('schedule')),
                      Tab(text: l10n.t('videos')),
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: [
                _RankingTab(club: club),
                _ScheduleTab(club: club),
                const _VideosTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RankingTab extends StatelessWidget {
  const _RankingTab({required this.club});
  final Team club;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leagueRows = fetchStandingsByLeague(club.league);
    SeasonStory? journey;
    try {
      journey = seasonStories.firstWhere((story) => story.teamId == club.id);
    } catch (_) {
      journey = null;
    }
    final honors = fetchAwardsForWinner(club.id)
        .where((award) => award.winnerType == SeasonAwardType.club)
        .toList();
    final PowerRanking? ranking = fetchPowerRankingForTeam(club.id);
    final children = <Widget>[];
    if (journey != null) {
      children.add(_SeasonStoryPanel(story: journey!, l10n: l10n));
      children.add(const SizedBox(height: 16));
    }
    if (ranking != null) {
      children.add(_PowerRankingPanel(entry: ranking, l10n: l10n));
      children.add(const SizedBox(height: 16));
    }
    if (honors.isNotEmpty) {
      children.add(_ClubHonorPanel(honors: honors, l10n: l10n));
      children.add(const SizedBox(height: 16));
    }
    for (final row in leagueRows) {
      final isClub = row.teamName.contains(club.name);
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GlassCard(
            child: ListTile(
              title: Text(row.teamName),
              leading: Text('${row.position}'),
              trailing: Text('${row.points} pts'),
              tileColor: isClub ? Colors.white12 : Colors.transparent,
            ),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.club});
  final Team club;

  @override
  Widget build(BuildContext context) {
    final upcoming = matches.where((m) => m.home.id == club.id || m.away.id == club.id).take(5).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: upcoming.length,
      itemBuilder: (context, index) {
        final match = upcoming[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GlassCard(
            child: ListTile(
              title: Text('${match.home.name} vs ${match.away.name}'),
              subtitle: Text('${match.dateTime.day}/${match.dateTime.month} · ${match.dateTime.hour}:${match.dateTime.minute.toString().padLeft(2, '0')}'),
            ),
          ),
        );
      },
    );
  }
}

class _VideosTab extends StatelessWidget {
  const _VideosTab();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return GlassCard(
          child: Stack(
            fit: StackFit.expand,
            children: const [
              Image(image: NetworkImage('https://images.unsplash.com/photo-1461896836934-ffe607ba8211'), fit: BoxFit.cover),
              Icon(Icons.play_circle_outline, size: 48),
            ],
          ),
        );
      },
    );
  }
}

class _SeasonStoryPanel extends StatelessWidget {
  const _SeasonStoryPanel({required this.story, required this.l10n});

  final SeasonStory story;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(story.heroImage, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('season_journey'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(l10n.t(story.titleKey)),
                const SizedBox(height: 12),
                Text('${l10n.t('season_journey_progress')} ${(story.progress * 100).round()}%'),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: story.progress.clamp(0, 1)),
                const SizedBox(height: 12),
                Text(l10n.t('season_journey_focus'), style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(l10n.t(story.focusKey)),
                const SizedBox(height: 12),
                Text(l10n.t('journey_milestones'), style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                ...story.milestones.map(
                  (moment) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.t(moment.labelKey), style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(l10n.t(moment.descriptionKey), style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PowerRankingPanel extends StatelessWidget {
  const _PowerRankingPanel({required this.entry, required this.l10n});

  final PowerRanking entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(entry.badgeUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${l10n.t('power_grid')} · #${entry.position}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(l10n.t(entry.trendLabelKey)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: entry.accentColor.withOpacity(0.2),
                ),
                child: Text('${l10n.t('power_ranking_form')} ${entry.formIndex.toStringAsFixed(1)}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.t(entry.summaryKey)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.t('power_ranking_momentum').toUpperCase(),
                        style: const TextStyle(fontSize: 12, color: Colors.white60)),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: entry.momentum.clamp(0, 1),
                      color: entry.accentColor,
                      backgroundColor: Colors.white12,
                    ),
                    const SizedBox(height: 4),
                    Text('${(entry.momentum * 100).round()}%'),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.t('power_ranking_highlight')}: ${entry.highlightValue}'),
                  Text('${l10n.t('power_ranking_trend')}: ${l10n.t(entry.trendLabelKey)}'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClubHonorPanel extends StatelessWidget {
  const _ClubHonorPanel({required this.honors, required this.l10n});

  final List<SeasonAward> honors;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.t('club_honors'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...honors.map(
            (award) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(colors: [award.accentColor, award.accentColor.withOpacity(0.4)]),
                    ),
                    child: const Icon(Icons.emoji_events, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.t(award.titleKey), style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${l10n.t(award.highlightLabelKey)} ${award.highlightValue}'),
                      ],
                    ),
                  ),
                  Text('${l10n.t(award.metricLabelKey)}\n${award.metricValue}',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
