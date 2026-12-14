import 'dart:async';

import 'package:flutter/material.dart';

import 'app/app_services.dart';
import 'app/theme.dart';
import 'features/announcements/presentation/announcements_screen.dart';
import 'features/details/presentation/anime_detail_screen.dart';
import 'features/list/presentation/my_list_screen.dart';
import 'features/seasons/presentation/seasons_screen.dart';
import 'features/settings/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create();
  runApp(AstreaApp(services: services));
}

class AstreaApp extends StatelessWidget {
  const AstreaApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: ValueListenableBuilder(
        valueListenable: services.themeMode,
        builder: (context, themeMode, _) => MaterialApp(
          title: 'Astrea AnimeList',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          home: const HomeShell(),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _announcementsTab = 2;

  int _index = 0;
  late final AppLifecycleListener _lifecycle;

  late final AppServices _services;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    // La app se abrió tocando una notificación.
    if (_services.openAnnouncements.take()) _index = _announcementsTab;
    if (_services.openAnime.isPending) WidgetsBinding.instance.addPostFrameCallback((_) => _onOpenAnime());
    _services.openAnnouncements.addListener(_onOpenAnnouncements);
    _services.openAnime.addListener(_onOpenAnime);
    unawaited(_services.refreshInBackground());
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_services.refreshInBackground()),
      onHide: () => unawaited(_services.refreshEpisodeAlerts()),
    );
  }

  @override
  void dispose() {
    _services.openAnnouncements.removeListener(_onOpenAnnouncements);
    _services.openAnime.removeListener(_onOpenAnime);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onOpenAnime() {
    final animeId = _services.openAnime.take();
    if (animeId == null || !mounted) return;
    final navigator = Navigator.of(context)..popUntil((route) => route.isFirst);
    unawaited(AnimeDetailScreen.push(navigator, animeId));
  }

  void _onOpenAnnouncements() {
    if (!_services.openAnnouncements.take()) return;
    // Por si estaba en una ficha u otra pantalla encima de las pestañas.
    Navigator.of(context).popUntil((route) => route.isFirst);
    _select(_announcementsTab);
  }

  void _select(int index) {
    // Al salir de Avisos, lo que se vio deja de marcarse como nuevo.
    if (_index == _announcementsTab && index != _announcementsTab) {
      unawaited(AppScope.of(context).db.markAnnouncementsSeen());
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final db = AppScope.of(context).db;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [MyListScreen(), SeasonsScreen(), AnnouncementsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: StreamBuilder(
        stream: db.watchUnseenAnnouncements(),
        builder: (context, snapshot) {
          final unseen = snapshot.data ?? 0;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.bookmarks_outlined),
                selectedIcon: Icon(Icons.bookmarks),
                label: 'Mi lista',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Temporadas',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unseen > 0,
                  label: Text('$unseen'),
                  child: const Icon(Icons.campaign_outlined),
                ),
                selectedIcon: const Icon(Icons.campaign),
                label: 'Avisos',
              ),
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Ajustes',
              ),
            ],
          );
        },
      ),
    );
  }
}
