import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/mal/mal_models.dart';

/// Abre una hoja para saltar directo a cualquier temporada.
Future<AnimeSeason?> showSeasonPicker(BuildContext context, {required AnimeSeason initial, DateTime? now}) =>
    showModalBottomSheet<AnimeSeason>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SeasonPicker(initial: initial, now: now ?? DateTime.now()),
    );

class SeasonPicker extends StatefulWidget {
  const SeasonPicker({super.key, required this.initial, required this.now});

  static const firstYear = 1960;

  final AnimeSeason initial;
  final DateTime now;

  @override
  State<SeasonPicker> createState() => _SeasonPickerState();
}

class _SeasonPickerState extends State<SeasonPicker> {
  static const _columns = 4;
  static const _rowHeight = 48.0;

  late Season _season = widget.initial.season;
  late int _year = widget.initial.year;

  // Del más reciente al más antiguo; se incluyen 2 años a futuro para anuncios.
  late final int _lastYear = max(widget.now.year + 2, widget.initial.year);
  late final List<int> _years = [for (var y = _lastYear; y >= SeasonPicker.firstYear; y--) y];

  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: max(0, ((_lastYear - _year) ~/ _columns - 1) * _rowHeight),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Accent.of(context, _season.seed);
    final current = AnimeSeason.of(widget.now);
    final selected = AnimeSeason(_year, _season);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ir a temporada',
                    style: theme.textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.pop(context, current),
                  icon: const Icon(Icons.today),
                  label: const Text('Actual'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final season in Season.values)
                  AccentChoiceChip(
                    label: season.label,
                    icon: season.icon,
                    seed: season.seed,
                    selected: _season == season,
                    onSelected: (_) => setState(() => _season = season),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: _rowHeight * 5,
              child: GridView.builder(
                controller: _scroll,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _columns,
                  mainAxisExtent: _rowHeight,
                ),
                itemCount: _years.length,
                itemBuilder: (context, i) {
                  final year = _years[i];
                  final isSelected = year == _year;
                  return Padding(
                    padding: const EdgeInsets.all(4),
                    child: Material(
                      color: isSelected ? accent.container : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: year == widget.now.year && !isSelected
                            ? BorderSide(color: accent.color)
                            : BorderSide.none,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => _year = year),
                        child: Center(
                          child: Text(
                            '$year',
                            style: TextStyle(
                              color: isSelected ? accent.onContainer : null,
                              fontWeight: isSelected ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: accent.color,
                foregroundColor: accent.onColor,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.pop(context, selected),
              icon: Icon(_season.icon),
              label: Text('Ver ${selected.label}', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
