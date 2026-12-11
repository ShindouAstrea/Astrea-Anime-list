import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/theme.dart';
import '../../../app/widgets.dart';
import '../../../core/db/database.dart';
import '../../../core/mal/mal_models.dart';
import 'edit_entry_sheet.dart';

class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: ListStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mi lista'),
          actions: const [SyncButton()],
          bottom: const _StatusTabBar(),
        ),
        body: TabBarView(children: [for (final status in ListStatus.values) _StatusTab(status: status)]),
      ),
    );
  }
}

/// Pestañas de estado; el indicador toma el color del estado seleccionado.
class _StatusTabBar extends StatelessWidget implements PreferredSizeWidget {
  const _StatusTabBar();

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selected = Accent.of(context, ListStatus.values[controller.index].seed);
        return TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: selected.color,
          labelColor: selected.color,
          tabs: [
            for (final status in ListStatus.values)
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(status.icon, size: 18, color: Accent.of(context, status.seed).color),
                    const SizedBox(width: 6),
                    Text(status.label),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatusTab extends StatelessWidget {
  const _StatusTab({required this.status});

  final ListStatus status;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return StreamBuilder(
      stream: services.list.watch(status),
      builder: (context, snapshot) {
        final items = snapshot.data;
        if (items == null) return const Center(child: CircularProgressIndicator());

        return RefreshIndicator(
          onRefresh: () => SyncButton.syncNow(context),
          child: items.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: EmptyState(
                        icon: status.icon,
                        seed: status.seed,
                        text: 'Nada en "${status.label}".\nAgrega animes desde Temporadas o Avisos.',
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _EntryTile(item: items[i]),
                ),
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.item});

  final ListItem item;

  @override
  Widget build(BuildContext context) {
    final (:anime, :entry) = item;
    final theme = Theme.of(context);
    final accent = Accent.of(context, entry.status.seed);
    final total = anime.numEpisodes;
    final canIncrement = entry.status == ListStatus.watching && (total == null || entry.episodesWatched < total);

    return AnimeTile(
      anime: anime,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Text('${entry.episodesWatched} / ${total ?? '?'} ep', style: theme.textTheme.bodySmall),
              if (entry.score > 0) ...[
                const SizedBox(width: 10),
                const Icon(Icons.star_rounded, size: 14, color: AnimeFacts.starColor),
                Text(' ${entry.score}', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
              if (entry.pendingSync) ...[
                const SizedBox(width: 10),
                Tooltip(
                  message: 'Sin sincronizar',
                  child: Icon(Icons.cloud_upload_outlined, size: 14, color: theme.colorScheme.outline),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total == null || total == 0 ? 0 : entry.episodesWatched / total,
              minHeight: 4,
              color: accent.color,
              backgroundColor: accent.container,
            ),
          ),
        ],
      ),
      trailing: canIncrement
          ? IconButton.filled(
              tooltip: 'Episodio visto',
              style: IconButton.styleFrom(backgroundColor: accent.color, foregroundColor: theme.colorScheme.surface),
              icon: const Text('+1', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => AppScope.of(context).list.incrementEpisode(anime.id),
            )
          : null,
      onTap: () => EditEntrySheet.show(context, anime),
    );
  }
}

/// Botón de sincronización. En modo local indica que no hay cuenta conectada.
class SyncButton extends StatelessWidget {
  const SyncButton({super.key});

  static Future<void> syncNow(BuildContext context) async {
    final services = AppScope.of(context);
    if (!services.isLoggedIn) {
      showMessage(context, 'Modo local: conecta tu cuenta de MAL en la pestaña Cuenta para sincronizar.');
      return;
    }
    try {
      final result = await services.sync!.sync();
      if (context.mounted && (result.pulled > 0 || result.pushed > 0 || result.removed > 0)) {
        showMessage(context, 'Sincronizado: ${result.pulled} bajados, ${result.pushed} enviados');
      }
    } catch (e) {
      if (context.mounted) showMessage(context, 'No se pudo sincronizar: ${describeError(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final auth = services.auth;
    if (auth == null) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: Listenable.merge([auth, services.sync]),
      builder: (context, _) {
        if (!auth.isLoggedIn) {
          return IconButton(
            tooltip: 'Modo local',
            icon: const Icon(Icons.cloud_off_outlined),
            onPressed: () => syncNow(context),
          );
        }
        if (services.sync!.isSyncing) {
          return const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        return IconButton(
          tooltip: 'Sincronizar con MAL',
          icon: const Icon(Icons.sync),
          onPressed: () => syncNow(context),
        );
      },
    );
  }
}
