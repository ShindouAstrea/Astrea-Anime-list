import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../data/mal_news_feed.dart';
import '../domain/news_classifier.dart';
import '../domain/news_item.dart';

/// Noticias de MAL filtradas: solo anime nuevo, nuevas temporadas y fechas
/// confirmadas. Las demás se pueden revisar con "Ver descartadas".
class NewsView extends StatefulWidget {
  const NewsView({super.key, this.feed, this.classifier = const NewsClassifier()});

  /// Por defecto, el feed de [AppScope].
  final MalNewsFeed? feed;
  final NewsClassifier classifier;

  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView> with AutomaticKeepAliveClientMixin {
  late final MalNewsFeed _feed = widget.feed ?? AppScope.of(context).news;
  late Future<List<ClassifiedNews>> _news = _load();

  final Set<NewsCategory> _selected = {
    NewsCategory.newAnime,
    NewsCategory.newSeason,
    NewsCategory.releaseWindow,
  };
  bool _showDiscarded = false;

  @override
  bool get wantKeepAlive => true;

  Future<List<ClassifiedNews>> _load() async {
    final items = await _feed.fetch();
    return [for (final item in items) (item: item, classification: widget.classifier.classify(item.title))];
  }

  Future<void> _refresh() {
    final future = _load();
    setState(() {
      _news = future;
    });
    return future.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder(
      future: _news,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.cloud_off,
            text: 'No se pudieron cargar las noticias.\n${snapshot.error}',
            action: FilledButton(onPressed: _refresh, child: const Text('Reintentar')),
          );
        }

        final all = snapshot.data!;
        final visible = [
          for (final news in all)
            if (_showDiscarded ? !news.classification.isRelevant : _selected.contains(news.classification.category))
              news,
        ];

        return RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _showDiscarded
                            ? Padding(
                                padding: const EdgeInsets.only(left: 4, top: 14),
                                child: Text(
                                  '${visible.length} de ${all.length} noticias descartadas por el filtro',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              )
                            : Wrap(
                                spacing: 8,
                                children: [
                                  for (final category in NewsCategory.values)
                                    if (category != NewsCategory.irrelevant)
                                      FilterChip(
                                        avatar: Icon(category.icon, color: Accent.of(context, category.seed).color),
                                        label: Text(category.label),
                                        showCheckmark: false,
                                        selectedColor: Accent.of(context, category.seed).container,
                                        selected: _selected.contains(category),
                                        onSelected: (value) => setState(
                                          () => value ? _selected.add(category) : _selected.remove(category),
                                        ),
                                      ),
                                ],
                              ),
                      ),
                      IconButton(
                        tooltip: _showDiscarded ? 'Ocultar descartadas' : 'Ver descartadas',
                        icon: Icon(_showDiscarded ? Icons.filter_alt : Icons.filter_alt_off_outlined),
                        onPressed: () => setState(() => _showDiscarded = !_showDiscarded),
                      ),
                    ],
                  ),
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.inbox_outlined,
                    text: _showDiscarded
                        ? 'No hay noticias descartadas.'
                        : 'Sin anuncios en las últimas ${all.length} noticias.',
                  ),
                )
              else
                SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, i) => _NewsTile(news: visible[i]),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({required this.news});

  final ClassifiedNews news;

  @override
  Widget build(BuildContext context) {
    final item = news.item;
    final theme = Theme.of(context);
    final thumbnail = item.thumbnail;
    final category = news.classification.category;
    final placeholder = ColoredBox(
      color: theme.colorScheme.secondaryContainer,
      child: Icon(Icons.article_outlined, color: theme.colorScheme.onSecondaryContainer),
    );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 56,
          child: thumbnail == null
              ? placeholder
              : Image.network(thumbnail.toString(), fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
        ),
      ),
      title: Text(item.title, maxLines: 3, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AccentLabel(label: category.label, seed: category.seed, icon: category.icon),
            if (item.publishedAt case final date?)
              Text(formatAgo(date), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
          ],
        ),
      ),
      onTap: () => launchUrl(item.link, mode: LaunchMode.externalApplication),
    );
  }
}
