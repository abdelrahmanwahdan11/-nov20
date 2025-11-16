class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.source,
    required this.timeAgo,
    required this.summary,
  });

  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String source;
  final String timeAgo;
  final String summary;
}
