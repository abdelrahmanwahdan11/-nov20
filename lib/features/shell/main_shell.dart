import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

import '../../core/controllers/navigation_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../clubs/clubs_catalog_screen.dart';
import '../comparison/comparison_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_explore_screen.dart';
import '../matches/matches_screen.dart';
import '../news/news_screen.dart';
import '../players/players_catalog_screen.dart';
import '../settings/settings_screen.dart';
import '../standings/standings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationController});
  static const routeName = '/home';
  final NavigationController navigationController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      const HomeExploreScreen(),
      const MatchesScreen(),
      const ClubsCatalogScreen(),
      const PlayersCatalogScreen(),
      const NewsScreen(),
      const StandingsScreen(),
      const FavoritesScreen(),
      const SettingsScreen(),
    ];
    final labels = [
      l10n.t('home'),
      l10n.t('matches'),
      l10n.t('clubs'),
      l10n.t('players'),
      l10n.t('news'),
      l10n.t('standings'),
      l10n.t('favorites'),
      l10n.t('settings'),
    ];
    final icons = const [
      IconlyLight.home,
      IconlyLight.calendar,
      IconlyLight.discovery,
      IconlyLight.profile,
      IconlyLight.paper,
      IconlyLight.graph,
      IconlyLight.heart,
      IconlyLight.setting,
    ];
    return ValueListenableBuilder<int>(
      valueListenable: navigationController,
      builder: (context, index, child) {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(colors: [Color(0x441B1740), Color(0x44050816)]),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: NavigationRail(
                    backgroundColor: Colors.transparent,
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: index,
                    onDestinationSelected: (value) => navigationController.value = value,
                    destinations: [
                      for (int i = 0; i < pages.length; i++)
                        NavigationRailDestination(
                          icon: Icon(icons[i]),
                          selectedIcon: ScaleTransition(
                            scale: const AlwaysStoppedAnimation(1.1),
                            child: Icon(icons[i], color: Theme.of(context).colorScheme.primary),
                          ),
                          label: Text(labels[i].toUpperCase()),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16, top: 16, bottom: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: PageTransitionSwitcher(
                        transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
                          return FadeThroughTransition(
                            animation: primaryAnimation,
                            secondaryAnimation: secondaryAnimation,
                            child: child,
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(index),
                          child: pages[index],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: index == 2
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.of(context).pushNamed(ComparisonScreen.routeName),
                  icon: const Icon(IconlyLight.swap),
                  label: Text(l10n.t('comparison')),
                )
              : null,
        );
      },
    );
  }
}
