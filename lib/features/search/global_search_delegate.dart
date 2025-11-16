import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/match.dart';
import '../../data/models/news_article.dart';
import '../../data/models/player.dart';
import '../../data/models/team.dart';
import '../clubs/club_details_screen.dart';
import '../matches/match_details_screen.dart';
import '../news/news_detail_screen.dart';
import '../players/player_details_screen.dart';

class GlobalSearchDelegate extends SearchDelegate<void> {
  GlobalSearchDelegate({required this.l10n});

  final AppLocalizations l10n;
  final List<String> _scopes = const ['all', 'matches', 'clubs', 'players', 'news'];
  String _scope = 'all';

  @override
  String get searchFieldLabel => l10n.t('search_hint');

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      final trending = _trendingTerms();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScopeSelector(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(l10n.t('search_trending'), style: Theme.of(context).textTheme.titleSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final term in trending)
                  ActionChip(
                    label: Text(term),
                    onPressed: () {
                      query = term;
                      showResults(context);
                    },
                  ),
              ],
            ),
          ),
        ],
      );
    }
    return buildResults(context);
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = _filteredResults();
    return Column(
      children: [
        _buildScopeSelector(context),
        Expanded(
          child: results.isEmpty
              ? Center(child: Text(l10n.t('search_empty')))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final entry in results.entries)
                      ..._buildSection(context, entry.key, entry.value),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildScopeSelector(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _scopes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = _scopes[index];
          final label = value == 'all'
              ? l10n.t('filter_all')
              : l10n.t(value == 'matches'
                  ? 'matches'
                  : value == 'clubs'
                      ? 'clubs'
                      : value == 'players'
                          ? 'players'
                          : 'news');
          return ChoiceChip(
            label: Text(label),
            selected: _scope == value,
            onSelected: (_) {
              _scope = value;
              if (query.isEmpty) {
                showSuggestions(context);
              } else {
                showResults(context);
              }
            },
          );
        },
      ),
    );
  }

  Map<String, List<dynamic>> _filteredResults() {
    final Map<String, List<dynamic>> results = {};
    final search = query.toLowerCase();
    if (search.isEmpty) return results;

    void add(String key, List<dynamic> items) {
      if (items.isNotEmpty) {
        results[key] = items;
      }
    }

    if (_scope == 'all' || _scope == 'matches') {
      add(
        'matches',
        matches
            .where((match) =>
                match.home.name.toLowerCase().contains(search) ||
                match.away.name.toLowerCase().contains(search) ||
                match.league.toLowerCase().contains(search))
            .toList(),
      );
    }

    if (_scope == 'all' || _scope == 'clubs') {
      add(
        'clubs',
        teams
            .where((team) =>
                team.name.toLowerCase().contains(search) ||
                team.country.toLowerCase().contains(search))
            .toList(),
      );
    }

    if (_scope == 'all' || _scope == 'players') {
      add(
        'players',
        players
            .where((player) =>
                player.name.toLowerCase().contains(search) ||
                player.club.toLowerCase().contains(search))
            .toList(),
      );
    }

    if (_scope == 'all' || _scope == 'news') {
      add(
        'news',
        news.where((article) => article.title.toLowerCase().contains(search)).toList(),
      );
    }

    return results;
  }

  List<Widget> _buildSection(BuildContext context, String key, List<dynamic> items) {
    final sectionLabel = key == 'matches'
        ? l10n.t('matches')
        : key == 'clubs'
            ? l10n.t('clubs')
            : key == 'players'
                ? l10n.t('players')
                : l10n.t('news');
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Text('${l10n.t('search_results')} · $sectionLabel', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
      ...items.map((item) => _buildResultTile(context, key, item)).toList(),
      const SizedBox(height: 12),
    ];
  }

  Widget _buildResultTile(BuildContext context, String key, dynamic item) {
    if (item is Match) {
      return Card(
        color: Colors.white12,
        child: ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(item.home.logoUrl)),
          title: Text('${item.home.name} vs ${item.away.name}'),
          subtitle: Text('${item.league} • ${item.status}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openMatch(context, item),
        ),
      );
    }
    if (item is Team) {
      return Card(
        color: Colors.white12,
        child: ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(item.logoUrl)),
          title: Text(item.name),
          subtitle: Text('${item.league} • ${item.country}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openClub(context, item),
        ),
      );
    }
    if (item is Player) {
      return Card(
        color: Colors.white12,
        child: ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(item.photoUrl)),
          title: Text(item.name),
          subtitle: Text('${item.club} • ${item.position}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openPlayer(context, item),
        ),
      );
    }
    final article = item as NewsArticle;
    return Card(
      color: Colors.white12,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(article.imageUrl, width: 48, height: 48, fit: BoxFit.cover),
        ),
        title: Text(article.title),
        subtitle: Text('${article.source} • ${article.timeAgo}'),
        onTap: () => _showNewsPreview(context, article),
      ),
    );
  }

  List<String> _trendingTerms() {
    final topMatches = matches.take(3).map((m) => '${m.home.name} vs ${m.away.name}');
    final topClubs = teams.take(2).map((club) => club.name);
    return [...topMatches, ...topClubs];
  }

  void _openMatch(BuildContext context, Match match) {
    final navigator = Navigator.of(context);
    close(context, null);
    navigator.pushNamed(MatchDetailsScreen.routeName, arguments: match);
  }

  void _openClub(BuildContext context, Team club) {
    final navigator = Navigator.of(context);
    close(context, null);
    navigator.pushNamed(ClubDetailsScreen.routeName, arguments: club);
  }

  void _openPlayer(BuildContext context, Player player) {
    final navigator = Navigator.of(context);
    close(context, null);
    navigator.pushNamed(PlayerDetailsScreen.routeName, arguments: player);
  }

  void _showNewsPreview(BuildContext context, NewsArticle article) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(article.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(article.summary),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                close(context, null);
                Navigator.of(context).pushNamed(NewsDetailScreen.routeName, arguments: article);
              },
              child: Text(l10n.t('news_read_full')),
            ),
          ],
        ),
      ),
    );
  }
}
