import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/controllers/app_state.dart';
import 'core/controllers/locale_controller.dart';
import 'core/controllers/navigation_controller.dart';
import 'core/controllers/theme_controller.dart';
import 'core/localization/app_localizations.dart';
import 'core/routes/app_router.dart';
import 'features/auth/login_screen.dart';
import 'features/favorites/favorites_controller.dart';
import 'features/onboarding/presentation/screens/onboarding_story_screen.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final themeController = ThemeController(prefs);
  await themeController.load();
  final localeController = LocaleController(prefs);
  await localeController.load();
  final favoritesController = FavoritesController(prefs);
  await favoritesController.load();
  final navController = NavigationController();

  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  final authMode = prefs.getString('auth_mode');
  String nextRoute;
  if (!seenOnboarding) {
    nextRoute = OnboardingStoryScreen.routeName;
  } else if (authMode == null) {
    nextRoute = LoginScreen.routeName;
  } else {
    nextRoute = MainShell.routeName;
  }
  SplashConfig.nextRoute = nextRoute;
  AppRouter.navController = navController;
  AppState.favorites = favoritesController;
  AppState.theme = themeController;
  AppState.locale = localeController;

  runApp(NovaApp(
    themeController: themeController,
    localeController: localeController,
  ));
}

class NovaApp extends StatelessWidget {
  const NovaApp({super.key, required this.themeController, required this.localeController});

  final ThemeController themeController;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeController, localeController]),
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Nova Sports',
          locale: localeController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: themeController.lightTheme,
          darkTheme: themeController.darkTheme,
          themeMode: themeController.themeMode,
          initialRoute: SplashScreen.routeName,
          onGenerateRoute: AppRouter.onGenerateRoute,
        );
      },
    );
  }
}
