class MomentumReport {
  const MomentumReport({
    required this.id,
    required this.teamName,
    required this.badgeUrl,
    required this.form,
    required this.trendPercent,
    required this.positive,
    required this.titleKey,
    required this.subtitleKey,
    required this.metricLabelKey,
    required this.metricValue,
    required this.focusKey,
  });

  final String id;
  final String teamName;
  final String badgeUrl;
  final String form;
  final double trendPercent;
  final bool positive;
  final String titleKey;
  final String subtitleKey;
  final String metricLabelKey;
  final String metricValue;
  final String focusKey;
}
