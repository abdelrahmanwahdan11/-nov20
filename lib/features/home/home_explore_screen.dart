import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

import '../../core/controllers/live_ticker_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/fan_pulse_card.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/power_ranking_card.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/fan_pulse.dart';
import '../../data/models/injury_report.dart';
import '../../data/models/live_ticker.dart';
import '../../data/models/match.dart';
import '../../data/models/momentum_report.dart';
import '../../data/models/power_ranking.dart';
import '../../data/models/season_award.dart';
import '../../data/models/season_story.dart';
import '../../data/models/player.dart';
import '../../data/models/standing.dart';
import '../../data/models/tactical_insight.dart';
import '../../data/models/training_session.dart';
import '../comparison/comparison_screen.dart';
import '../matches/match_details_screen.dart';
import '../news/news_screen.dart';
import '../players/player_details_screen.dart';
import '../search/global_search_delegate.dart';
import '../standings/standings_screen.dart';

class HomeExploreScreen extends StatefulWidget {
  const HomeExploreScreen({super.key});

  @override
  State<HomeExploreScreen> createState() => _HomeExploreScreenState();
}

class _HomeExploreScreenState extends State<HomeExploreScreen> {
  late final LiveTickerController _tickerController;
  late final PageController _insightController;
  late final PageController _pulseController;
  Timer? _insightTimer;
  Timer? _pulseTimer;
  int _insightIndex = 0;
  int _pulseIndex = 0;
  final Map<String, String> _fanPulseVotes = {};

  @override
  void initState() {
    super.initState();
    _tickerController = LiveTickerController(matches.first);
    _insightController = PageController(viewportFraction: 0.88);
    _pulseController = PageController(viewportFraction: 0.9);
    if (tacticalInsights.isNotEmpty) {
      _insightTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted) return;
        final next = (_insightIndex + 1) % tacticalInsights.length;
        _insightController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
        setState(() => _insightIndex = next);
      });
    }
    if (fanPulsePolls.length > 1) {
      _pulseTimer = Timer.periodic(const Duration(seconds: 7), (_) {
        if (!mounted) return;
        final next = (_pulseIndex + 1) % fanPulsePolls.length;
        _pulseController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
        setState(() => _pulseIndex = next);
      });
    }
  }

  @override
  void dispose() {
    _tickerController.dispose();
    _insightController.dispose();
    _pulseController.dispose();
    _insightTimer?.cancel();
    _pulseTimer?.cancel();
    super.dispose();
  }

  void _onPulseVote(String pollId, String optionId) {
    setState(() => _fanPulseVotes[pollId] = optionId);
  }

  void _openInsightSheet(TacticalInsight insight) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('insight_sheet_title'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Text(l10n.t(insight.titleKey), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(l10n.t(insight.descriptionKey)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(backgroundImage: NetworkImage(insight.badgeUrl)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(insight.teamName, style: Theme.of(context).textTheme.bodyLarge)),
                    Chip(
                      backgroundColor: (insight.positive ? Colors.green : Colors.red).withOpacity(0.2),
                      label: Text(
                        '${insight.changePercent > 0 ? '+' : ''}${insight.changePercent.toStringAsFixed(1)}%',
                        style: TextStyle(color: insight.positive ? Colors.greenAccent : Colors.redAccent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(insight.metric, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
                const SizedBox(height: 16),
                Text(l10n.t('insight_sheet_cta'), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAwardSheet(SeasonAward award) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(backgroundImage: NetworkImage(award.imageUrl)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.t(award.titleKey), style: Theme.of(context).textTheme.titleMedium),
                          Text(award.winnerName, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: award.accentColor.withOpacity(0.2),
                      ),
                      child: Text('${l10n.t(award.highlightLabelKey)} ${award.highlightValue}'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.t(award.descriptionKey)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('${l10n.t(award.metricLabelKey)}: ${award.metricValue}')),
                    TextButton(onPressed: () {}, child: Text(l10n.t('award_learn_more'))),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPowerRankingSheet(PowerRanking ranking) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('power_ranking_sheet_title'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(backgroundImage: NetworkImage(ranking.badgeUrl), radius: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ranking.teamName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          Text('#${ranking.position} · ${l10n.t(ranking.trendLabelKey)}'),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: ranking.accentColor.withOpacity(0.2),
                      ),
                      child: Text('${l10n.t('power_ranking_form')} ${ranking.formIndex.toStringAsFixed(1)}'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.t(ranking.summaryKey)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.t('power_ranking_momentum').toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white60)),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: ranking.momentum.clamp(0, 1),
                            color: ranking.accentColor,
                            backgroundColor: Colors.white12,
                          ),
                          const SizedBox(height: 4),
                          Text('${(ranking.momentum * 100).round()}%'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${l10n.t('power_ranking_highlight')}: ${ranking.highlightValue}'),
                        Text('${l10n.t('power_ranking_trend')}: ${l10n.t(ranking.trendLabelKey)}'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final featured = matches.first;
    final insights = tacticalInsights;
    final injuries = injuryReports;
    final sessions = trainingSessions;
    final List<FanPulse> polls = fanPulsePolls;
    final powerGrid = fetchPowerGrid(take: 4);
    final formReports = momentumReports;
    final journeys = seasonStories;
    final honors = seasonAwards;
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.t('home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => showSearch(context: context, delegate: GlobalSearchDelegate(l10n: l10n)),
            ),
          ],
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                ValueListenableBuilder<LiveTickerSnapshot>(
                  valueListenable: _tickerController.notifier,
                  builder: (context, snapshot, _) {
                    return Column(
                      children: [
                        _HeroCard(match: featured, snapshot: snapshot),
                        const SizedBox(height: 16),
                        _LiveTickerStrip(match: featured, snapshot: snapshot),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStatCard(
                                label: l10n.t('possession'),
                                home: '${snapshot.stats.possessionHome}%',
                                away: '${snapshot.stats.possessionAway}%',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MiniStatCard(
                                label: l10n.t('shots'),
                                home: '${snapshot.stats.shotsHome}',
                                away: '${snapshot.stats.shotsAway}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStatCard(
                                label: l10n.t('passes'),
                                home: '${snapshot.stats.passesHome}',
                                away: '${snapshot.stats.passesAway}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MiniStatCard(
                                label: l10n.t('danger_attacks'),
                                home: '${snapshot.stats.dangerHome}',
                                away: '${snapshot.stats.dangerAway}',
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(l10n.t('today_matches'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 6,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      return SizedBox(
                        width: 260,
                        child: GlassCard(
                          onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(match.league.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _TeamColumn(name: match.home.name, logo: match.home.logoUrl, score: match.homeScore.toString()),
                                  Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(18),
                                          color: match.status == 'LIVE' ? Theme.of(context).colorScheme.error : Colors.green,
                                        ),
                                        child: Text(match.status, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(height: 6),
                                      Text('${match.dateTime.hour}:${match.dateTime.minute.toString().padLeft(2, '0')}'),
                                    ],
                                  ),
                                  _TeamColumn(name: match.away.name, logo: match.away.logoUrl, score: match.awayScore.toString()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.t('quick_access'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _QuickAccessButton(
                      label: l10n.t('matches'),
                      icon: IconlyLight.calendar,
                      onTap: () => AppRouter.navController?.value = 1,
                    ),
                    _QuickAccessButton(
                      label: l10n.t('standings'),
                      icon: IconlyLight.graph,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StandingsScreen()),
                      ),
                    ),
                    _QuickAccessButton(
                      label: l10n.t('news'),
                      icon: IconlyLight.paper,
                      onTap: () => Navigator.of(context).pushNamed(NewsScreen.routeName),
                    ),
                    _QuickAccessButton(
                      label: l10n.t('clubs'),
                      icon: IconlyLight.discovery,
                      onTap: () => AppRouter.navController?.value = 2,
                    ),
                  ],
                ),
                if (polls.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('fan_pulse'),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.t('fan_pulse_subtitle'), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Text('${_pulseIndex + 1}/${polls.length}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 250,
                    child: PageView.builder(
                      controller: _pulseController,
                      onPageChanged: (value) => setState(() => _pulseIndex = value),
                      itemCount: polls.length,
                      itemBuilder: (context, index) {
                        final poll = polls[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: FanPulseCard(
                            poll: poll,
                            translate: l10n.t,
                            selectedOptionId: _fanPulseVotes[poll.id],
                            onVote: (optionId) => _onPulseVote(poll.id, optionId),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                if (injuries.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _InjuryWatchSection(l10n: l10n, reports: injuries.take(4).toList()),
                ],
                if (sessions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _TrainingTimelineSection(l10n: l10n, sessions: sessions.take(3).toList()),
                ],
                if (formReports.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _MomentumSection(l10n: l10n, reports: formReports),
                ],
                if (powerGrid.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _PowerGridSection(
                    l10n: l10n,
                    entries: powerGrid,
                    onCardTap: _openPowerRankingSheet,
                  ),
                ],
                if (journeys.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SeasonJourneySection(
                    l10n: l10n,
                    stories: journeys.take(3).toList(),
                    onStoryTap: _openJourneySheet,
                  ),
                ],
                if (honors.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SeasonHonorsSection(
                    l10n: l10n,
                    awards: honors.take(4).toList(),
                    onAwardTap: _openAwardSheet,
                  ),
                ],
                const SizedBox(height: 24),
                _StandingsPreview(title: l10n.t('standings_snapshot')),
                const SizedBox(height: 24),
                if (insights.isNotEmpty)
                  _TacticalInsightsDeck(
                    l10n: l10n,
                    insights: insights,
                    controller: _insightController,
                    currentIndex: _insightIndex,
                    onPageChanged: (value) => setState(() => _insightIndex = value),
                    onInsightTap: _openInsightSheet,
                  ),
                if (insights.isNotEmpty) const SizedBox(height: 24),
                _SpotlightCarousel(title: l10n.t('spotlight_players')),
                const SizedBox(height: 24),
                GlassCard(
                  onTap: () => Navigator.of(context).pushNamed(ComparisonScreen.routeName),
                  child: Row(
                    children: [
                      const Icon(IconlyLight.swap),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.t('comparison'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text(l10n.t('compare_mode')),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.85),
                    itemCount: news.length,
                    itemBuilder: (context, index) {
                      final article = news[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.network(article.imageUrl, width: double.infinity, fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(article.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(article.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 120),
              ],
            ),
            Positioned(
              right: 24,
              bottom: 24,
              child: FloatingActionButton(
                heroTag: 'ai_info',
                backgroundColor: Theme.of(context).colorScheme.secondary,
                onPressed: () => showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.t('ai_insights'), style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Text('${l10n.t('match_day_live')} · Nova AI'),
                      ],
                    ),
                  ),
                ),
                child: const Icon(IconlyBold.info_square),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InjuryWatchSection extends StatelessWidget {
  const _InjuryWatchSection({required this.l10n, required this.reports});

  final AppLocalizations l10n;
  final List<InjuryReport> reports;

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.t('injury_watch'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reports.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final report = reports[index];
              final color = _statusColor(report.statusKey);
              return SizedBox(
                width: 240,
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(backgroundImage: NetworkImage(report.imageUrl)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              report.playerName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: color.withOpacity(0.15),
                        ),
                        child: Text(l10n.t(report.statusKey), style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      Text(report.type, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text('${l10n.t('return_expected')}: ${_formatDate(report.returnDate)}',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(report.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openJourneySheet(SeasonStory story) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('season_journey_view_full'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(story.heroImage, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.t(story.titleKey), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(l10n.t(story.subtitleKey)),
                  const SizedBox(height: 16),
                  Text('${l10n.t('season_journey_progress')} ${(story.progress * 100).round()}%'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: story.progress.clamp(0, 1)),
                  const SizedBox(height: 16),
                  Text(l10n.t('season_journey_focus'), style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(l10n.t(story.focusKey)),
                  const SizedBox(height: 16),
                  Text(l10n.t('journey_milestones'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ...story.milestones.map(
                    (moment) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.t(moment.labelKey), style: const TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(l10n.t(moment.descriptionKey)),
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
          ),
        );
      },
    );
  }

  Color _statusColor(String statusKey) {
    switch (statusKey) {
      case 'fitness_out':
        return Colors.redAccent;
      case 'fitness_questionable':
        return Colors.amberAccent;
      default:
        return Colors.greenAccent;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }
}

class _TrainingTimelineSection extends StatelessWidget {
  const _TrainingTimelineSection({required this.l10n, required this.sessions});

  final AppLocalizations l10n;
  final List<TrainingSession> sessions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.t('nova_lab'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...sessions.map((session) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                onTap: () => _openSessionSheet(context, session),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(session.imageUrl, width: 64, height: 64, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(session.title, style: Theme.of(context).textTheme.titleMedium),
                              Text('${session.club} • ${_formatDateTime(session.dateTime)}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white.withOpacity(0.08),
                          ),
                          child: Text('${l10n.t('session_intensity')}: ${session.intensity}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('${l10n.t('training_focus')}: ${session.focus}'),
                    const SizedBox(height: 4),
                    Text('${l10n.t('coach_notes')}: ${session.coachNote}', maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  void _openSessionSheet(BuildContext context, TrainingSession session) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(session.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('${session.club} • ${_formatDateTime(session.dateTime)}'),
              const SizedBox(height: 12),
              Text('${l10n.t('training_focus')}: ${session.focus}'),
              const SizedBox(height: 8),
              Text('${l10n.t('coach_notes')}: ${session.coachNote}'),
              const SizedBox(height: 8),
              Text('${l10n.t('session_intensity')}: ${session.intensity}'),
            ],
          ),
        ),
      ),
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.match, required this.snapshot});

  final Match match;
  final LiveTickerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(-0.05)
          ..rotateY(0.05),
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(colors: [Color(0xFF5D5FEF), Color(0xFF2CD9FF)]),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf'),
              fit: BoxFit.cover,
              opacity: 0.3,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('match_day_live'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(match.league),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HeroTeam(name: match.home.name, score: snapshot.homeScore),
                    Column(
                      children: [
                        Chip(
                          label: Text('${snapshot.minute}${l10n.t('minute_suffix')}'),
                          backgroundColor: Colors.black54,
                          labelStyle: const TextStyle(color: Colors.white),
                        ),
                        Text(match.status, style: const TextStyle(color: Colors.redAccent)),
                      ],
                    ),
                    _HeroTeam(name: match.away.name, score: snapshot.awayScore),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveTickerStrip extends StatelessWidget {
  const _LiveTickerStrip({required this.match, required this.snapshot});

  final Match match;
  final LiveTickerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${l10n.t('live_now')} • ${match.league}', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Text('${match.home.name} ${snapshot.homeScore} - ${snapshot.awayScore} ${match.away.name}'),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: snapshot.events.isEmpty
                ? Center(child: Text(l10n.t('no_events')))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: snapshot.events.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final event = snapshot.events[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(0.08),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(event.type.icon, size: 18, color: event.type.color(Theme.of(context).colorScheme)),
                            const SizedBox(width: 8),
                            Text('${event.minute}${l10n.t('minute_suffix')}'),
                            const SizedBox(width: 8),
                            Text(event.description),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TacticalInsightsDeck extends StatelessWidget {
  const _TacticalInsightsDeck({
    required this.l10n,
    required this.insights,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onInsightTap,
  });

  final AppLocalizations l10n;
  final List<TacticalInsight> insights;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<TacticalInsight> onInsightTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('tactical_trends'), style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  Text(l10n.t('tactical_feed'), style: textTheme.bodySmall),
                ],
              ),
            ),
            Chip(
              label: Text(l10n.t('insight_auto')),
              backgroundColor: Colors.white.withOpacity(0.1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: controller,
            onPageChanged: onPageChanged,
            itemCount: insights.length,
            itemBuilder: (context, index) {
              final insight = insights[index];
              return Padding(
                padding: EdgeInsets.only(right: Directionality.of(context) == TextDirection.ltr ? 16 : 0, left: Directionality.of(context) == TextDirection.rtl ? 16 : 0),
                child: GlassCard(
                  onTap: () => onInsightTap(insight),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(backgroundImage: NetworkImage(insight.badgeUrl)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(insight.teamName, style: textTheme.titleMedium)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: (insight.positive ? Colors.green : Colors.red).withOpacity(0.2),
                            ),
                            child: Text(
                              '${insight.changePercent > 0 ? '+' : ''}${insight.changePercent.toStringAsFixed(1)}%',
                              style: TextStyle(color: insight.positive ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(l10n.t(insight.titleKey), style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(l10n.t(insight.descriptionKey), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  colors: insight.positive
                                      ? [Colors.greenAccent.withOpacity(0.2), Colors.greenAccent]
                                      : [Colors.redAccent.withOpacity(0.2), Colors.redAccent],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(insight.metric, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < insights.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: i == currentIndex ? 36 : 10,
                decoration: BoxDecoration(
                  color: i == currentIndex ? Colors.white : Colors.white24,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({required this.label, required this.home, required this.away});

  final String label;
  final String home;
  final String away;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatValue(label: home, alignment: CrossAxisAlignment.start),
              _StatValue(label: away, alignment: CrossAxisAlignment.end),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({required this.label, required this.alignment});

  final String label;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(height: 4, width: 48, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12))),
      ],
    );
  }
}

class _MomentumSection extends StatelessWidget {
  const _MomentumSection({required this.l10n, required this.reports});

  final AppLocalizations l10n;
  final List<MomentumReport> reports;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('momentum_title'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(l10n.t('momentum_subtitle'), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pushNamed(StandingsScreen.routeName),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 960
                ? 3
                : constraints.maxWidth > 640
                    ? 2
                    : 1;
            final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: reports
                  .map(
                    (report) => SizedBox(
                      width: itemWidth,
                      child: _MomentumCard(report: report, l10n: l10n),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _PowerGridSection extends StatelessWidget {
  const _PowerGridSection({
    required this.l10n,
    required this.entries,
    required this.onCardTap,
  });

  final AppLocalizations l10n;
  final List<PowerRanking> entries;
  final void Function(PowerRanking ranking) onCardTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('power_grid'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(l10n.t('power_grid_subtitle'), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(StandingsScreen.routeName),
              child: Text(l10n.t('view_details')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return SizedBox(
                width: 260,
                child: PowerRankingCard(
                  ranking: entry,
                  onTap: () => onCardTap(entry),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemCount: entries.length,
          ),
        ),
      ],
    );
  }
}

class _MomentumCard extends StatelessWidget {
  const _MomentumCard({required this.report, required this.l10n});

  final MomentumReport report;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final positive = report.positive;
    final indicatorColor = positive ? Theme.of(context).colorScheme.tertiary : Theme.of(context).colorScheme.error;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(report.badgeUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(report.teamName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(report.form, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Chip(
                backgroundColor: indicatorColor.withOpacity(0.2),
                label: Text(
                  '${report.trendPercent > 0 ? '+' : ''}${report.trendPercent.toStringAsFixed(1)}%',
                  style: TextStyle(color: indicatorColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.t(report.titleKey), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(l10n.t(report.subtitleKey)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(positive ? Icons.trending_up : Icons.trending_down, color: indicatorColor),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.t(report.focusKey), style: Theme.of(context).textTheme.bodySmall)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: [indicatorColor.withOpacity(0.2), indicatorColor],
              ),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (report.trendPercent.abs().clamp(0, 20) / 20).toDouble(),
              child: const SizedBox(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.t(report.metricLabelKey).toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
              Text(report.metricValue, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFeatures: [const FontFeature.tabularFigures()])),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeasonJourneySection extends StatelessWidget {
  const _SeasonJourneySection({
    required this.l10n,
    required this.stories,
    required this.onStoryTap,
  });

  final AppLocalizations l10n;
  final List<SeasonStory> stories;
  final ValueChanged<SeasonStory> onStoryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('season_journey'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(l10n.t('season_journey_subtitle'), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            TextButton(
              onPressed: () => onStoryTap(stories.first),
              child: Text(l10n.t('season_journey_view_full')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final story = stories[index];
              return SizedBox(
                width: 280,
                child: _SeasonJourneyCard(
                  story: story,
                  l10n: l10n,
                  onTap: () => onStoryTap(story),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemCount: stories.length,
          ),
        ),
      ],
    );
  }
}

class _SeasonJourneyCard extends StatelessWidget {
  const _SeasonJourneyCard({required this.story, required this.l10n, required this.onTap});

  final SeasonStory story;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = (story.progress * 100).round();
    final theme = Theme.of(context);
    final milestones = story.milestones.take(2).toList();
    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.network(story.heroImage, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t(story.titleKey), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(l10n.t(story.subtitleKey), style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                Text('${l10n.t('season_journey_progress')} · $progress%'),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: story.progress.clamp(0, 1)),
                const SizedBox(height: 12),
                Text(l10n.t('journey_focus_label').toUpperCase(), style: theme.textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(l10n.t(story.focusKey)),
                const SizedBox(height: 12),
                ...milestones.map(
                  (moment) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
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
                              Text(l10n.t(moment.descriptionKey), style: theme.textTheme.bodySmall),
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

class _SeasonHonorsSection extends StatelessWidget {
  const _SeasonHonorsSection({required this.l10n, required this.awards, required this.onAwardTap});

  final AppLocalizations l10n;
  final List<SeasonAward> awards;
  final ValueChanged<SeasonAward> onAwardTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('season_awards'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.t('season_awards_subtitle'), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.emoji_events, color: Theme.of(context).colorScheme.primary),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: awards
                .map(
                  (award) => Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: _SeasonHonorCard(
                      award: award,
                      l10n: l10n,
                      onTap: () => onAwardTap(award),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _SeasonHonorCard extends StatelessWidget {
  const _SeasonHonorCard({required this.award, required this.l10n, required this.onTap});

  final SeasonAward award;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 260,
        child: GlassCard(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [award.accentColor, award.accentColor.withOpacity(0.3)]),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(award.imageUrl, fit: BoxFit.cover, color: Colors.black26, colorBlendMode: BlendMode.darken),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        award.winnerName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.t(award.titleKey), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(l10n.t(award.descriptionKey), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: award.accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('${l10n.t(award.highlightLabelKey)} ${award.highlightValue}'),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l10n.t(award.metricLabelKey), style: Theme.of(context).textTheme.bodySmall),
                    Text(award.metricValue, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StandingsPreview extends StatelessWidget {
  const _StandingsPreview({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final rows = standings.take(4).toList();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StandingsScreen()),
                ),
                child: Text(AppLocalizations.of(context).t('view_details')),
              ),
            ],
          ),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(width: 24, child: Text('${row.position}')),
                  Expanded(child: Text(row.teamName)),
                  Text('${row.points}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightCarousel extends StatelessWidget {
  const _SpotlightCarousel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: players.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final Player player = players[index];
              return SizedBox(
                width: 170,
                child: GlassCard(
                  onTap: () => Navigator.of(context).pushNamed(PlayerDetailsScreen.routeName, arguments: player),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),
                      CircleAvatar(radius: 36, backgroundImage: NetworkImage(player.photoUrl)),
                      const SizedBox(height: 12),
                      Text(player.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(player.club, style: Theme.of(context).textTheme.bodySmall),
                      const Spacer(),
                      Text('${player.goals} ${AppLocalizations.of(context).t('goals')}'),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeroTeam extends StatelessWidget {
  const _HeroTeam({required this.name, required this.score});

  final String name;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(backgroundImage: NetworkImage('https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a')),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('$score', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontFamily: 'RobotoMono')),
      ],
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.name, required this.logo, required this.score});

  final String name;
  final String logo;
  final String score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(backgroundImage: NetworkImage(logo)),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(score, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 20)),
      ],
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  const _QuickAccessButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
            gradient: const LinearGradient(colors: [Color(0x332CD9FF), Color(0x335D5FEF)]),
          ),
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 8),
              Text(label.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
