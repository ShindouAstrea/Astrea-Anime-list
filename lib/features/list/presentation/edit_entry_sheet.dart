import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_models.dart';
import '../../details/presentation/anime_detail_screen.dart';

/// Hoja para editar rápido un anime de tu lista. Cada cambio se guarda al instante.
class EditEntrySheet extends StatelessWidget {
  const EditEntrySheet({super.key, required this.anime});

  final AnimeRow anime;

  static Future<void> show(BuildContext context, AnimeRow anime) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => EditEntrySheet(anime: anime),
  );

  @override
  Widget build(BuildContext context) {
    return QueryBuilder(
      query: anime.id,
      watch: () => AppScope.of(context).list.watchEntry(anime.id),
      builder: (context, snapshot) {
        final entry = snapshot.data;
        if (entry == null) return const SizedBox(height: 200);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Cover(url: anime.imageUrl, width: 56),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(anime.title, style: Theme.of(context).textTheme.titleMedium),
                          if (anime.englishTitle case final english?) Text(english),
                          AnimeFacts(anime: anime),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Ver ficha',
                      icon: const Icon(Icons.info_outline),
                      onPressed: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        AnimeDetailScreen.push(navigator, anime.id);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                EntryEditor(anime: anime, entry: entry, onRemoved: () => Navigator.pop(context)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Estado, episodios y nota de un anime que está en tu lista.
class EntryEditor extends StatelessWidget {
  const EntryEditor({super.key, required this.anime, required this.entry, this.onRemoved});

  final AnimeRow anime;
  final ListEntry entry;

  /// Después de quitarlo de la lista. Si es null, se avisa con un mensaje.
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).list;
    final total = anime.numEpisodes;
    final accent = Accent.of(context, entry.status.seed);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final status in ListStatus.values)
              AccentChoiceChip(
                label: status.label,
                icon: status.icon,
                seed: status.seed,
                selected: entry.status == status,
                onSelected: (_) => list.update(anime.id, status: status),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('Episodios'),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: total == null ? null : entry.episodesWatched / total,
                  minHeight: 6,
                  color: accent.color,
                  backgroundColor: accent.track,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Quitar un episodio',
              onPressed: entry.episodesWatched > 0
                  ? () => list.update(anime.id, episodesWatched: entry.episodesWatched - 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Text('${entry.episodesWatched} / ${total ?? '?'}'),
            IconButton(
              tooltip: 'Sumar un episodio',
              onPressed: total == null || entry.episodesWatched < total
                  ? () => list.update(anime.id, episodesWatched: entry.episodesWatched + 1)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Row(
          children: [
            Icon(entry.score == 0 ? Icons.star_outline_rounded : Icons.star_rounded, color: AnimeFacts.starColor),
            const SizedBox(width: 4),
            Text(entry.score == 0 ? 'Sin nota' : 'Nota: ${entry.score}'),
            Expanded(
              child: Slider(
                activeColor: AnimeFacts.starColor,
                value: entry.score.toDouble(),
                max: 10,
                divisions: 10,
                label: entry.score == 0 ? 'Sin nota' : '${entry.score}',
                onChanged: (value) => list.update(anime.id, score: value.round()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Quitar de la lista'),
          onPressed: () => _remove(context),
        ),
      ],
    );
  }

  Future<void> _remove(BuildContext context) async {
    final services = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Quitar de la lista?'),
        content: Text('"${anime.title}" se quitará de tu lista${services.isLoggedIn ? ' y de MyAnimeList' : ''}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Quitar')),
        ],
      ),
    );
    if (confirmed != true) return;
    await services.list.remove(anime.id);
    if (!context.mounted) return;
    if (onRemoved case final callback?) {
      callback();
    } else {
      showMessage(context, 'Quitado de tu lista');
    }
  }
}

/// Para un anime que no está en tu lista: elegir un estado lo agrega.
class AddToListChips extends StatelessWidget {
  const AddToListChips({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('No está en tu lista. Agrégalo como:', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final status in ListStatus.values)
              AccentChoiceChip(
                label: status.label,
                icon: status.icon,
                seed: status.seed,
                selected: false,
                onSelected: (_) async {
                  await list.addById(animeId, status: status);
                  if (context.mounted) showMessage(context, 'Agregado a tu lista como ${status.label}');
                },
              ),
          ],
        ),
      ],
    );
  }
}
