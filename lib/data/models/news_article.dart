class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.source,
    required this.timeAgo,
    required this.summary,
    this.readMinutes = 4,
    this.tags = const <String>[],
    this.body = const <String>[],
  });

  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String source;
  final String timeAgo;
  final String summary;
  final int readMinutes;
  final List<String> tags;
  final List<String> body;
}
