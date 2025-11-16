import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';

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
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: fav.matches.isEmpty && fav.players.isEmpty && fav.teams.isEmpty
            ? Center(child: Text(l10n.t('favorites_empty')))
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text('Matches', style: Theme.of(context).textTheme.titleLarge),
                  ...fav.matches.map((id) {
                    final match = matches.firstWhere((m) => m.id == id, orElse: () => matches.first);
                    return GlassCard(
                      child: ListTile(
                        title: Text('${match.home.name} vs ${match.away.name}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite),
                          onPressed: () => AppState.favorites.toggleMatch(match.id),
                        ),
                      ),
                    );
                  }),
                  Text('Clubs', style: Theme.of(context).textTheme.titleLarge),
                  ...fav.teams.map((id) {
                    final club = teams.firstWhere((team) => team.id == id, orElse: () => teams.first);
                    return GlassCard(
                      child: ListTile(
                        title: Text(club.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite),
                          onPressed: () => AppState.favorites.toggleTeam(club.id),
                        ),
                      ),
                    );
                  }),
                  Text('Players', style: Theme.of(context).textTheme.titleLarge),
                  ...fav.players.map((id) {
                    final player = players.firstWhere((player) => player.id == id, orElse: () => players.first);
                    return GlassCard(
                      child: ListTile(
                        title: Text(player.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite),
                          onPressed: () => AppState.favorites.togglePlayer(player.id),
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
