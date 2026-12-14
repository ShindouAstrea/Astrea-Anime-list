import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import 'edit_entry_sheet.dart';

/// Botón "Agregar" si el anime no está en tu lista. Si está, muestra su
/// estado con el color del estado; al tocarlo se edita sin salir de la vista.
class ListStatusButton extends StatelessWidget {
  /// Para listados cuya consulta ya trae la entrada de tu lista ([entry] es
  /// null si no está): se actualiza junto con el listado.
  const ListStatusButton({super.key, required this.anime, required this.entry, this.compact = false})
    : _watch = false;

  /// Consulta por su cuenta si está en tu lista (resultados de búsqueda).
  const ListStatusButton.watch({super.key, required this.anime}) : entry = null, compact = false, _watch = true;

  final AnimeRow anime;
  final ListEntry? entry;

  /// Para la esquina de un póster: el estado se muestra solo con su ícono y
  /// su color (el nombre queda en la descripción emergente).
  final bool compact;
  final bool _watch;

  @override
  Widget build(BuildContext context) {
    if (!_watch) return _button(context, entry);
    return QueryBuilder(
      query: anime.id,
      watch: () => AppScope.of(context).list.watchEntry(anime.id),
      builder: (context, snapshot) {
        final button = _button(context, snapshot.data);
        // Mientras se consulta, ocupa su lugar sin verse (sin cambiar de color).
        return snapshot.connectionState == ConnectionState.waiting
            ? Visibility.maintain(visible: false, child: button)
            : button;
      },
    );
  }

  Widget _button(BuildContext context, ListEntry? entry) {
    if (compact) {
      if (entry == null) {
        final scheme = Theme.of(context).colorScheme;
        return _CompactButton(
          tooltip: 'Agregar a Pendientes',
          icon: Icons.add,
          color: scheme.secondaryContainer,
          iconColor: scheme.onSecondaryContainer,
          onTap: () => _add(context),
        );
      }
      final accent = Accent.of(context, entry.status.seed);
      return _CompactButton(
        tooltip: '${entry.status.label}: editar en tu lista',
        icon: entry.status.icon,
        color: accent.container,
        iconColor: accent.onContainer,
        onTap: () => EditEntrySheet.show(context, anime),
      );
    }
    if (entry != null) {
      return Tooltip(
        message: 'Editar en tu lista',
        child: AccentLabel(
          label: entry.status.label,
          seed: entry.status.seed,
          icon: entry.status.icon,
          onTap: () => EditEntrySheet.show(context, anime),
        ),
      );
    }
    return IconButton.filledTonal(
      tooltip: 'Agregar a Pendientes',
      icon: const Icon(Icons.add),
      onPressed: () => _add(context),
    );
  }

  Future<void> _add(BuildContext context) async {
    await AppScope.of(context).list.addById(anime.id);
    if (context.mounted) showMessage(context, 'Agregado a Pendientes');
  }
}

/// Botón redondo y chico, para la esquina de un póster.
class _CompactButton extends StatelessWidget {
  const _CompactButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 1,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(7), child: Icon(icon, size: 18, color: iconColor)),
        ),
      ),
    );
  }
}
