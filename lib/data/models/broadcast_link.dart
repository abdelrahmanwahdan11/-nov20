class BroadcastLink {
  const BroadcastLink({
    required this.id,
    required this.matchId,
    required this.provider,
    required this.qualityLabel,
    required this.language,
    required this.logoUrl,
  });

  final String id;
  final String matchId;
  final String provider;
  final String qualityLabel;
  final String language;
  final String logoUrl;
}
