import 'dart:math';

import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../matches/match_details_screen.dart';
import '../news/news_screen.dart';
import '../search/global_search_delegate.dart';
import '../standings/standings_screen.dart';

class HomeExploreScreen extends StatefulWidget {
  const HomeExploreScreen({super.key});

  @override
  State<HomeExploreScreen> createState() => _HomeExploreScreenState();
}

class _HomeExploreScreenState extends State<HomeExploreScreen> {
  final _scoreStream = Stream<int>.periodic(const Duration(seconds: 2), (count) => Random().nextInt(5));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.t('home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => showSearch(context: context, delegate: GlobalSearchDelegate(l10n: l10n)),
            ),
          ],
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _HeroCard(stream: _scoreStream),
                const SizedBox(height: 24),
                Text(l10n.t('today_matches'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 6,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      return SizedBox(
                        width: 260,
                        child: GlassCard(
                          onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(match.league.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _TeamColumn(name: match.home.name, logo: match.home.logoUrl, score: match.homeScore.toString()),
                                  Column(
                                    children: [
                                      Text(match.status, style: const TextStyle(color: Colors.redAccent)),
                                      Text('${match.dateTime.hour}:${match.dateTime.minute.toString().padLeft(2, '0')}'),
                                    ],
                                  ),
                                  _TeamColumn(name: match.away.name, logo: match.away.logoUrl, score: match.awayScore.toString()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.t('quick_access'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _QuickAccessButton(
                      label: l10n.t('matches'),
                      icon: IconlyLight.calendar,
                      onTap: () => AppRouter.navController?.value = 1,
                    ),
                    _QuickAccessButton(
                      label: l10n.t('standings'),
                      icon: IconlyLight.graph,
                      onTap: () => Navigator.of(context).pushNamed(StandingsScreen.routeName),
                    ),
                    _QuickAccessButton(
                      label: l10n.t('news'),
                      icon: IconlyLight.paper,
                      onTap: () => Navigator.of(context).pushNamed(NewsScreen.routeName),
                    ),
                    _QuickAccessButton(
                      label: l10n.t('clubs'),
                      icon: IconlyLight.discovery,
                      onTap: () => AppRouter.navController?.value = 2,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.85),
                    itemCount: news.length,
                    itemBuilder: (context, index) {
                      final article = news[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.network(article.imageUrl, width: double.infinity, fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(article.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(article.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 120),
              ],
            ),
            Positioned(
              right: 24,
              bottom: 24,
              child: FloatingActionButton(
                heroTag: 'ai_info',
                backgroundColor: Theme.of(context).colorScheme.secondary,
                onPressed: () => showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.t('ai_insights'), style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ),
                child: const Icon(IconlyBold.info_square),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stream});

  final Stream<int> stream;

  @override
  Widget build(BuildContext context) {
    final match = matches.first;
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(MatchDetailsScreen.routeName, arguments: match),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(-0.05)
          ..rotateY(0.05),
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(colors: [Color(0xFF5D5FEF), Color(0xFF2CD9FF)]),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf'),
              fit: BoxFit.cover,
              opacity: 0.3,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 24,
                left: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Match Day Live', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(match.league),
                  ],
                ),
              ),
              Center(
                child: StreamBuilder<int>(
                  stream: stream,
                  builder: (context, snapshot) {
                    final score = snapshot.data ?? match.homeScore;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _HeroTeam(name: match.home.name, score: score),
                        Column(
                          children: [
                            const Icon(Icons.flash_on, color: Colors.redAccent),
                            Text(match.status, style: const TextStyle(color: Colors.redAccent)),
                          ],
                        ),
                        _HeroTeam(name: match.away.name, score: match.awayScore),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroTeam extends StatelessWidget {
  const _HeroTeam({required this.name, required this.score});

  final String name;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(backgroundImage: NetworkImage('https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a')),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('$score', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontFamily: 'RobotoMono')),
      ],
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.name, required this.logo, required this.score});

  final String name;
  final String logo;
  final String score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(backgroundImage: NetworkImage(logo)),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(score, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 20)),
      ],
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  const _QuickAccessButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
            gradient: const LinearGradient(colors: [Color(0x332CD9FF), Color(0x335D5FEF)]),
          ),
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 8),
              Text(label.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
