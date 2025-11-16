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
    final filtered = _selectedLeague == 'all'
        ? _list
        : _list.where((element) => element.league == _selectedLeague).toList();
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
                            child: GlassCard(
                              onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(match.league.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            _teamColumn(match.home.name, match.homeScore.toString()),
                                            Column(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: match.status == 'LIVE' ? Colors.redAccent : Colors.green,
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Text(match.status, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                ),
                                                const SizedBox(height: 8),
                                                Text('${match.dateTime.hour}:${match.dateTime.minute.toString().padLeft(2, '0')}'),
                                              ],
                                            ),
                                            _teamColumn(match.away.name, match.awayScore.toString()),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(AppState.favorites.matches.contains(match.id)
                                        ? Icons.favorite
                                        : Icons.favorite_border),
                                    onPressed: () => AppState.favorites.toggleMatch(match.id),
                                  ),
                                  IconButton(
                                    icon: const Icon(IconlyLight.info_circle),
                                    onPressed: () => showGlassOverlayCard(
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
                                        child: Text('Venue: ${match.venue}\nStatus: ${match.status}'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
  }

  Widget _teamColumn(String name, String score) {
    return Column(
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(score, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 20)),
      ],
    );
  }
}
