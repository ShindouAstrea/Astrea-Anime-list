import 'package:flutter/material.dart';

import '../core/db/database.dart';
import '../core/mal/mal_api.dart';
import '../core/mal/mal_auth.dart';
import '../core/mal/mal_models.dart';
import 'app_services.dart';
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

/// Fila de anime con portada.
class AnimeTile extends StatelessWidget {
  const AnimeTile({
    super.key,
    required this.anime,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.highlighted = false,
  });

  final AnimeRow anime;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      tileColor: highlighted ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45) : null,
      leading: Cover(url: anime.imageUrl),
      title: Text(anime.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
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

/// Etiqueta de color: fondo suave del tono [seed] con ícono opcional.
class AccentLabel extends StatelessWidget {
  const AccentLabel({super.key, required this.label, required this.seed, this.icon});

  final String label;
  final Color seed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = Accent.of(context, seed);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: accent.container, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: accent.onContainer), const SizedBox(width: 4)],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: accent.onContainer),
          ),
        ],
      ),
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
      if (anime.mediaType case final type?) type.toUpperCase(),
      if (anime.numEpisodes case final episodes?) '$episodes ep',
      if (anime.airingStatus == AiringStatus.notYetAired) anime.startDate ?? 'Sin fecha',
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

/// Botón "Agregar" si el anime no está en tu lista; si está, muestra su estado
/// con el color del estado.
class ListStatusButton extends StatelessWidget {
  const ListStatusButton({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).list;
    return StreamBuilder(
      stream: list.watchEntry(animeId),
      builder: (context, snapshot) {
        final entry = snapshot.data;
        if (entry != null) {
          return AccentLabel(label: entry.status.label, seed: entry.status.seed, icon: entry.status.icon);
        }
        return IconButton.filledTonal(
          tooltip: 'Agregar a Pendientes',
          icon: const Icon(Icons.add),
          onPressed: snapshot.connectionState == ConnectionState.waiting
              ? null
              : () async {
                  await list.addById(animeId);
                  if (context.mounted) showMessage(context, 'Agregado a Pendientes');
                },
        );
      },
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
