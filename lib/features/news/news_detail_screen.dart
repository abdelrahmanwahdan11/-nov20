import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_background.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/news_article.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.article});

  static const routeName = '/news-detail';
  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final related = fetchRelatedNews(article.id, take: 4);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 320,
              stretch: true,
              pinned: true,
              backgroundColor: Colors.transparent,
              title: Text(article.category),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
                title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                background: Hero(
                  tag: article.id,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(article.imageUrl, fit: BoxFit.cover),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xAA050816)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${l10n.t('news_source')}: ${article.source}'),
                                Text('${article.timeAgo} • ${article.readMinutes} ${l10n.t('news_minutes_read')}'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.share_outlined),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.t('news_share'))),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(article.summary, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.t('news_tags'), style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final tag in article.tags)
                                Chip(
                                  label: Text(tag.toUpperCase()),
                                  backgroundColor: Colors.white12,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (final paragraph in article.body)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          paragraph,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.t('news_read_full'))),
                      ),
                      icon: const Icon(Icons.visibility),
                      label: Text(l10n.t('news_read_full')),
                    ),
                    const SizedBox(height: 32),
                    Text(l10n.t('news_related'), style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    ...related.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          onTap: () => Navigator.of(context).pushReplacementNamed(
                            NewsDetailScreen.routeName,
                            arguments: item,
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(item.imageUrl, width: 56, height: 56, fit: BoxFit.cover),
                            ),
                            title: Text(item.title),
                            subtitle: Text('${item.source} • ${item.timeAgo}'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ),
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
