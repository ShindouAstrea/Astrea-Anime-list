import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_models.dart';
import '../../details/presentation/anime_detail_screen.dart';
import '../../filters/anime_filter.dart';
import '../../filters/presentation/filter_widgets.dart';
import '../../list/presentation/list_status_button.dart';
import 'search_screen.dart';
import 'season_picker.dart';

/// Animes que se estrenan en cada temporada.
class SeasonsScreen extends StatefulWidget {
  const SeasonsScreen({super.key});

  @override
  State<SeasonsScreen> createState() => _SeasonsScreenState();
}

class _SeasonsScreenState extends State<SeasonsScreen> {
  AnimeSeason _season = AnimeSeason.of(DateTime.now());
  bool _loading = false;
  late final AnimeFilterController _filter;

  /// Los animes de la temporada que se está viendo, sin filtrar.
  List<CatalogItem> _seasonItems = const [];

  @override
  void initState() {
    super.initState();
    _filter = AnimeFilterController(
      sorts: const [AnimeSort.score, AnimeSort.popularity, AnimeSort.title],
      storageKey: 'filter.seasons.sort',
      db: AppScope.of(context).db,
    )..restore();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    final catalog = AppScope.of(context).catalog;
    if (catalog == null) return;
    final season = _season;
    setState(() => _loading = true);
    try {
      await catalog.loadSeason(season, force: force);
    } catch (e) {
      if (mounted) showMessage(context, 'No se pudo cargar ${season.label}: ${describeError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _move(AnimeSeason season) {
    setState(() => _season = season);
    _load();
  }

  Future<void> _pick() async {
    final picked = await showSeasonPicker(context, initial: _season);
    if (picked != null && picked != _season) _move(picked);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = AppScope.of(context).catalog;
    final accent = Accent.of(context, _season.season.seed);
    final isCurrent = _season == AnimeSeason.of(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: accent.container,
        foregroundColor: accent.onContainer,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Temporada anterior',
              onPressed: () => _move(_season.previous),
              icon: const Icon(Icons.chevron_left),
            ),
            Flexible(
              child: InkWell(
                key: const Key('season-picker'),
                borderRadius: BorderRadius.circular(12),
                onTap: _pick,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_season.season.icon, color: accent.color),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_season.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(
                              isCurrent ? '${_season.season.months} · actual' : _season.season.months,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent.onContainer),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Temporada siguiente',
              onPressed: () => _move(_season.next),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        actions: [
          if (catalog != null) FilterButton(controller: _filter, options: () async => filterOptionsOf([for (final item in _seasonItems) item.anime])),
          if (catalog != null)
            IconButton(
              tooltip: 'Buscar anime',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
        ],
        bottom: _loading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(color: accent.color, backgroundColor: accent.container),
              )
            : null,
      ),
      body: catalog == null
          ? const EmptyState(
              icon: Icons.key_off_outlined,
              text: 'Falta configurar el Client ID de MyAnimeList para ver las temporadas.\nRevisa la pestaña Ajustes.',
            )
          : Column(
              children: [
                ActiveFiltersBar(controller: _filter),
                Expanded(
                  child: QueryBuilder(
                    query: _season,
                    watch: () => catalog.watchSeason(_season),
                    builder: (context, snapshot) {
                      _seasonItems = [
                        for (final item in snapshot.data ?? const <CatalogItem>[])
                          if (!ignoredMediaTypes.contains(item.anime.mediaType)) item,
                      ];
                      return ValueListenableBuilder(
                        valueListenable: _filter,
                        builder: (context, filter, _) => _list(filter.apply(_seasonItems, anime: (item) => item.anime), accent),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _list(List<CatalogItem> items, Accent accent) {
    Widget? empty;
    if (_seasonItems.isEmpty && !_loading) {
      empty = EmptyState(
        icon: _season.season.icon,
        seed: _season.season.seed,
        text: 'No hay animes confirmados para ${_season.label}.',
      );
    } else if (_seasonItems.isNotEmpty && items.isEmpty) {
      empty = NoFilterResults(controller: _filter);
    }

    return RefreshIndicator(
      color: accent.color,
      onRefresh: () => _load(force: true),
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [?empty == null ? null : Padding(padding: const EdgeInsets.only(top: 80), child: empty)],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final (:anime, :entry) = items[i];
                return AnimeTile(
                  anime: anime,
                  subtitle: AnimeFacts(anime: anime),
                  trailing: ListStatusButton(anime: anime, entry: entry),
                  onTap: () => AnimeDetailScreen.open(context, anime.id),
                );
              },
            ),
    );
  }
}
