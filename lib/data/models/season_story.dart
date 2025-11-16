class SeasonStory {
  const SeasonStory({
    required this.id,
    required this.teamId,
    required this.titleKey,
    required this.subtitleKey,
    required this.focusKey,
    required this.heroImage,
    required this.progress,
    required this.milestones,
  });

  final String id;
  final String teamId;
  final String titleKey;
  final String subtitleKey;
  final String focusKey;
  final String heroImage;
  final double progress;
  final List<JourneyMoment> milestones;
}

class JourneyMoment {
  const JourneyMoment({
    required this.labelKey,
    required this.descriptionKey,
  });

  final String labelKey;
  final String descriptionKey;
}
