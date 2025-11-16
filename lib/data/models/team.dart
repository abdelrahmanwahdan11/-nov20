class Team {
  const Team({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.league,
    required this.country,
    this.points = 0,
  });

  final String id;
  final String name;
  final String logoUrl;
  final String league;
  final String country;
  final int points;
}
