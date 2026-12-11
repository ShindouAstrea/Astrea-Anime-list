import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mal_news_feed.dart';
import '../domain/news_classifier.dart';
import '../domain/news_item.dart';

/// Lista de anuncios: solo anime nuevo, nuevas temporadas y fechas confirmadas.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, this.feed, this.classifier = const NewsClassifier()});

  final MalNewsFeed? feed;
  final NewsClassifier classifier;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  late final MalNewsFeed _feed = widget.feed ?? MalNewsFeed();
  late Future<List<ClassifiedNews>> _news = _load();

  final Set<NewsCategory> _selected = {
    NewsCategory.newAnime,
    NewsCategory.newSeason,
    NewsCategory.releaseWindow,
  };
  bool _showDiscarded = false;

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
  void dispose() {
    if (widget.feed == null) _feed.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avisos'),
        actions: [
          IconButton(
            tooltip: _showDiscarded ? 'Ocultar descartadas' : 'Ver descartadas',
            icon: Icon(_showDiscarded ? Icons.filter_alt : Icons.filter_alt_off_outlined),
            onPressed: () => setState(() => _showDiscarded = !_showDiscarded),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _news,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.cloud_off,
              text: 'No se pudieron cargar las noticias.\n${snapshot.error}',
              action: FilledButton(onPressed: _refresh, child: const Text('Reintentar')),
            );
          }

          final all = snapshot.data!;
          final visible = [
            for (final news in all)
              if (_showDiscarded
                  ? !news.classification.isRelevant
                  : _selected.contains(news.classification.category))
                news,
          ];

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _showDiscarded
                      ? _DiscardedHeader(discarded: visible.length, total: all.length)
                      : _CategoryFilter(
                          selected: _selected,
                          onChanged: (category, value) => setState(
                            () => value ? _selected.add(category) : _selected.remove(category),
                          ),
                        ),
                ),
                if (visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Message(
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
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onChanged});

  final Set<NewsCategory> selected;
  final void Function(NewsCategory category, bool selected) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Wrap(
        spacing: 8,
        children: [
          for (final category in NewsCategory.values)
            if (category != NewsCategory.irrelevant)
              FilterChip(
                label: Text(category.label),
                selected: selected.contains(category),
                onSelected: (value) => onChanged(category, value),
              ),
        ],
      ),
    );
  }
}

class _DiscardedHeader extends StatelessWidget {
  const _DiscardedHeader({required this.discarded, required this.total});

  final int discarded;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        '$discarded de $total noticias descartadas por el filtro',
        style: Theme.of(context).textTheme.bodySmall,
      ),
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

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox.square(
          dimension: 56,
          child: thumbnail == null
              ? const ColoredBox(color: Colors.black12, child: Icon(Icons.article_outlined))
              : Image.network(
                  thumbnail.toString(),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black12),
                ),
        ),
      ),
      title: Text(item.title, maxLines: 3, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          [news.classification.category.label, if (item.publishedAt case final date?) _ago(date)].join(' · '),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
        ),
      ),
      onTap: () => launchUrl(item.link, mode: LaunchMode.externalApplication),
    );
  }

  static String _ago(DateTime date) {
    final diff = DateTime.now().toUtc().difference(date);
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes.clamp(1, 59)} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    return 'hace ${diff.inDays} d';
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
