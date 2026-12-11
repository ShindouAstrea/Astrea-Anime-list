import 'package:flutter/material.dart';

import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_labels.dart';
import '../anime_filter.dart';

/// Géneros y tipos que se pueden elegir: los que aparecen en la lista actual.
typedef FilterOptions = ({Set<String> genres, Set<String> mediaTypes});

FilterOptions filterOptionsOf(Iterable<AnimeRow> animes) => (
  genres: {for (final anime in animes) ...anime.genres},
  mediaTypes: {for (final anime in animes) ?anime.mediaType},
);

/// Botón "Ordenar y filtrar" de la barra superior. Muestra un punto si hay
/// algo distinto de lo predeterminado.
class FilterButton extends StatelessWidget {
  const FilterButton({super.key, required this.controller, required this.options});

  final AnimeFilterController controller;
  final Future<FilterOptions> Function() options;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => IconButton(
        tooltip: 'Ordenar y filtrar',
        icon: Badge(smallSize: 8, isLabelVisible: controller.isCustomized, child: const Icon(Icons.tune)),
        onPressed: () async {
          final available = await options();
          if (context.mounted) await showFilterSheet(context, controller, available);
        },
      ),
    );
  }
}

Future<void> showFilterSheet(BuildContext context, AnimeFilterController controller, FilterOptions options) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(controller: controller, options: options),
    );

/// Los cambios se aplican al instante: la lista de atrás se actualiza mientras
/// se eligen.
class _FilterSheet extends StatelessWidget {
  const _FilterSheet({required this.controller, required this.options});

  final AnimeFilterController controller;
  final FilterOptions options;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, filter, _) {
          // Lo ya elegido sigue visible aunque no esté en esta lista.
          final genres = {...options.genres, ...filter.genres}.toList()
            ..sort((a, b) => genreLabel(a).compareTo(genreLabel(b)));
          final types = {...options.mediaTypes, ...filter.mediaTypes}.toList()
            ..sort((a, b) => mediaTypeLabel(a).compareTo(mediaTypeLabel(b)));

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
                  child: Row(
                    children: [
                      Expanded(child: Text('Ordenar y filtrar', style: theme.textTheme.titleLarge)),
                      TextButton(onPressed: controller.isCustomized ? controller.reset : null, child: const Text('Limpiar')),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Label('Ordenar por'),
                        _Chips([
                          for (final sort in controller.sorts)
                            ChoiceChip(
                              label: Text(sort.label),
                              selected: filter.sort == sort,
                              onSelected: (_) => controller.update(filter.copyWith(sort: sort)),
                            ),
                        ]),
                        const _Label('Nota MAL mínima'),
                        _Chips([
                          ChoiceChip(
                            label: const Text('Cualquiera'),
                            selected: filter.minScore == null,
                            onSelected: (_) => controller.update(filter.copyWith(minScore: () => null)),
                          ),
                          for (final score in AnimeFilter.minScoreOptions)
                            ChoiceChip(
                              avatar: const Icon(Icons.star_rounded, color: AnimeFacts.starColor),
                              label: Text('$score+'),
                              selected: filter.minScore == score,
                              onSelected: (_) => controller.update(filter.copyWith(minScore: () => score)),
                            ),
                        ]),
                        if (types.length > 1) ...[
                          const _Label('Tipo'),
                          _Chips([
                            for (final type in types)
                              FilterChip(
                                label: Text(mediaTypeLabel(type)),
                                selected: filter.mediaTypes.contains(type),
                                onSelected: (on) => controller.update(
                                  filter.copyWith(mediaTypes: _toggle(filter.mediaTypes, type, on)),
                                ),
                              ),
                          ]),
                        ],
                        if (genres.isNotEmpty) ...[
                          const _Label('Géneros', hint: 'Si eliges varios, deben tenerlos todos.'),
                          _Chips([
                            for (final genre in genres)
                              FilterChip(
                                label: Text(genreLabel(genre)),
                                selected: filter.genres.contains(genre),
                                onSelected: (on) =>
                                    controller.update(filter.copyWith(genres: _toggle(filter.genres, genre, on))),
                              ),
                          ]),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Listo')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Set<String> _toggle(Set<String> values, String value, bool on) =>
      on ? {...values, value} : ({...values}..remove(value));
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
          children: [
            if (hint != null)
              TextSpan(
                text: '  $hint',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 4, children: children);
}

/// Franja bajo la barra superior con lo que se está aplicando; cada chip se
/// puede quitar por separado.
class ActiveFiltersBar extends StatelessWidget {
  const ActiveFiltersBar({super.key, required this.controller});

  final AnimeFilterController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, filter, _) {
        if (!controller.isCustomized) return const SizedBox.shrink();
        void set(AnimeFilter changed) => controller.update(changed);
        return SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              // Al principio, para que siempre se vea aunque haya muchos filtros.
              TextButton.icon(
                onPressed: controller.reset,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                label: const Text('Limpiar'),
              ),
              if (filter.sort != controller.defaultSort)
                _ActiveChip(
                  icon: Icons.sort,
                  label: filter.sort.label,
                  onDeleted: () => set(filter.copyWith(sort: controller.defaultSort)),
                ),
              if (filter.minScore case final score?)
                _ActiveChip(
                  icon: Icons.star_rounded,
                  label: 'Nota $score+',
                  onDeleted: () => set(filter.copyWith(minScore: () => null)),
                ),
              for (final type in filter.mediaTypes)
                _ActiveChip(
                  label: mediaTypeLabel(type),
                  onDeleted: () => set(filter.copyWith(mediaTypes: {...filter.mediaTypes}..remove(type))),
                ),
              for (final genre in filter.genres)
                _ActiveChip(
                  label: genreLabel(genre),
                  onDeleted: () => set(filter.copyWith(genres: {...filter.genres}..remove(genre))),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onDeleted, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: InputChip(
      avatar: icon == null ? null : Icon(icon, size: 18),
      label: Text(label),
      onDeleted: onDeleted,
      deleteButtonTooltipMessage: 'Quitar',
      visualDensity: VisualDensity.compact,
    ),
  );
}

/// Cuando los filtros dejan la lista vacía.
class NoFilterResults extends StatelessWidget {
  const NoFilterResults({super.key, required this.controller});

  final AnimeFilterController controller;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.filter_alt_off_outlined,
    text: 'Ningún anime coincide con los filtros.',
    action: TextButton(
      onPressed: () => controller.update(controller.value.withoutFilters()),
      child: const Text('Quitar filtros'),
    ),
  );
}
