import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._prefs);

  final SharedPreferences _prefs;
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  Future<void> load() async {
    final code = _prefs.getString('locale');
    if (code != null) {
      _locale = Locale(code);
    }
    notifyListeners();
  }

  Future<void> updateLocale(Locale locale) async {
    _locale = locale;
    await _prefs.setString('locale', locale.languageCode);
    notifyListeners();
  }
}
