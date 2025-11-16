import 'package:flutter/material.dart';

import '../../core/controllers/app_state.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/overlay_card.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/team.dart';
import '../clubs/club_details_screen.dart';

class ClubsCatalogScreen extends StatefulWidget {
  const ClubsCatalogScreen({super.key});

  @override
  State<ClubsCatalogScreen> createState() => _ClubsCatalogScreenState();
}

class _ClubsCatalogScreenState extends State<ClubsCatalogScreen> {
  String _league = 'All';
  String _country = 'All';
  String _sort = 'points';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leaguesSet = ['All', ...{for (final team in teams) team.league}];
    final countriesSet = ['All', ...{for (final team in teams) team.country}];
    final filtered = teams.where((team) {
      final leagueMatch = _league == 'All' || team.league == _league;
      final countryMatch = _country == 'All' || team.country == _country;
      return leagueMatch && countryMatch;
    }).toList()
      ..sort((a, b) => _sort == 'points' ? b.points.compareTo(a.points) : a.name.compareTo(b.name));
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            const SizedBox(height: 16),
            _FilterRow(
              title: 'League',
              values: leaguesSet,
              selected: _league,
              onChanged: (value) => setState(() => _league = value),
            ),
            _FilterRow(
              title: 'Country',
              values: countriesSet,
              selected: _country,
              onChanged: (value) => setState(() => _country = value),
            ),
            DropdownButton<String>(
              value: _sort,
              items: const [
                DropdownMenuItem(value: 'points', child: Text('Points')),
                DropdownMenuItem(value: 'alphabet', child: Text('A-Z')),
              ],
              onChanged: (value) => setState(() => _sort = value ?? 'points'),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 4 / 5,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final club = filtered[index];
                  return Hero(
                    tag: club.id,
                    child: GlassCard(
                      onTap: () => Navigator.of(context).pushNamed(ClubDetailsScreen.routeName, arguments: club),
                      child: Column(
                        children: [
                          CircleAvatar(radius: 32, backgroundImage: NetworkImage(club.logoUrl)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(club.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: Icon(
                                  AppState.favorites.teams.contains(club.id)
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),
                                onPressed: () => AppState.favorites.toggleTeam(club.id),
                              )
                            ],
                          ),
                          Text(club.league),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: () => showGlassOverlayCard(
                              context: context,
                              front: GlassCard(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(club.name, style: Theme.of(context).textTheme.titleMedium),
                                    Text('Points: ${club.points}'),
                                  ],
                                ),
                              ),
                              back: GlassCard(
                                child: Text('Country: ${club.country}\nLeague: ${club.league}'),
                              ),
                            ),
                            child: Text(l10n.t('overview')),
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

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.title, required this.values, required this.selected, required this.onChanged});

  final String title;
  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = values[index];
          return ChoiceChip(
            label: Text(value),
            selected: value == selected,
            onSelected: (_) => onChanged(value),
          );
        },
      ),
    );
  }
}
