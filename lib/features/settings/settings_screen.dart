import 'package:flutter/material.dart';

import '../../app/app_services.dart';
import '../../app/config.dart';
import '../../app/widgets.dart';
import '../list/list_sync_service.dart';
import '../notifications/announcement_notifications.dart';

/// Ajustes: apariencia, notificaciones y conexión con MyAnimeList.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final auth = services.auth;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const _SectionHeader('Apariencia'),
          const _ThemeModeSelector(),
          const SizedBox(height: 8),
          const Divider(),
          if (services.episodeAlerts.isSupported) ...[
            const _SectionHeader('Notificaciones de episodios'),
            const _EpisodeAlertsSwitches(),
            const Divider(),
          ],
          if (services.notifications.isSupported) ...[
            const _SectionHeader('Notificaciones de avisos'),
            const _NotificationsSelector(),
            const Divider(),
          ],
          const _SectionHeader('Cuenta de MyAnimeList'),
          if (auth == null)
            const _MissingClientId()
          else
            ListenableBuilder(
              listenable: auth,
              builder: (context, _) => auth.isLoggedIn ? const _Connected() : const _LocalMode(),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).themeMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, mode, _) => SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistema')),
            ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Claro')),
            ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Oscuro')),
          ],
          selected: {mode},
          onSelectionChanged: (selection) => controller.select(selection.single),
        ),
      ),
    );
  }
}

class _NotificationsSelector extends StatelessWidget {
  const _NotificationsSelector();

  @override
  Widget build(BuildContext context) {
    final notifications = AppScope.of(context).notifications;
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: notifications,
      builder: (context, mode, _) => RadioGroup<NotificationMode>(
        groupValue: mode,
        onChanged: (selected) async {
          if (selected == null || selected == mode) return;
          final allowed = await notifications.select(selected);
          if (!allowed && context.mounted) {
            showMessage(context, 'Sin permiso para notificar. Actívalo en los ajustes de Android para esta app.');
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final option in NotificationMode.values)
              RadioListTile(value: option, title: Text(option.label), subtitle: Text(option.description)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Se revisa unas veces al día, solo con internet y aunque la app esté cerrada. '
                'Android puede atrasarla para ahorrar batería.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeAlertsSwitches extends StatelessWidget {
  const _EpisodeAlertsSwitches();

  static Future<void> _change(BuildContext context, Future<bool> Function() change) async {
    if (!await change() && context.mounted) {
      showMessage(context, 'Sin permiso para notificar. Actívalo en los ajustes de Android para esta app.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = AppScope.of(context).episodeAlerts;
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: alerts,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.play_circle_outline),
            title: const Text('Episodios nuevos'),
            subtitle: const Text('De los animes que estás viendo, a la hora en que se emiten en Japón.'),
            value: alerts.episodes,
            onChanged: (enabled) => _change(context, () => alerts.setEpisodes(enabled)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.done_all),
            title: const Text('Animes terminados'),
            subtitle: const Text(
              'Cuando termina de emitirse un anime que tienes en Pendiente: ya puedes verlo completo.',
            ),
            value: alerts.finished,
            onChanged: (enabled) => _change(context, () => alerts.setFinished(enabled)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Horarios según AniList. En Crunchyroll y otras plataformas el episodio suele aparecer '
              'poco después de emitirse en Japón.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalMode extends StatefulWidget {
  const _LocalMode();

  @override
  State<_LocalMode> createState() => _LocalModeState();
}

class _LocalModeState extends State<_LocalMode> {
  bool _connecting = false;

  Future<void> _connect() async {
    final services = AppScope.of(context);
    setState(() => _connecting = true);
    try {
      await services.auth!.login();
      // La primera sincronización combina tu lista local con la de MAL.
      final result = await services.sync!.sync(full: true);
      if (mounted) {
        showMessage(context, 'Cuenta conectada: ${result.pulled} animes bajados, ${result.pushed} enviados.');
      }
    } catch (e) {
      if (mounted) showMessage(context, describeError(e));
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card.filled(
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.phone_android, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 12),
                  Text(
                    'Modo local',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Tu lista se guarda solo en este teléfono.\n\n'
                'Si conectas tu cuenta de MyAnimeList, tu lista local se combina con la de MAL '
                'y desde ahí se mantienen sincronizadas. Si un anime cambió en los dos lados, '
                'gana el cambio más reciente.',
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _connecting ? null : _connect,
                icon: _connecting
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.link),
                label: const Text('Conectar con MyAnimeList'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Connected extends StatefulWidget {
  const _Connected();

  @override
  State<_Connected> createState() => _ConnectedState();
}

class _ConnectedState extends State<_Connected> {
  late final Future<String> _userName = AppScope.of(context).api!.myUserName();

  Future<void> _sync({required bool full}) async {
    try {
      final result = await AppScope.of(context).sync!.sync(full: full);
      if (mounted) {
        showMessage(
          context,
          'Sincronizado: ${result.pulled} bajados, ${result.pushed} enviados'
          '${result.removed > 0 ? ', ${result.removed} quitados' : ''}.',
        );
      }
    } catch (e) {
      if (mounted) showMessage(context, 'No se pudo sincronizar: ${describeError(e)}');
    }
  }

  Future<void> _logout() async {
    final services = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Desconectar la cuenta?'),
        content: const Text(
          'Tu lista seguirá en el teléfono (modo local). Los cambios que hagas se enviarán a MAL '
          'si vuelves a conectar la cuenta.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Desconectar')),
        ],
      ),
    );
    if (confirmed == true) await services.auth!.logout();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final sync = services.sync!;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        FutureBuilder(
          future: _userName,
          builder: (context, snapshot) => ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.person, color: scheme.onPrimaryContainer),
            ),
            title: Text(snapshot.data ?? 'Cuenta de MyAnimeList'),
            subtitle: Row(
              children: [
                Icon(Icons.check_circle, size: 14, color: scheme.primary),
                const SizedBox(width: 4),
                const Text('Conectada'),
              ],
            ),
          ),
        ),
        StreamBuilder(
          stream: services.db.watchValue(ListSyncService.lastSyncKey),
          builder: (context, snapshot) {
            final last = DateTime.tryParse(snapshot.data ?? '');
            return ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Última sincronización'),
              subtitle: Text(last == null ? 'Nunca' : formatAgo(last)),
            );
          },
        ),
        ListenableBuilder(
          listenable: sync,
          builder: (context, _) => Column(
            children: [
              ListTile(
                leading: const Icon(Icons.sync),
                title: const Text('Sincronizar ahora'),
                subtitle: const Text('Envía tus cambios y trae lo modificado en MAL.'),
                enabled: !sync.isSyncing,
                onTap: () => _sync(full: false),
                trailing: sync.isSyncing
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : null,
              ),
              ListTile(
                leading: const Icon(Icons.cloud_sync_outlined),
                title: const Text('Sincronización completa'),
                subtitle: const Text('Revisa la lista entera, incluido lo que quitaste desde la web de MAL.'),
                enabled: !sync.isSyncing,
                onTap: () => _sync(full: true),
              ),
            ],
          ),
        ),
        ListTile(
          leading: Icon(Icons.logout, color: scheme.error),
          title: Text('Desconectar cuenta', style: TextStyle(color: scheme.error)),
          onTap: _logout,
        ),
      ],
    );
  }
}

class _MissingClientId extends StatelessWidget {
  const _MissingClientId();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card.filled(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.key_off_outlined, color: scheme.onErrorContainer),
                  const SizedBox(width: 12),
                  Text(
                    'Falta el Client ID de MAL',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onErrorContainer),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '1. En un navegador (no en la app de MAL), inicia sesión y entra a '
                'myanimelist.net/apiconfig. Pulsa "Create ID" y elige el tipo "android".\n'
                '2. En "App Redirect URL" pon: ${AppConfig.malRedirectUri}\n'
                '3. Copia config.example.json como config.json y pega tu Client ID.\n'
                '4. Ejecuta: flutter run --dart-define-from-file=config.json',
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
