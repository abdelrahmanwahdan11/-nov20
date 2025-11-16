import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/skeletons.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/news_article.dart';
import 'news_detail_screen.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with SingleTickerProviderStateMixin {
  static const _categoryValues = ['Latest', 'Transfer', 'Top News'];
  static const _categoryKeys = ['news_latest', 'news_transfer', 'news_top'];
  final List<NewsArticle> _articles = [];
  final _heroController = PageController(viewportFraction: 0.9);
  late final TabController _tabController;
  Timer? _autoTimer;
  int _page = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String? _tagFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categoryValues.length, vsync: this);
    _loadPage();
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_articles.isEmpty) return;
      final next = ((_heroController.page ?? 0).round() + 1) % _articles.length;
      _heroController.animateToPage(next, duration: const Duration(milliseconds: 700), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _heroController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPage() async {
    final items = fetchNews(page: _page);
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() {
      _articles.addAll(items);
      _loading = false;
      _loadingMore = false;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _articles.clear();
      _page = 0;
    });
    await _loadPage();
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    _page += 1;
    await _loadPage();
  }

  List<NewsArticle> _filteredFor(int tabIndex) {
    final category = _categoryValues[tabIndex];
    List<NewsArticle> filtered;
    if (category == 'Latest') {
      filtered = List.of(_articles);
    } else {
      filtered = _articles.where((article) => article.category == category).toList();
    }
    if (_tagFilter != null) {
      filtered = filtered.where((article) => article.tags.contains(_tagFilter)).toList();
    }
    return filtered;
  }

  List<String> get _availableTags {
    final tags = <String>{};
    for (final article in _articles) {
      tags.addAll(article.tags);
    }
    return tags.toList()..sort();
  }

  void _openArticle(NewsArticle article) {
    Navigator.of(context).pushNamed(NewsDetailScreen.routeName, arguments: article);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.t('news')),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              for (int i = 0; i < _categoryValues.length; i++)
                Tab(text: l10n.t(_categoryKeys[i])),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: SkeletonBox(height: 220, width: 220))
            : Column(
                children: [
                  SizedBox(
                    height: 240,
                    child: PageView.builder(
                      controller: _heroController,
                      itemCount: _articles.length,
                      itemBuilder: (context, index) {
                        final article = _articles[index % _articles.length];
                        return GestureDetector(
                          onTap: () => _openArticle(article),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: GlassCard(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Hero(
                                    tag: article.id,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.network(article.imageUrl, fit: BoxFit.cover),
                                    ),
                                  ),
                                  Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Colors.transparent, Color(0xCC050816)],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 20,
                                    right: 20,
                                    bottom: 20,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent.withOpacity(0.7),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(article.category.toUpperCase()),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
                                        Text('${article.timeAgo} • ${article.readMinutes} ${l10n.t('news_minutes_read')}'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(l10n.t('news_filter_tags'))),
                        TextButton(
                          onPressed: _tagFilter == null ? null : () => setState(() => _tagFilter = null),
                          child: Text(l10n.t('news_clear_filter')),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final tag in _availableTags)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(tag),
                              selected: _tagFilter == tag,
                              onSelected: (selected) => setState(() => _tagFilter = selected ? tag : null),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (!_loadingMore && notification.metrics.extentAfter < 200) {
                          _loadMore();
                        }
                        return false;
                      },
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          for (var i = 0; i < _categoryValues.length; i++)
                            RefreshIndicator(
                              onRefresh: _refresh,
                              child: _NewsList(
                                articles: _filteredFor(i),
                                loadingMore: _loadingMore,
                                onOpen: _openArticle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _NewsList extends StatelessWidget {
  const _NewsList({required this.articles, required this.loadingMore, required this.onOpen});

  final List<NewsArticle> articles;
  final bool loadingMore;
  final ValueChanged<NewsArticle> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: articles.length + (loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= articles.length) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final article = articles[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GlassCard(
            onTap: () => onOpen(article),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(article.imageUrl, width: 96, height: 96, fit: BoxFit.cover),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(article.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${article.source} • ${article.timeAgo}'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final tag in article.tags.take(3))
                            Chip(
                              label: Text(tag, style: const TextStyle(fontSize: 12)),
                              backgroundColor: Colors.white10,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
