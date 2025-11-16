import 'package:flutter/material.dart';

class LiveTickerSnapshot {
  const LiveTickerSnapshot({
    required this.minute,
    required this.homeScore,
    required this.awayScore,
    required this.stats,
    required this.events,
  });

  final int minute;
  final int homeScore;
  final int awayScore;
  final LiveTickerStats stats;
  final List<LiveTickerEvent> events;

  LiveTickerSnapshot copyWith({
    int? minute,
    int? homeScore,
    int? awayScore,
    LiveTickerStats? stats,
    List<LiveTickerEvent>? events,
  }) {
    return LiveTickerSnapshot(
      minute: minute ?? this.minute,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      stats: stats ?? this.stats,
      events: events ?? this.events,
    );
  }
}

class LiveTickerStats {
  const LiveTickerStats({
    required this.possessionHome,
    required this.possessionAway,
    required this.shotsHome,
    required this.shotsAway,
    required this.passesHome,
    required this.passesAway,
    required this.dangerHome,
    required this.dangerAway,
  });

  final int possessionHome;
  final int possessionAway;
  final int shotsHome;
  final int shotsAway;
  final int passesHome;
  final int passesAway;
  final int dangerHome;
  final int dangerAway;

  LiveTickerStats copyWith({
    int? possessionHome,
    int? possessionAway,
    int? shotsHome,
    int? shotsAway,
    int? passesHome,
    int? passesAway,
    int? dangerHome,
    int? dangerAway,
  }) {
    return LiveTickerStats(
      possessionHome: possessionHome ?? this.possessionHome,
      possessionAway: possessionAway ?? this.possessionAway,
      shotsHome: shotsHome ?? this.shotsHome,
      shotsAway: shotsAway ?? this.shotsAway,
      passesHome: passesHome ?? this.passesHome,
      passesAway: passesAway ?? this.passesAway,
      dangerHome: dangerHome ?? this.dangerHome,
      dangerAway: dangerAway ?? this.dangerAway,
    );
  }
}

class LiveTickerEvent {
  const LiveTickerEvent({
    required this.minute,
    required this.description,
    required this.type,
    required this.isHome,
  });

  final int minute;
  final String description;
  final LiveTickerEventType type;
  final bool isHome;
}

enum LiveTickerEventType { goal, card, chance }

extension LiveTickerEventTypeX on LiveTickerEventType {
  IconData get icon {
    switch (this) {
      case LiveTickerEventType.goal:
        return Icons.sports_soccer;
      case LiveTickerEventType.card:
        return Icons.square;
      case LiveTickerEventType.chance:
        return Icons.flash_on;
    }
  }

  Color color(ColorScheme scheme) {
    switch (this) {
      case LiveTickerEventType.goal:
        return scheme.secondary;
      case LiveTickerEventType.card:
        return Colors.amber;
      case LiveTickerEventType.chance:
        return scheme.primary;
    }
  }
}
