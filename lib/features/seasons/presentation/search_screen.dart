import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_models.dart';
import '../../details/presentation/anime_detail_screen.dart';
import '../../filters/anime_filter.dart';
import '../../filters/presentation/filter_widgets.dart';
import '../../list/presentation/list_status_button.dart';

/// Búsqueda en el catálogo de MAL, para agregar animes que no están en las
/// temporadas ni en los avisos.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Future<List<AnimeRow>>? _results;
  List<AnimeRow> _found = const [];
  final _filter = AnimeFilterController(
    sorts: const [AnimeSort.relevance, AnimeSort.score, AnimeSort.popularity, AnimeSort.newest, AnimeSort.title],
  );

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  void _search(String query) {
    final services = AppScope.of(context);
    if (query.trim().length < 3) {
      showMessage(context, 'Escribe al menos 3 letras.');
      return;
    }
    setState(() {
      _results = () async {
        final found = await services.catalog!.search(query.trim());
        final rows = <AnimeRow>[];
        for (final anime in found) {
          if (ignoredMediaTypes.contains(anime.mediaType)) continue;
          if (await services.db.anime(anime.id) case final row?) rows.add(row);
        }
        return _found = rows;
      }();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(hintText: 'Buscar en MyAnimeList', border: InputBorder.none),
          onSubmitted: _search,
        ),
        actions: [
          if (_results != null) FilterButton(controller: _filter, options: () async => filterOptionsOf(_found)),
        ],
      ),
      body: _results == null
          ? const EmptyState(icon: Icons.search, text: 'Busca por título en romaji o inglés.')
          : FutureBuilder(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return EmptyState(icon: Icons.cloud_off, text: 'No se pudo buscar: ${describeError(snapshot.error!)}');
                }
                final found = snapshot.data!;
                if (found.isEmpty) return const EmptyState(icon: Icons.search_off, text: 'Sin resultados.');
                return Column(
                  children: [
                    ActiveFiltersBar(controller: _filter),
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: _filter,
                        builder: (context, filter, _) {
                          final rows = filter.apply(found, anime: (a) => a);
                          if (rows.isEmpty) return NoFilterResults(controller: _filter);
                          return ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, i) => AnimeTile(
                              anime: rows[i],
                              subtitle: AnimeFacts(anime: rows[i]),
                              trailing: ListStatusButton.watch(anime: rows[i]),
                              onTap: () => AnimeDetailScreen.open(context, rows[i].id),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
