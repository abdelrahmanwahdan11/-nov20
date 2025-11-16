class FanPulseOption {
  const FanPulseOption({
    required this.id,
    required this.labelKey,
    required this.percent,
  });

  final String id;
  final String labelKey;
  final double percent;
}

class FanPulse {
  const FanPulse({
    required this.id,
    required this.matchId,
    required this.questionKey,
    required this.tagKey,
    required this.options,
    this.sponsoredBy,
  });

  final String id;
  final String matchId;
  final String questionKey;
  final String tagKey;
  final List<FanPulseOption> options;
  final String? sponsoredBy;
}
