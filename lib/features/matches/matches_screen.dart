import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/overlay_card.dart';
import '../../core/widgets/skeletons.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/match.dart';
import '../matches/match_details_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final _list = <Match>[];
  int _page = 0;
  bool _isLoading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  final _scrollController = ScrollController();
  String _selectedLeague = 'all';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    _list
      ..clear()
      ..addAll(fetchMatches(page: _page));
    setState(() => _isLoading = false);
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(milliseconds: 600));
    final next = fetchMatches(page: ++_page);
    if (next.isEmpty) {
      _hasMore = false;
    } else {
      _list.addAll(next);
    }
    setState(() => _loadingMore = false);
  }

  void _onScroll() {
    if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _refresh() async {
    _page = 0;
    _hasMore = true;
    await _loadInitial();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leagueFilters = ['all', ...{for (final match in matches) match.league}];
    return AnimatedBuilder(
      animation: AppState.theme,
      builder: (context, _) {
        final compact = AppState.theme.compactMode;
        final statusFilters = ['all', 'LIVE', 'UPCOMING', 'FT'];
        final filteredByLeague = _selectedLeague == 'all'
            ? _list
            : _list.where((element) => element.league == _selectedLeague).toList();
        final filtered = filteredByLeague.where(_matchMatchesStatus).toList();
        return GradientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final name = leagueFilters[index];
                      final selected = name == _selectedLeague;
                      return ChoiceChip(
                        label: Text(name == 'all' ? l10n.t('filter_all') : name),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedLeague = name),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount: leagueFilters.length,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Text(l10n.t('filter_status').toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _openCalendar(context),
                        icon: const Icon(Icons.calendar_month),
                        label: Text(l10n.t('match_calendar')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final name = statusFilters[index];
                      final selected = name == _statusFilter;
                      return ChoiceChip(
                        label: Text(_statusLabel(name, l10n)),
                        selected: selected,
                        onSelected: (_) => setState(() => _statusFilter = name),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount: statusFilters.length,
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: _isLoading
                        ? ListView.builder(
                            itemCount: 5,
                            padding: const EdgeInsets.all(24),
                            itemBuilder: (_, __) => const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: SkeletonBox(height: 120, width: double.infinity),
                            ),
                          )
                        : filtered.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(48),
                                children: [
                                  Center(child: Text(l10n.t('matches_empty_filter'))),
                                ],
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(24),
                                itemCount: filtered.length + (_loadingMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= filtered.length) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16),
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }
                                  final match = filtered[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: _MatchTile(
                                      match: match,
                                      compact: compact,
                                      statusLabel: _statusLabel(match.status, l10n),
                                      isFavorite: AppState.favorites.matches.contains(match.id),
                                      onFavorite: () => setState(() => AppState.favorites.toggleMatch(match.id)),
                                      onInfo: () => showGlassOverlayCard(
                                        context: context,
                                        front: GlassCard(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('${match.home.name} vs ${match.away.name}', style: Theme.of(context).textTheme.titleMedium),
                                              Text(match.league),
                                            ],
                                          ),
                                        ),
                                        back: GlassCard(
                                          child: Text('Venue: ${match.venue}\nStatus: ${_statusLabel(match.status, l10n)}'),
                                        ),
                                      ),
                                      onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
                                    ),
                                  );
                                },
                              ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _matchMatchesStatus(Match match) {
    switch (_statusFilter) {
      case 'LIVE':
        return match.status == 'LIVE';
      case 'FT':
        return match.status == 'FT';
      case 'UPCOMING':
        return match.dateTime.isAfter(DateTime.now()) && match.status != 'FT';
      default:
        return true;
    }
  }

  String _statusLabel(String value, AppLocalizations l10n) {
    switch (value) {
      case 'LIVE':
        return l10n.t('live');
      case 'FT':
        return l10n.t('finished');
      case 'UPCOMING':
        return l10n.t('upcoming');
      default:
        return l10n.t('filter_all');
    }
  }

  void _openCalendar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);
    final grouped = <DateTime, List<Match>>{};
    for (final match in matches) {
      final day = DateTime(match.dateTime.year, match.dateTime.month, match.dateTime.day);
      grouped.putIfAbsent(day, () => []).add(match);
    }
    final entries = grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.t('match_calendar'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l10n.t('match_calendar_hint'), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                SizedBox(
                  height: 320,
                  child: ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final label = materialLocalizations.formatMediumDate(entry.key);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            ...entry.value.map(
                              (match) {
                                final time = TimeOfDay.fromDateTime(match.dateTime).format(context);
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  title: Text('${match.home.name} vs ${match.away.name}'),
                                  subtitle: Text('${match.league} · $time'),
                                  trailing: Chip(label: Text(_statusLabel(match.status, l10n))),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match);
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.match,
    required this.compact,
    required this.statusLabel,
    required this.isFavorite,
    required this.onFavorite,
    required this.onInfo,
    required this.onTap,
  });

  final Match match;
  final bool compact;
  final String statusLabel;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onInfo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = TimeOfDay.fromDateTime(match.dateTime).format(context);
    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(match.league.toUpperCase(), style: theme.textTheme.labelMedium)),
              IconButton(
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                onPressed: onFavorite,
              ),
              IconButton(
                icon: const Icon(IconlyLight.info_circle),
                onPressed: onInfo,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TeamBlock(name: match.home.name, score: match.homeScore.toString(), compact: compact),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(colors: [
                        match.status == 'LIVE' ? Colors.redAccent : Colors.green,
                        match.status == 'LIVE' ? Colors.redAccent.withOpacity(0.7) : Colors.greenAccent,
                      ]),
                    ),
                    child: Text(statusLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 6),
                  Text(time, style: theme.textTheme.bodySmall),
                ],
              ),
              _TeamBlock(name: match.away.name, score: match.awayScore.toString(), compact: compact),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.place, size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text(match.venue, style: theme.textTheme.bodySmall)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({required this.name, required this.score, required this.compact});

  final String name;
  final String score;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(
          score,
          style: TextStyle(
            fontFamily: 'RobotoMono',
            fontSize: compact ? 18 : 22,
          ),
        ),
      ],
    );
  }
}
