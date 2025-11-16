import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('ar')];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'app_name': 'Nova Sports',
      'next': 'Next',
      'skip': 'Skip',
      'get_started': 'Get Started',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'forgot_password': 'Forgot password?',
      'home': 'Explore',
      'matches': 'Matches',
      'clubs': 'Clubs',
      'players': 'Players',
      'news': 'News',
      'standings': 'Standings',
      'favorites': 'Favorites',
      'settings': 'Settings',
      'welcome_back': 'Welcome back!',
      'continue_guest': 'Continue as Guest',
      'password_strength': 'Password strength',
      'weak': 'Weak',
      'medium': 'Medium',
      'strong': 'Strong',
      'email_error': 'Please enter a valid email',
      'password_error': 'Password must be at least 6 characters',
      'news_latest': 'Latest',
      'news_transfer': 'Transfer',
      'news_top': 'Top News',
      'today_matches': "Today's matches",
      'quick_access': 'Quick Access',
      'ai_insights': 'AI-powered insights will appear here in future versions.',
      'search_hint': 'Search clubs, players, matches...',
      'language': 'Language',
      'theme_mode': 'Theme Mode',
      'primary_color': 'Primary color',
      'reduce_motion': 'Reduce animations',
      'about': 'About',
      'version': 'Version',
      'stats': 'Stats',
      'overview': 'Overview',
      'lineups': 'Lineups',
      'play_by_play': 'Play by Play',
      'live': 'LIVE',
      'comparison': 'Comparison',
      'compare': 'Compare',
      'favorites_empty': 'Add clubs, players or matches to your favorites',
      'search': 'Search',
      'onboard_live_title': 'Match Day Live',
      'onboard_live_sub': 'Dive into futuristic stats powered by glass dashboards.',
      'onboard_squad_title': 'Build Your Squad',
      'onboard_squad_sub': 'Follow clubs and players with immersive cards.',
      'onboard_news_title': 'Stay Updated',
      'onboard_news_sub': 'Live news, standings and AI suggestions in one rail.',
    },
    'ar': {
      'app_name': 'نوفا سبورت',
      'next': 'التالي',
      'skip': 'تخطي',
      'get_started': 'ابدأ الآن',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'home': 'استكشاف',
      'matches': 'المباريات',
      'clubs': 'الأندية',
      'players': 'اللاعبون',
      'news': 'الأخبار',
      'standings': 'الترتيب',
      'favorites': 'المفضلة',
      'settings': 'الإعدادات',
      'welcome_back': 'مرحبًا بعودتك!',
      'continue_guest': 'الدخول كضيف',
      'password_strength': 'قوة كلمة المرور',
      'weak': 'ضعيفة',
      'medium': 'متوسطة',
      'strong': 'قوية',
      'email_error': 'أدخل بريدًا صحيحًا',
      'password_error': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
      'news_latest': 'آخر الأخبار',
      'news_transfer': 'انتقالات',
      'news_top': 'أهم الأخبار',
      'today_matches': 'مباريات اليوم',
      'quick_access': 'وصول سريع',
      'ai_insights': 'سيتم عرض تحليلات الذكاء الاصطناعي هنا في الإصدارات القادمة.',
      'search_hint': 'ابحث عن الأندية أو اللاعبين أو المباريات...',
      'language': 'اللغة',
      'theme_mode': 'الوضع',
      'primary_color': 'اللون الأساسي',
      'reduce_motion': 'تقليل الحركات',
      'about': 'حول التطبيق',
      'version': 'الإصدار',
      'stats': 'إحصائيات',
      'overview': 'نظرة عامة',
      'lineups': 'التشكيلة',
      'play_by_play': 'أحداث المباراة',
      'live': 'مباشر',
      'comparison': 'المقارنة',
      'compare': 'قارن',
      'favorites_empty': 'أضف الأندية أو اللاعبين أو المباريات إلى المفضلة',
      'search': 'بحث',
      'onboard_live_title': 'مباشرة الآن',
      'onboard_live_sub': 'اغمر نفسك بإحصائيات مستقبلية مع لوحات زجاجية.',
      'onboard_squad_title': 'كوّن تشكيلتك',
      'onboard_squad_sub': 'تابع الأندية واللاعبين ببطاقات تفاعلية.',
      'onboard_news_title': 'ابقَ على اطلاع',
      'onboard_news_sub': 'الأخبار والترتيب واقتراحات الذكاء الاصطناعي في شريط واحد.',
    },
  };

  String t(String key) => _localizedValues[locale.languageCode]?[key] ?? key;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
