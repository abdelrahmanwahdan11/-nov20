class Team {
  const Team({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.league,
    required this.country,
    this.points = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
    this.cleanSheets = 0,
  });

  final String id;
  final String name;
  final String logoUrl;
  final String league;
  final String country;
  final int points;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final int cleanSheets;
}
