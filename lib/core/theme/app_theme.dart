import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color darkTop = Color(0xFF211D4F);
  static const Color darkBottom = Color(0xFF050A19);
  static const Color darkSurface = Color(0xFF12163A);
  static const Color cardBg = Color(0xFF171C3A);
  static const Color primaryDefault = Color(0xFF4F7CFF);
  static const Color primaryAlt = Color(0xFF24C7D9);
  static const Color accentLive = Color(0xFFFF4B55);
  static const Color accentSuccess = Color(0xFF29CC6A);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFD4D8F3);
  static const Color textMuted = Color(0xFF8E93B8);
  static const double cardRadius = 24;

  static ThemeData buildDarkTheme(Color primary, {bool reduceAnimations = false}) {
    final base = GoogleFonts.urbanistTextTheme();
    final blendedSurface = Color.alphaBlend(Colors.white.withOpacity(0.04), darkSurface);
    final textTheme = base.apply(bodyColor: textPrimary, displayColor: textPrimary).copyWith(
          titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: textPrimary),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: textPrimary),
          bodyMedium: base.bodyMedium?.copyWith(color: textSecondary),
          bodySmall: base.bodySmall?.copyWith(color: textMuted),
          labelLarge: base.labelLarge?.copyWith(color: textSecondary),
        );
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: Colors.white,
      secondary: primaryAlt,
      onSecondary: Colors.black,
      error: accentLive,
      onError: Colors.white,
      background: darkBottom,
      onBackground: textPrimary,
      surface: blendedSurface,
      onSurface: textPrimary,
      tertiary: accentSuccess,
      onTertiary: Colors.black,
      surfaceTint: primary,
      outline: Colors.white.withOpacity(0.2),
      outlineVariant: Colors.white.withOpacity(0.08),
      shadow: Colors.black,
      scrim: Colors.black,
    );
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      colorScheme: colorScheme,
      textTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      iconTheme: const IconThemeData(color: textSecondary, size: 22),
      appBarTheme: AppBarTheme(
        elevation: 0,
        color: Colors.transparent,
        foregroundColor: textPrimary,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardTheme(
        color: colorScheme.surface.withOpacity(0.9),
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary.withOpacity(0.9)),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withOpacity(0.05),
        selectedColor: primary.withOpacity(0.35),
        disabledColor: Colors.white.withOpacity(0.03),
        labelStyle: const TextStyle(color: textSecondary),
        secondaryLabelStyle: const TextStyle(color: textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      listTileTheme: ListTileThemeData(
        textColor: textTheme.bodyLarge?.color,
        iconColor: textSecondary,
        dense: true,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white.withOpacity(0.05),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        indicatorColor: primary.withOpacity(0.35),
        selectedIconTheme: IconThemeData(color: Colors.white, size: 28, shadows: [
          Shadow(color: primary.withOpacity(0.7), blurRadius: 16),
        ]),
        unselectedIconTheme: const IconThemeData(color: textMuted),
        selectedLabelTextStyle: textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: textMuted),
      ),
      dividerTheme: DividerThemeData(color: Colors.white.withOpacity(0.12), thickness: 1, space: 24),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary, textStyle: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStatePropertyAll(primary),
        trackColor: MaterialStatePropertyAll(primary.withOpacity(0.3)),
      ),
      radioTheme: RadioThemeData(fillColor: MaterialStatePropertyAll(primary)),
      checkboxTheme: CheckboxThemeData(fillColor: MaterialStatePropertyAll(primary)),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Color.alphaBlend(Colors.black.withOpacity(0.2), colorScheme.surface),
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: reduceAnimations
                ? const NoTransitionsBuilder()
                : const OpenUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData buildLightTheme(Color primary, {bool reduceAnimations = false}) {
    final base = GoogleFonts.urbanistTextTheme();
    final colorScheme = ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.light);
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F7FF),
      colorScheme: colorScheme,
      textTheme: base.copyWith(
        titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        color: Colors.transparent,
        foregroundColor: colorScheme.onBackground,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceVariant,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white.withOpacity(0.9),
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: reduceAnimations
                ? const NoTransitionsBuilder()
                : const SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.scaled),
        },
      ),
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
