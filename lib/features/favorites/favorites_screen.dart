import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/models/team.dart';
import '../clubs/club_details_screen.dart';
import '../matches/match_details_screen.dart';
import '../players/player_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    AppState.favorites.addListener(_onUpdate);
  }

  @override
  void dispose() {
    AppState.favorites.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fav = AppState.favorites;
    final matchTiles = fav.matches
        .map((id) => matches.firstWhere((m) => m.id == id, orElse: () => matches.first))
        .map((match) => _FavoriteTile(
              title: '${match.home.name} vs ${match.away.name}',
              subtitle: '${match.league} • ${match.status} • ${match.dateTime.hour.toString().padLeft(2, '0')}:${match.dateTime.minute.toString().padLeft(2, '0')}',
              leading: CircleAvatar(backgroundImage: NetworkImage(match.home.logoUrl)),
              onOpen: () => _openMatch(context, match),
              onRemove: () => AppState.favorites.toggleMatch(match.id),
            ))
        .toList();
    final clubTiles = fav.teams
        .map((id) => teams.firstWhere((team) => team.id == id, orElse: () => teams.first))
        .map((club) => _FavoriteTile(
              title: club.name,
              subtitle: '${club.league} • ${club.country}',
              leading: CircleAvatar(backgroundImage: NetworkImage(club.logoUrl)),
              onOpen: () => _openClub(context, club),
              onRemove: () => AppState.favorites.toggleTeam(club.id),
            ))
        .toList();
    final playerTiles = fav.players
        .map((id) => players.firstWhere((player) => player.id == id, orElse: () => players.first))
        .map((player) => _FavoriteTile(
              title: player.name,
              subtitle: '${player.club} • ${player.position}',
              leading: CircleAvatar(backgroundImage: NetworkImage(player.photoUrl)),
              onOpen: () => _openPlayer(context, player),
              onRemove: () => AppState.favorites.togglePlayer(player.id),
            ))
        .toList();
    final isEmpty = matchTiles.isEmpty && clubTiles.isEmpty && playerTiles.isEmpty;
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: isEmpty
              ? Center(child: Text(l10n.t('favorites_empty')))
              : ListView(
                  key: const ValueKey('favoritesList'),
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(l10n.t('favorites_hint'), style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    _FavoriteSection(title: l10n.t('favorites_matches'), count: matchTiles.length, children: matchTiles),
                    const SizedBox(height: 12),
                    _FavoriteSection(title: l10n.t('favorites_clubs'), count: clubTiles.length, children: clubTiles),
                    const SizedBox(height: 12),
                    _FavoriteSection(title: l10n.t('favorites_players'), count: playerTiles.length, children: playerTiles),
                  ],
                ),
        ),
      ),
    );
  }

  void _openMatch(BuildContext context, Match match) {
    final navigator = Navigator.of(context);
    navigator.pushNamed(MatchDetailsScreen.routeName, arguments: match);
  }

  void _openClub(BuildContext context, Team club) {
    final navigator = Navigator.of(context);
    navigator.pushNamed(ClubDetailsScreen.routeName, arguments: club);
  }

  void _openPlayer(BuildContext context, Player player) {
    final navigator = Navigator.of(context);
    navigator.pushNamed(PlayerDetailsScreen.routeName, arguments: player);
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.onOpen,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final Widget leading;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: ListTile(
        onTap: onOpen,
        leading: leading,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.favorite),
          onPressed: onRemove,
        ),
      ),
    );
  }
}

class _FavoriteSection extends StatelessWidget {
  const _FavoriteSection({required this.title, required this.count, required this.children});

  final String title;
  final int count;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          title: Text('$title ($count)'),
          childrenPadding: const EdgeInsets.only(bottom: 16),
          children: children.isEmpty
              ? [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(l10n.t('search_empty')),
                  ),
                ]
              : children,
        ),
      ),
    );
  }
}
