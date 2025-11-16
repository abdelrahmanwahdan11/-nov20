import 'package:flutter/material.dart';

import '../../data/mock/mock_data.dart';

class GlobalSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Search clubs, players, matches...';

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
  Widget buildResults(BuildContext context) {
    final matchResults = matches.where((m) => m.home.name.toLowerCase().contains(query.toLowerCase())).toList();
    final clubResults = teams.where((team) => team.name.toLowerCase().contains(query.toLowerCase())).toList();
    final playerResults = players.where((player) => player.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Matches'),
        ...matchResults.map((match) => ListTile(title: Text('${match.home.name} vs ${match.away.name}'))),
        const Text('Clubs'),
        ...clubResults.map((club) => ListTile(title: Text(club.name))),
        const Text('Players'),
        ...playerResults.map((player) => ListTile(title: Text(player.name))),
      ],
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}
