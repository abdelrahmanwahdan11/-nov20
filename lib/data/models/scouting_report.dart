class ScoutingReport {
  const ScoutingReport({
    required this.id,
    required this.playerId,
    required this.summaryKey,
    required this.tagKey,
    required this.strengthKeys,
    required this.growthKeys,
    required this.impactScore,
  });

  final String id;
  final String playerId;
  final String summaryKey;
  final String tagKey;
  final List<String> strengthKeys;
  final List<String> growthKeys;
  final double impactScore;
}
