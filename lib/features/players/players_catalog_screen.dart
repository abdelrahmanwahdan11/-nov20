import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/overlay_card.dart';
import '../../data/mock/mock_data.dart';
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
    final l10n = AppLocalizations.of(context);
    final filtered = _position == 'all' ? _players : _players.where((p) => p.position == _position).toList();
    final positions = ['all', 'FWD', 'MID', 'DEF', 'GK'];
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
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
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
                        return GestureDetector(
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
                          child: GlassCard(
                            child: Row(
                              children: [
                                Hero(
                                  tag: player.id,
                                  child: CircleAvatar(radius: 36, backgroundImage: NetworkImage(player.photoUrl)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(player.club),
                                      Text('Rating ${player.rating.toStringAsFixed(1)}'),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    AppState.favorites.players.contains(player.id)
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                  ),
                                  onPressed: () => AppState.favorites.togglePlayer(player.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
