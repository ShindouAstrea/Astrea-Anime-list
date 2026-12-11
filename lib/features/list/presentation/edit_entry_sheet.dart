import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_models.dart';

/// Hoja para editar un anime de tu lista. Cada cambio se guarda al instante.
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
    final list = AppScope.of(context).list;
    final total = anime.numEpisodes;

    return StreamBuilder(
      stream: list.watchEntry(anime.id),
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
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final status in ListStatus.values)
                      ChoiceChip(
                        avatar: Icon(status.icon, color: Accent.of(context, status.seed).color),
                        label: Text(status.label),
                        selected: entry.status == status,
                        showCheckmark: false,
                        selectedColor: Accent.of(context, status.seed).container,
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
                          color: Accent.of(context, entry.status.seed).color,
                          backgroundColor: Accent.of(context, entry.status.seed).container,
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
                    Icon(
                      entry.score == 0 ? Icons.star_outline_rounded : Icons.star_rounded,
                      color: AnimeFacts.starColor,
                    ),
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
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('¿Quitar de la lista?'),
                        content: Text('"${anime.title}" se quitará de tu lista${AppScope.of(context).isLoggedIn ? ' y de MyAnimeList' : ''}.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Quitar')),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await list.remove(anime.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
