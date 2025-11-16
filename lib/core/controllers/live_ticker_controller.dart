import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/models/live_ticker.dart';
import '../../data/models/match.dart';

class LiveTickerController {
  LiveTickerController(this.match) {
    _notifier = ValueNotifier(_seedSnapshot());
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _tick());
  }

  final Match match;
  late final ValueNotifier<LiveTickerSnapshot> _notifier;
  ValueNotifier<LiveTickerSnapshot> get notifier => _notifier;

  late final LiveTickerStats _baseStats = LiveTickerStats(
    possessionHome: 52,
    possessionAway: 48,
    shotsHome: 5,
    shotsAway: 4,
    passesHome: 210,
    passesAway: 198,
    dangerHome: 6,
    dangerAway: 5,
  );

  Timer? _timer;
  final _random = Random();

  LiveTickerSnapshot _seedSnapshot() {
    return LiveTickerSnapshot(
      minute: match.status == 'FT' ? 90 : 55,
      homeScore: match.homeScore,
      awayScore: match.awayScore,
      stats: _baseStats,
      events: const [],
    );
  }

  void _tick() {
    final current = _notifier.value;
    if (current.minute >= 96) return;
    final nextMinute = (current.minute + 1 + _random.nextInt(2)).clamp(0, 96);
    var homeScore = current.homeScore;
    var awayScore = current.awayScore;

    final possessionHome = (48 + _random.nextInt(8) - 3).clamp(35, 65);
    final stats = current.stats.copyWith(
      possessionHome: possessionHome,
      possessionAway: 100 - possessionHome,
      shotsHome: current.stats.shotsHome + (_random.nextBool() ? 1 : 0),
      shotsAway: current.stats.shotsAway + (_random.nextInt(3) == 0 ? 1 : 0),
      passesHome: current.stats.passesHome + 12 + _random.nextInt(6),
      passesAway: current.stats.passesAway + 10 + _random.nextInt(6),
      dangerHome: current.stats.dangerHome + (_random.nextBool() ? 1 : 0),
      dangerAway: current.stats.dangerAway + (_random.nextBool() ? 1 : 0),
    );

    final events = List<LiveTickerEvent>.from(current.events);
    if (_random.nextDouble() > 0.78) {
      final isHome = _random.nextBool();
      final eventType = _random.nextDouble() > 0.7
          ? LiveTickerEventType.card
          : (_random.nextBool() ? LiveTickerEventType.goal : LiveTickerEventType.chance);
      if (eventType == LiveTickerEventType.goal) {
        if (isHome) {
          homeScore++;
        } else {
          awayScore++;
        }
      }
      final clubName = isHome ? match.home.name : match.away.name;
      final description = switch (eventType) {
        LiveTickerEventType.goal => '$clubName scores!',
        LiveTickerEventType.card => '$clubName booked',
        LiveTickerEventType.chance => '$clubName dangerous attack',
      };
      events.insert(
        0,
        LiveTickerEvent(
          minute: nextMinute,
          description: description,
          type: eventType,
          isHome: isHome,
        ),
      );
      if (events.length > 6) {
        events.removeLast();
      }
    }

    _notifier.value = current.copyWith(
      minute: nextMinute,
      homeScore: homeScore,
      awayScore: awayScore,
      stats: stats,
      events: events,
    );
  }

  void dispose() {
    _timer?.cancel();
    _notifier.dispose();
  }
}
