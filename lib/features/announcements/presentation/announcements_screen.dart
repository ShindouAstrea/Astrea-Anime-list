import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../details/presentation/anime_detail_screen.dart';
import '../../list/presentation/list_status_button.dart';
import '../../news/presentation/news_view.dart';
import '../announcement_service.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Avisos'),
          bottom: const TabBar(tabs: [Tab(text: 'Detectados'), Tab(text: 'Noticias')]),
        ),
        body: const TabBarView(children: [_DetectedTab(), NewsView()]),
      ),
    );
  }
}

class _DetectedTab extends StatelessWidget {
  const _DetectedTab();

  Future<void> _refresh(BuildContext context) async {
    final service = AppScope.of(context).announcements;
    if (service == null) return;
    try {
      final result = await service.refresh(force: true);
      if (!context.mounted) return;
      showMessage(
        context,
        result.baseline
            ? 'Listo: se registraron ${result.checked} animes. Desde ahora verás aquí lo nuevo.'
            : result.total == 0
            ? 'Sin novedades en ${result.checked} animes revisados.'
            : '${result.total} avisos nuevos',
      );
    } catch (e) {
      if (context.mounted) showMessage(context, 'No se pudo revisar: ${describeError(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    if (services.announcements == null) {
      return const EmptyState(
        icon: Icons.key_off_outlined,
        text: 'Falta configurar el Client ID de MyAnimeList para detectar anuncios.\nRevisa la pestaña Ajustes.',
      );
    }

    return QueryBuilder(
      watch: services.db.watchAnnouncements,
      builder: (context, snapshot) {
        final items = snapshot.data;
        if (items == null) return const Center(child: CircularProgressIndicator());

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _LastCheck(db: services.db),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EmptyState(
                    icon: Icons.notifications_none,
                    seed: AnnouncementKind.newAnime.seed,
                    text:
                        'Aún no hay avisos.\nLa app compara el catálogo de MAL con la revisión anterior: '
                        'la primera vez solo registra lo que ya está anunciado y desde ahí te avisa de lo nuevo.\n\n'
                        'Desliza hacia abajo para revisar ahora.',
                  ),
                )
              else
                for (final item in items) _AnnouncementTile(item: item),
            ],
          ),
        );
      },
    );
  }
}

class _LastCheck extends StatelessWidget {
  const _LastCheck({required this.db});

  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    return QueryBuilder(
      query: db,
      watch: () => db.watchValue(AnnouncementService.lastRefreshKey),
      builder: (context, snapshot) {
        final last = DateTime.tryParse(snapshot.data ?? '');
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            last == null ? 'Todavía no se ha revisado el catálogo.' : 'Última revisión: ${formatAgo(last)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
    );
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({required this.item});

  final AnnouncementItem item;

  @override
  Widget build(BuildContext context) {
    final (:announcement, :anime, :related, :entry) = item;
    final theme = Theme.of(context);

    return AnimeTile(
      anime: anime,
      highlighted: !announcement.seen,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AccentLabel(label: announcement.kind.label, seed: announcement.kind.seed, icon: announcement.kind.icon),
              Text(announcement.detail, style: theme.textTheme.labelMedium),
            ],
          ),
          if (related != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('Continuación de ${related.title}', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          const SizedBox(height: 2),
          AnimeFacts(anime: anime),
          Text(formatAgo(announcement.createdAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        ],
      ),
      trailing: ListStatusButton(anime: anime, entry: entry),
      onTap: () => AnimeDetailScreen.open(context, anime.id),
    );
  }
}
