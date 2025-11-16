import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/standing.dart';
import '../clubs/club_details_screen.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> with SingleTickerProviderStateMixin {
  late TabController _controller;
  bool _compact = false;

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
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.t('standings_snapshot'))),
                  Text(l10n.t('standings_compact')),
                  Switch(
                    value: _compact,
                    onChanged: (value) => setState(() => _compact = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _controller,
                children: [
                  for (final league in leagues)
                    _StandingsBoard(
                      key: ValueKey('${league.id}-$_compact'),
                      leagueName: league.name,
                      compact: _compact,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StandingsBoard extends StatefulWidget {
  const _StandingsBoard({required this.leagueName, required this.compact, super.key});

  final String leagueName;
  final bool compact;

  @override
  State<_StandingsBoard> createState() => _StandingsBoardState();
}

class _StandingsBoardState extends State<_StandingsBoard> {
  late List<Standing> _rows;

  @override
  void initState() {
    super.initState();
    _rows = fetchStandingsByLeague(widget.leagueName);
  }

  @override
  void didUpdateWidget(covariant _StandingsBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.leagueName != widget.leagueName) {
      _rows = fetchStandingsByLeague(widget.leagueName);
    }
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _rows.shuffle());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final podium = _rows.take(3).toList();
    final rest = _rows.skip(3).toList();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _PodiumRow(rows: podium),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _HeaderCell(label: '#', flex: 1),
                _HeaderCell(label: l10n.t('clubs'), flex: 4),
                _HeaderCell(label: l10n.t('points'), flex: 2),
                _HeaderCell(label: 'GD', flex: 2),
                _HeaderCell(label: l10n.t('standings_form'), flex: 3),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final row in rest)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _StandingTile(row: row, compact: widget.compact),
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.t('standings_refresh')),
          ),
        ],
      ),
    );
  }
}

class _PodiumRow extends StatelessWidget {
  const _PodiumRow({required this.rows});
  final List<Standing> rows;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final row in rows)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('P${row.position}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(row.teamName, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${row.points} pts'),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StandingTile extends StatelessWidget {
  const _StandingTile({required this.row, required this.compact});

  final Standing row;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final highlight = row.position <= 4;
    return GlassCard(
      onTap: () {
        final club = teams.firstWhere((team) => row.teamName.contains(team.name), orElse: () => teams.first);
        Navigator.of(context).pushNamed(ClubDetailsScreen.routeName, arguments: club);
      },
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 10 : 16),
      child: Row(
        children: [
          Text('${row.position}', style: TextStyle(color: highlight ? Colors.amber : Colors.white)),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.teamName, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (!compact)
                  Text('P ${row.played} • ${l10n.t('wins')} ${row.wins} • ${l10n.t('losses')} ${row.losses}',
                      style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text('${row.points}', textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('${row.goalDifference}', textAlign: TextAlign.center)),
          Expanded(
            flex: 3,
            child: Text(row.form, textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'RobotoMono')),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.label, required this.flex});
  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white54)),
    );
  }
}
