import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/db/database.dart';
import '../core/mal/mal_api.dart';
import '../core/mal/mal_auth.dart';
import '../core/mal/mal_labels.dart';
import '../core/mal/mal_models.dart';
import 'theme.dart';

/// "hace 5 min", "hace 3 h", "hace 2 d".
String formatAgo(DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).toUtc().difference(date.toUtc());
  if (diff.inMinutes < 1) return 'recién';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'hace ${diff.inHours} h';
  return 'hace ${diff.inDays} d';
}

String describeError(Object error) => switch (error) {
  MalAuthException(:final message) => message,
  MalApiException(isRateLimited: true) => 'MAL está limitando las peticiones; intenta en unos minutos.',
  MalApiException(statusCode: >= 500) => 'MAL no está respondiendo; intenta más tarde.',
  _ => error.toString(),
};

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Abre un enlace en la app que lo maneje (Crunchyroll, Netflix, MAL…) y, si
/// no hay ninguna instalada que lo acepte, en el navegador.
Future<void> openLink(Uri url) async {
  try {
    if (await launchUrl(url, mode: LaunchMode.externalNonBrowserApplication)) return;
  } on PlatformException {
    // Sigue con el navegador.
  }
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

/// Muestra una consulta de la base local y se actualiza cuando cambia.
///
/// La consulta se crea una sola vez (y de nuevo solo si cambia [query]). Con
/// `StreamBuilder(stream: db.watch…())` cada reconstrucción del padre la
/// reiniciaba y volvía un instante al estado "cargando": durante una
/// sincronización eso hacía parpadear la pantalla.
class QueryBuilder<T> extends StatefulWidget {
  const QueryBuilder({super.key, this.query, required this.watch, required this.builder});

  /// Qué se consulta (por ejemplo, el id del anime). Si cambia, se consulta de nuevo.
  final Object? query;
  final Stream<T> Function() watch;
  final AsyncWidgetBuilder<T> builder;

  @override
  State<QueryBuilder<T>> createState() => _QueryBuilderState<T>();
}

class _QueryBuilderState<T> extends State<QueryBuilder<T>> {
  late Stream<T> _stream = widget.watch();

  @override
  void didUpdateWidget(QueryBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) _stream = widget.watch();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(stream: _stream, builder: widget.builder);
}

/// Fila de anime con portada.
class AnimeTile extends StatelessWidget {
  const AnimeTile({
    super.key,
    required this.anime,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.highlighted = false,
  });

  final AnimeRow anime;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      tileColor: highlighted ? theme.colorScheme.primary.withValues(alpha: 0.12) : null,
      leading: Cover(url: anime.imageUrl),
      title: Text(anime.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class Cover extends StatelessWidget {
  const Cover({super.key, required this.url, this.width = 44});

  final String? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.secondaryContainer,
      child: Icon(Icons.movie_outlined, size: 20, color: scheme.onSecondaryContainer),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: width * 1.42,
        child: url == null
            ? placeholder
            : Image.network(url!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
      ),
    );
  }
}

/// Etiqueta de color: fondo suave del tono [seed] con ícono opcional. Con
/// [onTap] se puede tocar y muestra una flecha para indicarlo.
class AccentLabel extends StatelessWidget {
  const AccentLabel({super.key, required this.label, required this.seed, this.icon, this.onTap});

  final String label;
  final Color seed;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Accent.of(context, seed);
    final radius = BorderRadius.circular(14);
    final content = Padding(
      padding: onTap == null
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
          : const EdgeInsets.fromLTRB(10, 6, 6, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: accent.onContainer), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: accent.onContainer),
            ),
          ),
          if (onTap != null) Icon(Icons.arrow_drop_down, size: 18, color: accent.onContainer),
        ],
      ),
    );
    return Material(
      color: accent.container,
      borderRadius: radius,
      child: onTap == null ? content : InkWell(borderRadius: radius, onTap: onTap, child: content),
    );
  }
}

/// Datos breves de un anime: "TV · 12 ep · ★ 8.50", con la estrella en dorado.
class AnimeFacts extends StatelessWidget {
  const AnimeFacts({super.key, required this.anime});

  static const starColor = Color(0xFFF5B301);

  final AnimeRow anime;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final parts = [
      if (anime.mediaType case final type?) mediaTypeLabel(type),
      if (anime.numEpisodes case final episodes?) '$episodes ep',
      if (anime.airingStatus == AiringStatus.notYetAired)
        switch (anime.startDate) {
          final date? => formatMalDate(date),
          null => 'Sin fecha',
        },
    ];
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: parts.join(' · ')),
          if (anime.mean case final mean?) ...[
            TextSpan(text: parts.isEmpty ? '' : '  '),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.star_rounded, size: 14, color: starColor),
            ),
            TextSpan(text: ' ${mean.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text, this.action, this.seed});

  final IconData icon;
  final String text;
  final Widget? action;

  /// Tono del círculo del ícono; por defecto, el color principal del tema.
  final Color? seed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = seed == null ? null : Accent.of(context, seed!);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: accent?.container ?? scheme.primaryContainer,
              child: Icon(icon, size: 36, color: accent?.onContainer ?? scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
