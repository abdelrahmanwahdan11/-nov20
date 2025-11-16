import 'dart:math';

import '../models/league.dart';
import '../models/match.dart';
import '../models/news_article.dart';
import '../models/player.dart';
import '../models/standing.dart';
import '../models/team.dart';

final leagues = [
  const League(
    id: 'ucl',
    name: 'Champions League',
    logoUrl: 'https://images.unsplash.com/photo-1502877338535-766e1452684a',
    country: 'UEFA',
  ),
  const League(
    id: 'epl',
    name: 'Premier League',
    logoUrl: 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
    country: 'England',
  ),
  const League(
    id: 'laliga',
    name: 'La Liga',
    logoUrl: 'https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf',
    country: 'Spain',
  ),
];

final teams = [
  const Team(
    id: 'mci',
    name: 'Man City',
    logoUrl: 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',
    league: 'Premier League',
    country: 'England',
    points: 78,
  ),
  const Team(
    id: 'rm',
    name: 'Real Madrid',
    logoUrl: 'https://images.unsplash.com/photo-1489515217757-5fd1be406fef',
    league: 'La Liga',
    country: 'Spain',
    points: 82,
  ),
  const Team(
    id: 'psg',
    name: 'PSG',
    logoUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a',
    league: 'Ligue 1',
    country: 'France',
    points: 76,
  ),
  const Team(
    id: 'bar',
    name: 'Barcelona',
    logoUrl: 'https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf',
    league: 'La Liga',
    country: 'Spain',
    points: 74,
  ),
  const Team(
    id: 'bay',
    name: 'Bayern',
    logoUrl: 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
    league: 'Bundesliga',
    country: 'Germany',
    points: 71,
  ),
];

final players = [
  const Player(
    id: 'haaland',
    name: 'Erling Haaland',
    photoUrl: 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',
    club: 'Man City',
    position: 'FWD',
    jersey: 9,
    goals: 32,
    assists: 6,
    rating: 8.4,
  ),
  const Player(
    id: 'mbappe',
    name: 'Kylian Mbappé',
    photoUrl: 'https://images.unsplash.com/photo-1502877338535-766e1452684a',
    club: 'PSG',
    position: 'FWD',
    jersey: 7,
    goals: 28,
    assists: 10,
    rating: 8.2,
  ),
  const Player(
    id: 'bellingham',
    name: 'Jude Bellingham',
    photoUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a',
    club: 'Real Madrid',
    position: 'MID',
    jersey: 5,
    goals: 18,
    assists: 12,
    rating: 8.5,
  ),
];

final matches = List.generate(20, (index) {
  final teamA = teams[index % teams.length];
  final teamB = teams[(index + 1) % teams.length];
  return Match(
    id: 'match-$index',
    home: teamA,
    away: teamB,
    league: leagues[index % leagues.length].name,
    dateTime: DateTime.now().add(Duration(hours: index * 3)),
    status: index.isEven ? 'LIVE' : 'FT',
    homeScore: Random().nextInt(4),
    awayScore: Random().nextInt(4),
    venue: 'Nova Stadium',
  );
});

final news = List.generate(15, (index) {
  final categories = ['Latest', 'Transfer', 'Top News'];
  return NewsArticle(
    id: 'news-$index',
    title: 'Galactic derby set for fireworks #$index',
    imageUrl: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211',
    category: categories[index % categories.length],
    source: 'Nova Desk',
    timeAgo: '${index + 1}h',
    summary: 'Clubs prepare unique tactical plans for another spectacular match day.',
  );
});

final standings = List.generate(10, (index) {
  return Standing(
    position: index + 1,
    teamName: teams[index % teams.length].name,
    played: 30 + index,
    wins: 20 - index,
    draws: index,
    losses: 5,
    points: 65 - index,
  );
});

List<Match> fetchMatches({int page = 0, int limit = 6}) {
  final start = page * limit;
  final end = (start + limit).clamp(0, matches.length);
  if (start >= matches.length) return [];
  return matches.sublist(start, end);
}

List<Player> fetchPlayers({int page = 0, int limit = 6}) {
  final list = List<Player>.from(players)..addAll(players)..addAll(players);
  final start = page * limit;
  final end = (start + limit).clamp(0, list.length);
  if (start >= list.length) return [];
  return list.sublist(start, end);
}

List<NewsArticle> fetchNews({int page = 0, int limit = 5}) {
  final list = List<NewsArticle>.from(news)..addAll(news);
  final start = page * limit;
  final end = (start + limit).clamp(0, list.length);
  if (start >= list.length) return [];
  return list.sublist(start, end);
}
