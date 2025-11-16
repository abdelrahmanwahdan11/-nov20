class TacticalInsight {
  const TacticalInsight({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.teamName,
    required this.badgeUrl,
    required this.metric,
    required this.changePercent,
    required this.positive,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final String teamName;
  final String badgeUrl;
  final String metric;
  final double changePercent;
  final bool positive;
}
