import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/team.dart';
import '../comparison/comparison_screen.dart';

class ClubDetailsScreen extends StatelessWidget {
  const ClubDetailsScreen({super.key, required this.club});
  static const routeName = '/club';

  final Team club;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: NestedScrollView(
            headerSliverBuilder: (context, inner) {
              return [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  expandedHeight: 260,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(club.name),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(club.logoUrl, fit: BoxFit.cover),
                        Container(color: Colors.black45),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                ComparisonScreen.routeName,
                                arguments: club,
                              ),
                              child: Text(l10n.t('compare')),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  bottom: TabBar(
                    tabs: [
                      Tab(text: l10n.t('ranking')),
                      Tab(text: l10n.t('schedule')),
                      Tab(text: l10n.t('videos')),
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: [
                _RankingTab(club: club),
                _ScheduleTab(club: club),
                const _VideosTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RankingTab extends StatelessWidget {
  const _RankingTab({required this.club});
  final Team club;

  @override
  Widget build(BuildContext context) {
    final leagueRows = fetchStandingsByLeague(club.league);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: leagueRows.length,
      itemBuilder: (context, index) {
        final row = leagueRows[index];
        final isClub = row.teamName.contains(club.name);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GlassCard(
            child: ListTile(
              title: Text(row.teamName),
              leading: Text('${row.position}'),
              trailing: Text('${row.points} pts'),
              tileColor: isClub ? Colors.white12 : Colors.transparent,
            ),
          ),
        );
      },
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.club});
  final Team club;

  @override
  Widget build(BuildContext context) {
    final upcoming = matches.where((m) => m.home.id == club.id || m.away.id == club.id).take(5).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: upcoming.length,
      itemBuilder: (context, index) {
        final match = upcoming[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GlassCard(
            child: ListTile(
              title: Text('${match.home.name} vs ${match.away.name}'),
              subtitle: Text('${match.dateTime.day}/${match.dateTime.month} · ${match.dateTime.hour}:${match.dateTime.minute.toString().padLeft(2, '0')}'),
            ),
          ),
        );
      },
    );
  }
}

class _VideosTab extends StatelessWidget {
  const _VideosTab();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return GlassCard(
          child: Stack(
            fit: StackFit.expand,
            children: const [
              Image(image: NetworkImage('https://images.unsplash.com/photo-1461896836934-ffe607ba8211'), fit: BoxFit.cover),
              Icon(Icons.play_circle_outline, size: 48),
            ],
          ),
        );
      },
    );
  }
}
