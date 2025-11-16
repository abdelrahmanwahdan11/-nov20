import 'dart:math';

import 'package:flutter/material.dart';

import '../models/broadcast_link.dart';
import '../models/fan_pulse.dart';
import '../models/injury_report.dart';
import '../models/league.dart';
import '../models/match.dart';
import '../models/momentum_report.dart';
import '../models/news_article.dart';
import '../models/player.dart';
import '../models/power_ranking.dart';
import '../models/scouting_report.dart';
import '../models/season_award.dart';
import '../models/season_story.dart';
import '../models/standing.dart';
import '../models/tactical_insight.dart';
import '../models/team.dart';
import '../models/training_session.dart';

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
    wins: 24,
    draws: 6,
    losses: 2,
    goalsFor: 85,
    goalsAgainst: 24,
    cleanSheets: 17,
  ),
  const Team(
    id: 'rm',
    name: 'Real Madrid',
    logoUrl: 'https://images.unsplash.com/photo-1489515217757-5fd1be406fef',
    league: 'La Liga',
    country: 'Spain',
    points: 82,
    wins: 26,
    draws: 4,
    losses: 3,
    goalsFor: 78,
    goalsAgainst: 20,
    cleanSheets: 18,
  ),
  const Team(
    id: 'psg',
    name: 'PSG',
    logoUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a',
    league: 'Ligue 1',
    country: 'France',
    points: 76,
    wins: 23,
    draws: 7,
    losses: 2,
    goalsFor: 81,
    goalsAgainst: 27,
    cleanSheets: 14,
  ),
  const Team(
    id: 'bar',
    name: 'Barcelona',
    logoUrl: 'https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf',
    league: 'La Liga',
    country: 'Spain',
    points: 74,
    wins: 22,
    draws: 5,
    losses: 5,
    goalsFor: 75,
    goalsAgainst: 32,
    cleanSheets: 12,
  ),
  const Team(
    id: 'bay',
    name: 'Bayern',
    logoUrl: 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
    league: 'Bundesliga',
    country: 'Germany',
    points: 71,
    wins: 21,
    draws: 8,
    losses: 3,
    goalsFor: 79,
    goalsAgainst: 28,
    cleanSheets: 11,
  ),
];

final powerRankings = [
  PowerRanking(
    id: 'power_mci',
    teamId: 'mci',
    teamName: 'Man City',
    badgeUrl: 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',
    position: 1,
    formIndex: 92.5,
    momentum: 0.86,
    rising: true,
    summaryKey: 'power_summary_mci',
    trendLabelKey: 'power_trend_surge',
    highlightValue: '5W',
    accentColor: const Color(0xFF4F7CFF),
  ),
  PowerRanking(
    id: 'power_rm',
    teamId: 'rm',
    teamName: 'Real Madrid',
    badgeUrl: 'https://images.unsplash.com/photo-1489515217757-5fd1be406fef',
    position: 2,
    formIndex: 90.1,
    momentum: 0.74,
    rising: true,
    summaryKey: 'power_summary_rm',
    trendLabelKey: 'power_trend_stable',
    highlightValue: '8 unbeaten',
    accentColor: const Color(0xFF24C7D9),
  ),
  PowerRanking(
    id: 'power_psg',
    teamId: 'psg',
    teamName: 'PSG',
    badgeUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a',
    position: 3,
    formIndex: 86.4,
    momentum: 0.62,
    rising: false,
    summaryKey: 'power_summary_psg',
    trendLabelKey: 'power_trend_reset',
    highlightValue: '3W-1D',
    accentColor: const Color(0xFFFF4B55),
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
    appearances: 34,
    shots: 112,
    chancesCreated: 21,
    cleanSheets: 0,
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
    appearances: 33,
    shots: 118,
    chancesCreated: 34,
    cleanSheets: 0,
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
    appearances: 35,
    shots: 62,
    chancesCreated: 54,
    cleanSheets: 0,
  ),
];

final playerScoutingReports = [
  const ScoutingReport(
    id: 'scout_haaland',
    playerId: 'haaland',
    summaryKey: 'scouting_summary_haaland',
    tagKey: 'scouting_tag_finisher',
    strengthKeys: [
      'scouting_strength_relentless',
      'scouting_strength_press',
      'scouting_strength_carry',
    ],
    growthKeys: [
      'scouting_growth_linkup',
      'scouting_growth_rightfoot',
    ],
    impactScore: 92,
  ),
  const ScoutingReport(
    id: 'scout_mbappe',
    playerId: 'mbappe',
    summaryKey: 'scouting_summary_mbappe',
    tagKey: 'scouting_tag_sprinter',
    strengthKeys: [
      'scouting_strength_poacher',
      'scouting_strength_finalball',
      'scouting_strength_versatile',
    ],
    growthKeys: [
      'scouting_growth_transition',
      'scouting_growth_spacing',
    ],
    impactScore: 90,
  ),
  const ScoutingReport(
    id: 'scout_bellingham',
    playerId: 'bellingham',
    summaryKey: 'scouting_summary_bellingham',
    tagKey: 'scouting_tag_conductor',
    strengthKeys: [
      'scouting_strength_power_mid',
      'scouting_strength_overload',
      'scouting_strength_pressresist',
    ],
    growthKeys: [
      'scouting_growth_switch',
      'scouting_growth_boxruns',
    ],
    impactScore: 91,
  ),
];

final injuryReports = [
  InjuryReport(
    id: 'injury-haaland',
    playerId: 'haaland',
    playerName: 'Erling Haaland',
    type: 'Hamstring tightness',
    statusKey: 'fitness_questionable',
    severity: 'Day to day',
    returnDate: DateTime.now().add(const Duration(days: 3)),
    imageUrl: 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',
    description: 'Medical staff managing sprint load after congested fixtures.',
  ),
  InjuryReport(
    id: 'injury-mbappe',
    playerId: 'mbappe',
    playerName: 'Kylian Mbappé',
    type: 'Ankle knock',
    statusKey: 'fitness_ready',
    severity: 'Monitoring',
    returnDate: DateTime.now().add(const Duration(days: 1)),
    imageUrl: 'https://images.unsplash.com/photo-1502877338535-766e1452684a',
    description: 'Completed individual drills and expected to rejoin full session.',
  ),
  InjuryReport(
    id: 'injury-bellingham',
    playerId: 'bellingham',
    playerName: 'Jude Bellingham',
    type: 'Shoulder impact',
    statusKey: 'fitness_out',
    severity: '7 days',
    returnDate: DateTime.now().add(const Duration(days: 7)),
    imageUrl: 'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a',
    description: 'Stabilisation phase underway with limited contact work.',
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
  final tagsPool = [
    ['Live', 'Trending'],
    ['Transfer', 'Rumor'],
    ['Tactics', 'Insight'],
    ['Injury', 'Medical'],
    ['Records', 'Analytics'],
  ];
  final body = [
    'Analysts around Europe expect brave lineups with glass dashboards guiding decisions.',
    'Nova insiders report that both managers will rotate wing-backs to chase the overload.',
    'AI-powered scouts flagged midfield matchups as the true battleground for supremacy.',
  ];
  return NewsArticle(
    id: 'news-$index',
    title: 'Galactic derby set for fireworks #$index',
    imageUrl: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211',
    category: categories[index % categories.length],
    source: 'Nova Desk',
    timeAgo: '${index + 1}h',
    summary: 'Clubs prepare unique tactical plans for another spectacular match day.',
    readMinutes: 3 + index % 4,
    tags: tagsPool[index % tagsPool.length],
    body: body,
  );
});

final tacticalInsights = [
  TacticalInsight(
    id: 'pressing',
    titleKey: 'insight_pressing_title',
    descriptionKey: 'insight_pressing_sub',
    teamName: teams.first.name,
    badgeUrl: teams.first.logoUrl,
    metric: 'PPDA 7.2',
    changePercent: -2.3,
    positive: true,
  ),
  TacticalInsight(
    id: 'transitions',
    titleKey: 'insight_transitions_title',
    descriptionKey: 'insight_transitions_sub',
    teamName: teams[1].name,
    badgeUrl: teams[1].logoUrl,
    metric: 'Direct speed +18%',
    changePercent: 1.8,
    positive: true,
  ),
  TacticalInsight(
    id: 'finishing',
    titleKey: 'insight_finishing_title',
    descriptionKey: 'insight_finishing_sub',
    teamName: teams[2].name,
    badgeUrl: teams[2].logoUrl,
    metric: 'xG conversion 1.34',
    changePercent: 0.9,
    positive: true,
  ),
];

final trainingSessions = [
  TrainingSession(
    id: 'session-press',
    title: 'Press triggers recalibration',
    focus: 'High press choreography',
    club: 'Man City',
    dateTime: DateTime.now().add(const Duration(hours: 6)),
    intensity: 'High',
    imageUrl: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211',
    coachNote: 'Two-touch rule inside the half-spaces to keep tempo sharp.',
  ),
  TrainingSession(
    id: 'session-transition',
    title: 'Madrid transition lab',
    focus: 'Defensive to attacking switch',
    club: 'Real Madrid',
    dateTime: DateTime.now().add(const Duration(hours: 12)),
    intensity: 'Medium',
    imageUrl: 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
    coachNote: 'Wide forwards pin fullbacks before bursting inside lanes.',
  ),
  TrainingSession(
    id: 'session-psg',
    title: 'Paris finishing clinic',
    focus: 'Final-third overloads',
    club: 'PSG',
    dateTime: DateTime.now().add(const Duration(hours: 18)),
    intensity: 'Tactical',
    imageUrl: 'https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf',
    coachNote: 'Alternate between cut-back and inverted runs every rep.',
  ),
];

final fanPulsePolls = [
  const FanPulse(
    id: 'pulse-midfield',
    matchId: 'match-0',
    questionKey: 'pulse_question_midfield',
    tagKey: 'pulse_tag_live',
    sponsoredBy: 'Nova Pulse',
    options: [
      const FanPulseOption(id: 'home-dominate', labelKey: 'pulse_option_midfield_home', percent: 62),
      const FanPulseOption(id: 'away-break', labelKey: 'pulse_option_midfield_away', percent: 38),
    ],
  ),
  const FanPulse(
    id: 'pulse-firstgoal',
    matchId: 'match-1',
    questionKey: 'pulse_question_finalthird',
    tagKey: 'pulse_tag_matchday',
    options: [
      const FanPulseOption(id: 'home-first', labelKey: 'pulse_option_firstgoal_home', percent: 54),
      const FanPulseOption(id: 'away-first', labelKey: 'pulse_option_firstgoal_away', percent: 46),
    ],
  ),
];

final momentumReports = [
  MomentumReport(
    id: 'momentum-city',
    teamName: teams[0].name,
    badgeUrl: teams[0].logoUrl,
    form: 'W W W D W',
    trendPercent: 14.2,
    positive: true,
    titleKey: 'momentum_city_title',
    subtitleKey: 'momentum_city_sub',
    metricLabelKey: 'momentum_metric_press',
    metricValue: 'PPDA 7.8',
    focusKey: 'momentum_focus_halfspaces',
  ),
  MomentumReport(
    id: 'momentum-madrid',
    teamName: teams[1].name,
    badgeUrl: teams[1].logoUrl,
    form: 'W D L W L',
    trendPercent: -6.1,
    positive: false,
    titleKey: 'momentum_madrid_title',
    subtitleKey: 'momentum_madrid_sub',
    metricLabelKey: 'momentum_metric_transition',
    metricValue: 'xT 0.87',
    focusKey: 'momentum_focus_transitions',
  ),
  MomentumReport(
    id: 'momentum-psg',
    teamName: teams[2].name,
    badgeUrl: teams[2].logoUrl,
    form: 'D W W W W',
    trendPercent: 8.4,
    positive: true,
    titleKey: 'momentum_psg_title',
    subtitleKey: 'momentum_psg_sub',
    metricLabelKey: 'momentum_metric_finalthird',
    metricValue: 'xG 2.45',
    focusKey: 'momentum_focus_finishing',
  ),
];

final seasonStories = [
  SeasonStory(
    id: 'journey-city',
    teamId: teams[0].id,
    titleKey: 'story_city_title',
    subtitleKey: 'story_city_subtitle',
    focusKey: 'story_city_focus',
    heroImage: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211',
    progress: 0.78,
    milestones: const [
      JourneyMoment(labelKey: 'story_city_m1', descriptionKey: 'story_city_m1_desc'),
      JourneyMoment(labelKey: 'story_city_m2', descriptionKey: 'story_city_m2_desc'),
      JourneyMoment(labelKey: 'story_city_m3', descriptionKey: 'story_city_m3_desc'),
    ],
  ),
  SeasonStory(
    id: 'journey-madrid',
    teamId: teams[1].id,
    titleKey: 'story_madrid_title',
    subtitleKey: 'story_madrid_subtitle',
    focusKey: 'story_madrid_focus',
    heroImage: 'https://images.unsplash.com/photo-1508609349937-5ec4ae374ebf',
    progress: 0.64,
    milestones: const [
      JourneyMoment(labelKey: 'story_madrid_m1', descriptionKey: 'story_madrid_m1_desc'),
      JourneyMoment(labelKey: 'story_madrid_m2', descriptionKey: 'story_madrid_m2_desc'),
      JourneyMoment(labelKey: 'story_madrid_m3', descriptionKey: 'story_madrid_m3_desc'),
    ],
  ),
  SeasonStory(
    id: 'journey-psg',
    teamId: teams[2].id,
    titleKey: 'story_psg_title',
    subtitleKey: 'story_psg_subtitle',
    focusKey: 'story_psg_focus',
    heroImage: 'https://images.unsplash.com/photo-1518091043644-c1d4457512c6',
    progress: 0.71,
    milestones: const [
      JourneyMoment(labelKey: 'story_psg_m1', descriptionKey: 'story_psg_m1_desc'),
      JourneyMoment(labelKey: 'story_psg_m2', descriptionKey: 'story_psg_m2_desc'),
      JourneyMoment(labelKey: 'story_psg_m3', descriptionKey: 'story_psg_m3_desc'),
    ],
  ),
];

final seasonAwards = [
  SeasonAward(
    id: 'award-potm-haaland',
    titleKey: 'award_potm_title',
    descriptionKey: 'award_potm_desc',
    highlightLabelKey: 'award_highlight_goals',
    highlightValue: '9',
    metricLabelKey: 'award_metric_conversion',
    metricValue: '42%',
    winnerId: players[0].id,
    winnerName: players[0].name,
    winnerType: SeasonAwardType.player,
    imageUrl: players[0].photoUrl,
    accentColor: const Color(0xFFFF4B55),
  ),
  SeasonAward(
    id: 'award-playmaker-bellingham',
    titleKey: 'award_playmaker_title',
    descriptionKey: 'award_playmaker_desc',
    highlightLabelKey: 'award_highlight_chances',
    highlightValue: '14',
    metricLabelKey: 'award_metric_chances',
    metricValue: '3.1 xA',
    winnerId: players[2].id,
    winnerName: players[2].name,
    winnerType: SeasonAwardType.player,
    imageUrl: players[2].photoUrl,
    accentColor: const Color(0xFF2CD9FF),
  ),
  SeasonAward(
    id: 'award-club-mancity',
    titleKey: 'award_club_title',
    descriptionKey: 'award_club_desc',
    highlightLabelKey: 'award_highlight_clean_sheets',
    highlightValue: '4',
    metricLabelKey: 'award_metric_press',
    metricValue: 'PPDA 7.5',
    winnerId: teams[0].id,
    winnerName: teams[0].name,
    winnerType: SeasonAwardType.club,
    imageUrl: teams[0].logoUrl,
    accentColor: const Color(0xFF24C7D9),
  ),
  SeasonAward(
    id: 'award-club-psg',
    titleKey: 'award_attack_title',
    descriptionKey: 'award_attack_desc',
    highlightLabelKey: 'award_highlight_goals',
    highlightValue: '13',
    metricLabelKey: 'award_metric_finalthird',
    metricValue: 'xG 2.6',
    winnerId: teams[2].id,
    winnerName: teams[2].name,
    winnerType: SeasonAwardType.club,
    imageUrl: teams[2].logoUrl,
    accentColor: const Color(0xFFF9D23B),
  ),
];

final broadcastLinks = [
  const BroadcastLink(
    id: 'broadcast-1',
    matchId: 'match-0',
    provider: 'Nova+',
    qualityLabel: '4K HDR',
    language: 'EN',
    logoUrl: 'https://images.unsplash.com/photo-1489515217757-5fd1be406fef',
  ),
  const BroadcastLink(
    id: 'broadcast-2',
    matchId: 'match-0',
    provider: 'Arena MENA',
    qualityLabel: 'Full HD',
    language: 'AR',
    logoUrl: 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',
  ),
  const BroadcastLink(
    id: 'broadcast-3',
    matchId: 'match-1',
    provider: 'Stadium Live',
    qualityLabel: 'Ultra HD',
    language: 'EN',
    logoUrl: 'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
  ),
];

final standingsByLeague = {
  for (final league in leagues)
    league.name: List.generate(10, (index) {
      final seedTeam = teams[index % teams.length];
      final wins = 22 - index;
      final draws = 5 + index % 3;
      final losses = 3 + index % 2;
      final goalsFor = 60 - index * 2 + index % 4;
      final goalsAgainst = 25 + index;
      final form = ['W', 'W', 'D', 'L', 'W']..shuffle();
      return Standing(
        position: index + 1,
        teamName: '${seedTeam.name} ${league.name.substring(0, 1)}$index',
        league: league.name,
        played: 30 + index,
        wins: wins.clamp(0, 38),
        draws: draws,
        losses: losses,
        points: (wins * 3) + draws,
        goalsFor: goalsFor,
        goalsAgainst: goalsAgainst,
        form: form.take(5).join(' '),
      );
    }),
};

final standings = standingsByLeague.values.first;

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

List<Standing> fetchStandingsByLeague(String league) {
  final rows = standingsByLeague[league] ?? standingsByLeague.values.first;
  return List<Standing>.from(rows);
}

List<NewsArticle> fetchRelatedNews(String excludeId, {int take = 3}) {
  return news.where((article) => article.id != excludeId).take(take).toList();
}

List<FanPulse> fetchFanPulseForMatch(String matchId) {
  return fanPulsePolls.where((poll) => poll.matchId == matchId).toList();
}

List<BroadcastLink> fetchBroadcastLinks(String matchId) {
  return broadcastLinks.where((link) => link.matchId == matchId).toList();
}

List<SeasonAward> fetchAwards({SeasonAwardType? type, int? take}) {
  Iterable<SeasonAward> list = seasonAwards;
  if (type != null) {
    list = list.where((award) => award.winnerType == type);
  }
  if (take != null) {
    list = list.take(take);
  }
  return list.toList();
}

List<SeasonAward> fetchAwardsForWinner(String winnerId) {
  return seasonAwards.where((award) => award.winnerId == winnerId).toList();
}

List<PowerRanking> fetchPowerGrid({int take = 5}) {
  return powerRankings.take(take).toList();
}

PowerRanking? fetchPowerRankingForTeam(String teamId) {
  try {
    return powerRankings.firstWhere((entry) => entry.teamId == teamId);
  } catch (_) {
    return null;
  }
}

List<ScoutingReport> fetchScoutingForPlayer(String playerId) {
  return playerScoutingReports.where((report) => report.playerId == playerId).toList();
}
