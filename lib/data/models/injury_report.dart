class InjuryReport {
  const InjuryReport({
    required this.id,
    required this.playerId,
    required this.playerName,
    required this.type,
    required this.statusKey,
    required this.severity,
    required this.returnDate,
    required this.imageUrl,
    required this.description,
  });

  final String id;
  final String playerId;
  final String playerName;
  final String type;
  final String statusKey;
  final String severity;
  final DateTime returnDate;
  final String imageUrl;
  final String description;
}
