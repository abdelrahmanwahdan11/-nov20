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
  String _league = 'all';
  String _country = 'all';
  String _sort = 'points';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leaguesSet = ['all', ...{for (final team in teams) team.league}];
    final countriesSet = ['all', ...{for (final team in teams) team.country}];
    final filtered = teams.where((team) {
      final leagueMatch = _league == 'all' || team.league == _league;
      final countryMatch = _country == 'all' || team.country == _country;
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
              title: l10n.t('filter_league'),
              values: leaguesSet,
              selected: _league,
              labelBuilder: (value) => value == 'all' ? l10n.t('filter_all') : value,
              onChanged: (value) => setState(() => _league = value),
            ),
            _FilterRow(
              title: l10n.t('filter_country'),
              values: countriesSet,
              selected: _country,
              labelBuilder: (value) => value == 'all' ? l10n.t('filter_all') : value,
              onChanged: (value) => setState(() => _country = value),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Text('${l10n.t('sort_by')}: ', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _sort,
                    items: [
                      DropdownMenuItem(value: 'points', child: Text(l10n.t('sort_points'))),
                      DropdownMenuItem(value: 'alphabet', child: Text(l10n.t('sort_alphabet'))),
                    ],
                    onChanged: (value) => setState(() => _sort = value ?? 'points'),
                  ),
                ],
              ),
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
  const _FilterRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.labelBuilder,
  });

  final String title;
  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;
  final String Function(String value) labelBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(title.toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final value = values[index];
              return ChoiceChip(
                label: Text(labelBuilder(value)),
                selected: value == selected,
                onSelected: (_) => onChanged(value),
              );
            },
          ),
        ),
      ],
    );
  }
}
