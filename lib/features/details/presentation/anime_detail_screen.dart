import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_labels.dart';
import '../../../core/mal/mal_models.dart';
import '../../list/presentation/edit_entry_sheet.dart';
import '../streaming_links.dart';

/// Ficha de un anime: de qué trata, géneros, emisión, animes relacionados y
/// tu progreso si está en tu lista.
class AnimeDetailScreen extends StatefulWidget {
  const AnimeDetailScreen({super.key, required this.animeId});

  final int animeId;

  static Future<void> open(BuildContext context, int animeId) => push(Navigator.of(context), animeId);

  static Future<void> push(NavigatorState navigator, int animeId) =>
      navigator.push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(animeId: animeId)));

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  MalAnimeDetails? _details;
  bool _loading = false;
  Object? _error;
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Muestra lo guardado al instante y lo actualiza desde MAL si es antiguo.
  Future<void> _load({bool force = false}) async {
    final service = AppScope.of(context).details;
    final cached = await service.cached(widget.animeId);
    if (!mounted) return;
    if (cached != null) setState(() => _details = cached.details);
    if (!service.canFetch || (!force && cached != null && !service.isStale(cached))) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final details = await service.fetch(widget.animeId);
      if (mounted) setState(() => _details = details);
    } catch (e) {
      if (!mounted) return;
      if (_details == null) {
        setState(() => _error = e);
      } else {
        showMessage(context, 'No se pudo actualizar la ficha: ${describeError(e)}');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _onScroll(ScrollUpdateNotification notification) {
    final show = notification.metrics.pixels > 140;
    if (show != _showTitle) setState(() => _showTitle = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return QueryBuilder(
      query: widget.animeId,
      watch: () => services.details.watchAnime(widget.animeId),
      builder: (context, snapshot) {
        final anime = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: AnimatedOpacity(
              opacity: _showTitle ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: Text(anime?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            actions: [
              if (anime != null) _CopyTitleButton(titles: [anime.title, ?anime.englishTitle, ?_details?.japaneseTitle]),
              IconButton(
                tooltip: 'Abrir en MyAnimeList',
                icon: const Icon(Icons.open_in_new),
                onPressed: () => openLink(Uri.parse('https://myanimelist.net/anime/${widget.animeId}')),
              ),
            ],
            bottom: _loading && anime != null
                ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
                : null,
          ),
          body: anime == null
              ? _missing(snapshot.connectionState == ConnectionState.waiting)
              : NotificationListener<ScrollUpdateNotification>(
                  onNotification: _onScroll,
                  child: RefreshIndicator(
                    onRefresh: () => _load(force: true),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 32),
                      children: [
                        _Header(anime: anime, details: _details),
                        if (_details?.genres case final genres? when genres.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                            child: _Genres(genres: genres),
                          ),
                        ?_continuity(),
                        ?_synopsis(),
                        _Section(key: const ValueKey('watch'), title: 'Dónde verlo', child: _WhereToWatch(anime: anime)),
                        _Section(key: const ValueKey('list'), title: 'Mi lista', child: _MyListSection(anime: anime)),
                        ..._moreSections(anime),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  /// El anime todavía no está en la base local (por ejemplo, un relacionado).
  Widget _missing(bool waiting) {
    final services = AppScope.of(context);
    if (waiting || _loading || (_error == null && services.details.canFetch)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!services.details.canFetch) {
      return const EmptyState(
        icon: Icons.key_off_outlined,
        text: 'Falta configurar el Client ID de MyAnimeList para ver esta ficha.\nRevisa la pestaña Ajustes.',
      );
    }
    return EmptyState(
      icon: Icons.cloud_off,
      text: 'No se pudo cargar la ficha: ${describeError(_error!)}',
      action: FilledButton.tonal(onPressed: _load, child: const Text('Reintentar')),
    );
  }

  /// Si es secuela o precuela de otro anime. Va arriba para saber de entrada
  /// si conviene ver otro antes.
  Widget? _continuity() {
    final related = [
      for (final type in continuityLabels.keys)
        for (final r in _details?.related ?? const <RelatedAnime>[])
          if (r.relationType == type) r,
    ];
    if (related.isEmpty) return null;

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final r in related)
              ListTile(
                leading: Cover(url: r.imageUrl, width: 32),
                title: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${continuityLabels[r.relationType]} ',
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      TextSpan(text: r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => AnimeDetailScreen.open(context, r.id),
              ),
          ],
        ),
      ),
    );
  }

  /// De qué trata. Mientras no hay ficha, explica por qué falta.
  Widget? _synopsis() {
    final details = _details;
    if (details == null) {
      if (_loading) return null;
      return _Section(
        title: 'Sinopsis',
        child: Text(
          AppScope.of(context).details.canFetch
              ? 'La sinopsis, los géneros y los relacionados se descargan con conexión a internet. '
                    'Desliza hacia abajo para reintentar.'
              : 'Configura el Client ID de MyAnimeList en Ajustes para ver la sinopsis y los géneros.',
        ),
      );
    }
    final synopsis = details.synopsis;
    if (synopsis == null) return null;
    return _Section(
      title: 'Sinopsis',
      action: TextButton.icon(
        onPressed: () => openLink(
          Uri.https('translate.google.com', '/', {'sl': 'en', 'tl': 'es', 'op': 'translate', 'text': synopsis}),
        ),
        icon: const Icon(Icons.translate, size: 18),
        label: const Text('Traducir'),
      ),
      child: _ExpandableText(synopsis),
    );
  }

  /// Información de emisión y los demás relacionados (necesitan la ficha
  /// completa). La precuela y la secuela ya se muestran arriba.
  List<Widget> _moreSections(AnimeRow anime) {
    final details = _details;
    if (details == null) return const [];

    final related = [
      for (final type in relationLabels.keys)
        for (final r in details.related)
          if (r.relationType == type) r,
    ];

    return [
      _Section(title: 'Información', child: _Info(anime: anime, details: details)),
      if (related.isNotEmpty)
        _Section(
          title: 'Relacionados',
          child: Column(
            children: [
              for (final r in related)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Cover(url: r.imageUrl, width: 36),
                  title: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text(relationLabels[r.relationType]!),
                  onTap: () => AnimeDetailScreen.open(context, r.id),
                ),
            ],
          ),
        ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.anime, required this.details});

  final AnimeRow anime;
  final MalAnimeDetails? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final season = anime.startSeason;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Cover(url: details?.largeImageUrl ?? anime.imageUrl, width: 112),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(anime.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                if (anime.englishTitle case final english?)
                  Text(english, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                if (details?.japaneseTitle case final japanese?)
                  Text(japanese, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (anime.airingStatus case final status?)
                      AccentLabel(label: status.label, seed: status.seed, icon: status.icon),
                    if (season != null)
                      AccentLabel(label: season.label, seed: season.season.seed, icon: season.season.icon),
                  ],
                ),
                if (anime.mean case final mean?) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AnimeFacts.starColor),
                      const SizedBox(width: 4),
                      Text(
                        mean.toStringAsFixed(2),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (details?.rank case final rank?) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '#$rank en MAL',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: muted),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _MyListSection extends StatelessWidget {
  const _MyListSection({required this.anime});

  final AnimeRow anime;

  @override
  Widget build(BuildContext context) {
    return QueryBuilder(
      query: anime.id,
      watch: () => AppScope.of(context).list.watchEntry(anime.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 48);
        final entry = snapshot.data;
        return entry == null ? AddToListChips(animeId: anime.id) : EntryEditor(anime: anime, entry: entry);
      },
    );
  }
}

class _Genres extends StatelessWidget {
  const _Genres({required this.genres});

  final List<String> genres;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final genre in genres)
          Chip(
            label: Text(genreLabel(genre)),
            labelStyle: TextStyle(color: scheme.onSecondaryContainer),
            backgroundColor: scheme.secondaryContainer,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

/// Texto que se muestra recortado a [maxLines] líneas, con "Ver más".
class _ExpandableText extends StatefulWidget {
  const _ExpandableText(this.text);

  static const maxLines = 6;

  final String text;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _ExpandableText.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : _ExpandableText.maxLines,
                overflow: _expanded ? null : TextOverflow.fade,
              ),
            ),
            if (overflows)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(_expanded ? 'Ver menos' : 'Ver más'),
              ),
          ],
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.anime, required this.details});

  final AnimeRow anime;
  final MalAnimeDetails details;

  @override
  Widget build(BuildContext context) {
    final isMovie = anime.mediaType == 'movie' && (anime.numEpisodes ?? 1) == 1;
    final broadcast = anime.airingStatus == AiringStatus.finished ? null : details.broadcast?.toLocal();

    final rows = <(String, String)>[
      if (anime.mediaType case final type?) ('Tipo', mediaTypeLabel(type)),
      if (!isMovie) ('Episodios', anime.numEpisodes?.toString() ?? 'Por confirmar'),
      if (details.episodeDuration case final duration?)
        ('Duración', isMovie ? _formatDuration(duration) : '${_formatDuration(duration)} por episodio'),
      ('Emisión', _airing()),
      if (broadcast != null)
        ('Horario', '${_capitalize(weekdayLabel(broadcast.weekday))}${broadcast.time == null ? '' : ' a las ${broadcast.time}'} (tu hora)'),
      if (details.studios.isNotEmpty) ('Estudio', details.studios.join(', ')),
      if (details.source case final source?) ('Origen', sourceLabel(source)),
      if (details.rating case final rating?) ('Clasificación', ratingLabel(rating)),
      if (details.members case final members?)
        ('Popularidad', '${formatThousands(members)} miembros${details.popularity == null ? '' : ' (#${details.popularity})'}'),
    ];

    final theme = Theme.of(context);
    return Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 116,
                  child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ),
                Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }

  String _airing() {
    final start = anime.startDate;
    final end = details.endDate;
    if (start == null) return 'Por confirmar';
    if (end != null && end != start) return '${formatMalDate(start)} – ${formatMalDate(end)}';
    if (anime.airingStatus == AiringStatus.airing) return 'Desde el ${formatMalDate(start)}';
    return formatMalDate(start);
  }

  static String _formatDuration(Duration d) {
    if (d.inMinutes < 60) return '${d.inMinutes} min';
    final minutes = d.inMinutes % 60;
    return minutes == 0 ? '${d.inHours} h' : '${d.inHours} h $minutes min';
  }

  static String _capitalize(String text) => text[0].toUpperCase() + text.substring(1);
}

/// Copia el título al portapapeles, para buscarlo en otra app. Si hay varios
/// (romaji, inglés, japonés), deja elegir.
class _CopyTitleButton extends StatelessWidget {
  const _CopyTitleButton({required this.titles});

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final unique = titles.toSet().toList();
    return PopupMenuButton<String>(
      tooltip: 'Copiar título',
      icon: const Icon(Icons.content_copy),
      onSelected: (title) => copyTitle(context, title),
      itemBuilder: (context) => [
        for (final title in unique) PopupMenuItem(value: title, child: Text(title)),
      ],
    );
  }
}

Future<void> copyTitle(BuildContext context, String title) async {
  await Clipboard.setData(ClipboardData(text: title));
  if (context.mounted) showMessage(context, 'Copiado: $title');
}

/// Plataformas donde está el anime (según AniList) y búsquedas directas en las
/// más usadas. Los enlaces abren la app de la plataforma si está instalada.
class _WhereToWatch extends StatefulWidget {
  const _WhereToWatch({required this.anime});

  final AnimeRow anime;

  @override
  State<_WhereToWatch> createState() => _WhereToWatchState();
}

class _WhereToWatchState extends State<_WhereToWatch> {
  late final Future<List<StreamingLink>> _links = AppScope.of(context).streaming.forAnime(widget.anime.id);

  /// Crunchyroll y Netflix suelen usar el nombre en inglés.
  String get _searchTitle => widget.anime.englishTitle ?? widget.anime.title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder(
          future: _links,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator());
            }
            final links = snapshot.data ?? const [];
            if (links.isEmpty) {
              return Text(
                snapshot.hasError
                    ? 'No se pudo consultar dónde verlo. Puedes buscarlo directamente:'
                    : 'No hay plataformas registradas para este anime. Puedes buscarlo directamente:',
                style: theme.textTheme.bodyMedium,
              );
            }
            return Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final link in links)
                  ActionChip(
                    avatar: const Icon(Icons.play_circle_outline),
                    label: Text(link.name),
                    onPressed: () => openLink(Uri.parse(link.url)),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ActionChip(
              avatar: const Icon(Icons.search),
              label: const Text('Buscar en Crunchyroll'),
              onPressed: () => openLink(Uri.https('www.crunchyroll.com', '/search', {'q': _searchTitle})),
            ),
            ActionChip(
              avatar: const Icon(Icons.search),
              label: const Text('Buscar en Netflix'),
              onPressed: () => openLink(Uri.https('www.netflix.com', '/search', {'q': _searchTitle})),
            ),
            ActionChip(
              avatar: const Icon(Icons.content_copy),
              label: const Text('Copiar título'),
              onPressed: () => copyTitle(context, _searchTitle),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('Plataformas según AniList. El catálogo de cada una cambia según el país.', style: muted),
      ],
    );
  }
}
