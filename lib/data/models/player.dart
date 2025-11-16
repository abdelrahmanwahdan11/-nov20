class Player {
  const Player({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.club,
    required this.position,
    required this.jersey,
    this.goals = 0,
    this.assists = 0,
    this.rating = 0,
    this.appearances = 0,
    this.shots = 0,
    this.chancesCreated = 0,
    this.cleanSheets = 0,
  });

  final String id;
  final String name;
  final String photoUrl;
  final String club;
  final String position;
  final int jersey;
  final int goals;
  final int assists;
  final double rating;
  final int appearances;
  final int shots;
  final int chancesCreated;
  final int cleanSheets;
}
