import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/skeletons.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/news_article.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with SingleTickerProviderStateMixin {
  int _page = 0;
  bool _loading = true;
  final List<NewsArticle> _news = [];
  late TabController _tabController;
  late Timer _timer;
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      final next = (_pageController.page?.round() ?? 0) + 1;
      _pageController.animateToPage(next % news.length, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  Future<void> _load() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _news.addAll(fetchNews(page: _page));
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _timer.cancel();
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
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
            tabs: [
              Tab(text: l10n.t('news_latest')),
              Tab(text: l10n.t('news_transfer')),
              Tab(text: l10n.t('news_top')),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: SkeletonBox(height: 200, width: 200))
            : Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _news.length,
                      itemBuilder: (context, index) {
                        final article = _news[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GlassCard(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(article.imageUrl, fit: BoxFit.cover),
                                Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(article.title, style: Theme.of(context).textTheme.titleLarge),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _NewsList(articles: _news),
                        _NewsList(articles: _news.where((a) => a.category == 'Transfer').toList()),
                        _NewsList(articles: _news.where((a) => a.category == 'Top News').toList()),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _NewsList extends StatelessWidget {
  const _NewsList({required this.articles});
  final List<NewsArticle> articles;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GlassCard(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(article.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(article.title),
            subtitle: Text('${article.source} • ${article.timeAgo}'),
          ),
        );
      },
    );
  }
}
