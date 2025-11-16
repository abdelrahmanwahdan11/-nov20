import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController(this._prefs);

  final SharedPreferences _prefs;
  final Set<String> _teams = {};
  final Set<String> _players = {};
  final Set<String> _matches = {};

  Set<String> get teams => _teams;
  Set<String> get players => _players;
  Set<String> get matches => _matches;

  Future<void> load() async {
    _teams..clear()..addAll(_prefs.getStringList('favorites_teams') ?? []);
    _players..clear()..addAll(_prefs.getStringList('favorites_players') ?? []);
    _matches..clear()..addAll(_prefs.getStringList('favorites_matches') ?? []);
    notifyListeners();
  }

  Future<void> toggleTeam(String id) async {
    if (_teams.contains(id)) {
      _teams.remove(id);
    } else {
      _teams.add(id);
    }
    await _prefs.setStringList('favorites_teams', _teams.toList());
    notifyListeners();
  }

  Future<void> togglePlayer(String id) async {
    if (_players.contains(id)) {
      _players.remove(id);
    } else {
      _players.add(id);
    }
    await _prefs.setStringList('favorites_players', _players.toList());
    notifyListeners();
  }

  Future<void> toggleMatch(String id) async {
    if (_matches.contains(id)) {
      _matches.remove(id);
    } else {
      _matches.add(id);
    }
    await _prefs.setStringList('favorites_matches', _matches.toList());
    notifyListeners();
  }
}
