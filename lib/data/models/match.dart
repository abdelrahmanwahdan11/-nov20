import 'team.dart';

class Match {
  const Match({
    required this.id,
    required this.home,
    required this.away,
    required this.league,
    required this.dateTime,
    required this.status,
    required this.homeScore,
    required this.awayScore,
    this.venue = '',
  });

  final String id;
  final Team home;
  final Team away;
  final String league;
  final DateTime dateTime;
  final String status;
  final int homeScore;
  final int awayScore;
  final String venue;
}
