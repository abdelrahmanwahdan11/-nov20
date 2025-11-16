import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/overlay_card.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/injury_report.dart';
import '../../data/models/player.dart';
import 'player_details_screen.dart';

class PlayersCatalogScreen extends StatefulWidget {
  const PlayersCatalogScreen({super.key});

  @override
  State<PlayersCatalogScreen> createState() => _PlayersCatalogScreenState();
}

class _PlayersCatalogScreenState extends State<PlayersCatalogScreen> {
  final _scrollController = ScrollController();
  final List<Player> _players = [];
  int _page = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String _position = 'all';
  String _sort = 'rating';

  @override
  void initState() {
    super.initState();
    _loadPage();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPage() async {
    await Future.delayed(const Duration(milliseconds: 400));
    _players.addAll(fetchPlayers(page: _page));
    setState(() => _loading = false);
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(milliseconds: 400));
    _page++;
    _players.addAll(fetchPlayers(page: _page));
    setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final positions = ['all', 'FWD', 'MID', 'DEF', 'GK'];
    return AnimatedBuilder(
      animation: AppState.theme,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final compact = AppState.theme.compactMode;
        final injuryLookup = {for (final report in injuryReports) report.playerId: report};
        final filtered = _position == 'all'
            ? List<Player>.from(_players)
            : _players.where((p) => p.position == _position).toList();
        filtered.sort((a, b) {
          switch (_sort) {
            case 'goals':
              return b.goals.compareTo(a.goals);
            case 'assists':
              return b.assists.compareTo(a.assists);
            default:
              return b.rating.compareTo(a.rating);
          }
        });
        return GradientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.t('filter_position').toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: positions
                        .map(
                          (pos) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ChoiceChip(
                              label: Text(pos == 'all' ? l10n.t('filter_all') : pos),
                              selected: pos == _position,
                              onSelected: (_) => setState(() => _position = pos),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: [
                      Text(l10n.t('sort_by').toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _sort,
                        items: [
                          DropdownMenuItem(value: 'rating', child: Text(l10n.t('sort_rating'))),
                          DropdownMenuItem(value: 'goals', child: Text(l10n.t('sort_goals'))),
                          DropdownMenuItem(value: 'assists', child: Text(l10n.t('sort_assists'))),
                        ],
                        onChanged: (value) => setState(() => _sort = value!),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                          ? Center(child: Text(l10n.t('players_empty_filter')))
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(24),
                              itemCount: filtered.length + (_loadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= filtered.length) {
                                  return const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                final player = filtered[index];
                                return _PlayerTile(
                                  player: player,
                                  compact: compact,
                                  onTap: () => Navigator.of(context).pushNamed(PlayerDetailsScreen.routeName, arguments: player),
                                  onLongPress: () => showGlassOverlayCard(
                                    context: context,
                                    front: GlassCard(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(player.name, style: Theme.of(context).textTheme.titleMedium),
                                          Text('${player.position} | ${player.club}')
                                        ],
                                      ),
                                    ),
                                    back: GlassCard(
                                      child: Text('Goals: ${player.goals}\nAssists: ${player.assists}'),
                                    ),
                                  ),
                                  isFavorite: AppState.favorites.players.contains(player.id),
                                  onFavorite: () => setState(() => AppState.favorites.togglePlayer(player.id)),
                                  injury: injuryLookup[player.id],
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

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    required this.player,
    required this.compact,
    required this.onTap,
    required this.onLongPress,
    required this.isFavorite,
    required this.onFavorite,
    this.injury,
  });

  final Player player;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final InjuryReport? injury;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statsSummary = '${player.goals} ${l10n.t('goals')} · ${player.assists} ${l10n.t('assists')}';
    final ratingValue = (player.rating / 10).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: GlassCard(
        padding: EdgeInsets.all(compact ? 12 : 20),
        child: Row(
          children: [
            Hero(
              tag: player.id,
              child: CircleAvatar(
                radius: compact ? 30 : 36,
                backgroundImage: NetworkImage(player.photoUrl),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${player.club} • ${player.position}'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: ratingValue,
                            backgroundColor: Colors.white12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(player.rating.toStringAsFixed(1)),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 6),
                    Text(statsSummary, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (injury != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: _badgeColor(injury!).withOpacity(0.2),
                      ),
                      child: Text(
                        '${l10n.t(injury!.statusKey)} • ${injury!.severity}',
                        style: TextStyle(color: _badgeColor(injury!), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ] else if (!compact) ...[
                    const SizedBox(height: 6),
                    Text(l10n.t('injury_free'), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: onFavorite,
            ),
          ],
        ),
      ),
    );
  }

  Color _badgeColor(InjuryReport report) {
    switch (report.statusKey) {
      case 'fitness_out':
        return Colors.redAccent;
      case 'fitness_questionable':
        return Colors.amberAccent;
      default:
        return Colors.greenAccent;
    }
  }
}
