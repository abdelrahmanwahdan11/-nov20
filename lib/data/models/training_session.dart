class TrainingSession {
  const TrainingSession({
    required this.id,
    required this.title,
    required this.focus,
    required this.club,
    required this.dateTime,
    required this.intensity,
    required this.imageUrl,
    required this.coachNote,
  });

  final String id;
  final String title;
  final String focus;
  final String club;
  final DateTime dateTime;
  final String intensity;
  final String imageUrl;
  final String coachNote;
}
