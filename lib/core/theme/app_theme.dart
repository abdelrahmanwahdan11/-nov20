import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color darkTop = Color(0xFF1B1740);
  static const Color darkBottom = Color(0xFF050816);
  static const Color cardBg = Color(0xFF161B2E);
  static const Color primaryDefault = Color(0xFF4F7CFF);
  static const Color primaryAlt = Color(0xFF24C7D9);
  static const Color accentLive = Color(0xFFFF4B55);
  static const Color accentSuccess = Color(0xFF29CC6A);
  static const Color textPrimary = Colors.white;
  static const double cardRadius = 24;

  static ThemeData buildDarkTheme(Color primary, {bool reduceAnimations = false}) {
    final textTheme = GoogleFonts.urbanistTextTheme(
      const TextTheme().apply(bodyColor: textPrimary, displayColor: textPrimary),
    );
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
        primary: primary,
        secondary: primaryAlt,
        background: darkBottom,
      ),
      textTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: reduceAnimations
                ? const NoTransitionsBuilder()
                : const OpenUpwardsPageTransitionsBuilder(),
        },
      ),
      cardColor: cardBg,
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white.withOpacity(0.04),
        selectedIconTheme: IconThemeData(color: primary, size: 28),
        unselectedIconTheme: const IconThemeData(color: Color(0xFFC8D0E4)),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: const Color(0xFF7A8199),
        ),
      ),
    );
  }

  static ThemeData buildLightTheme(Color primary, {bool reduceAnimations = false}) {
    final textTheme = GoogleFonts.urbanistTextTheme();
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F7FF),
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
      textTheme: textTheme,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: reduceAnimations
                ? const NoTransitionsBuilder()
                : const SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.scaled),
        },
      ),
      cardColor: Colors.white,
    );
  }
}

class NoTransitionsBuilder extends PageTransitionsBuilder {
  const NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
