import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../core/controllers/navigation_controller.dart';
import '../../data/models/match.dart';
import '../../data/models/news_article.dart';
import '../../data/models/player.dart';
import '../../data/models/team.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/clubs/club_details_screen.dart';
import '../../features/comparison/comparison_screen.dart';
import '../../features/matches/match_details_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_story_screen.dart';
import '../../features/players/player_details_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/news/news_detail_screen.dart';

class AppRouter {
  static NavigationController? navController;
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case SplashScreen.routeName:
        return _buildSharedAxis(const SplashScreen(), settings);
      case OnboardingStoryScreen.routeName:
        return _buildSharedAxis(const OnboardingStoryScreen(), settings);
      case LoginScreen.routeName:
        return _buildSharedAxis(const LoginScreen(), settings);
      case RegisterScreen.routeName:
        return _buildSharedAxis(const RegisterScreen(), settings);
      case ForgotPasswordScreen.routeName:
        return _buildSharedAxis(const ForgotPasswordScreen(), settings);
      case MainShell.routeName:
        return _buildSharedAxis(MainShell(navigationController: navController!), settings);
      case MatchDetailsScreen.routeName:
        return _buildSharedAxis(
          MatchDetailsScreen(match: settings.arguments as Match),
          settings,
        );
      case ClubDetailsScreen.routeName:
        return _buildSharedAxis(
          ClubDetailsScreen(club: settings.arguments as Team),
          settings,
        );
      case PlayerDetailsScreen.routeName:
        return _buildSharedAxis(
          PlayerDetailsScreen(player: settings.arguments as Player),
          settings,
        );
      case ComparisonScreen.routeName:
        return _buildSharedAxis(
          ComparisonScreen(initialPayload: settings.arguments),
          settings,
        );
      case NewsDetailScreen.routeName:
        return _buildSharedAxis(
          NewsDetailScreen(article: settings.arguments as NewsArticle),
          settings,
        );
      default:
        return null;
    }
  }

  static PageRoute _buildSharedAxis(Widget child, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.scaled,
          child: child,
        );
      },
    );
  }
}
