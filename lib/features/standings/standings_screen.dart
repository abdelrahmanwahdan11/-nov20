import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../clubs/club_details_screen.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: leagues.length, vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.t('standings')),
          bottom: TabBar(
            controller: _controller,
            isScrollable: true,
            tabs: [for (final league in leagues) Tab(text: league.name)],
          ),
        ),
        body: TabBarView(
          controller: _controller,
          children: [
            for (final league in leagues)
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: standings.length,
                itemBuilder: (context, index) {
                  final row = standings[index];
                  return GlassCard(
                    onTap: () {
                      final club = teams.firstWhere((team) => team.name == row.teamName, orElse: () => teams.first);
                      Navigator.of(context).pushNamed(ClubDetailsScreen.routeName, arguments: club);
                    },
                    child: ListTile(
                      leading: Text('${row.position}'),
                      title: Text(row.teamName),
                      subtitle: Text('P ${row.played} • W ${row.wins} • D ${row.draws} • L ${row.losses}'),
                      trailing: Text('${row.points}'),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
