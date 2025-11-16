class Standing {
  const Standing({
    required this.position,
    required this.teamName,
    required this.league,
    required this.played,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.points,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.form,
  });

  final int position;
  final String teamName;
  final String league;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int points;
  final int goalsFor;
  final int goalsAgainst;
  final String form;

  int get goalDifference => goalsFor - goalsAgainst;
}
