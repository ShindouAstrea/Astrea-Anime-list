import 'package:flutter/material.dart';

import '../core/db/database.dart';
import '../core/mal/mal_models.dart';
import '../features/news/domain/news_classifier.dart';

/// Tema de la app: Material 3 con la variante "fidelity", que mantiene el azul
/// de la semilla en toda la paleta, y colores propios para estados, temporadas
/// y avisos.
abstract final class AppTheme {
  static const seed = Color(0xFF1F5FD6); // azul "Astrea"

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return ThemeData(
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainer,
        scrolledUnderElevation: 2,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorColor: scheme.primary,
        labelColor: scheme.primary,
      ),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: scheme.surfaceContainerLow),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}

/// Colores derivados de un tono base, ajustados al modo claro u oscuro.
class Accent {
  const Accent({required this.color, required this.onColor, required this.container, required this.onContainer});

  /// Para iconos, barras de progreso, bordes y botones rellenos.
  final Color color;

  /// Texto e iconos sobre [color].
  final Color onColor;

  /// Fondo de una barra de progreso de este color.
  Color get track => color.withValues(alpha: 0.18);

  /// Fondo de chips y etiquetas.
  final Color container;

  /// Texto e iconos sobre [container].
  final Color onContainer;

  static final _cache = <(int, Brightness), Accent>{};

  static Accent of(BuildContext context, Color seed) {
    final brightness = Theme.of(context).brightness;
    return _cache.putIfAbsent((seed.toARGB32(), brightness), () {
      final scheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      );
      return Accent(
        color: scheme.primary,
        onColor: scheme.onPrimary,
        container: scheme.primaryContainer,
        onContainer: scheme.onPrimaryContainer,
      );
    });
  }
}

/// Chip de selección con el color de [seed]; seleccionado, usa el fondo de
/// ese color con texto e ícono legibles encima.
class AccentChoiceChip extends StatelessWidget {
  const AccentChoiceChip({
    super.key,
    required this.label,
    required this.icon,
    required this.seed,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final Color seed;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final accent = Accent.of(context, seed);
    return FilterChip(
      avatar: Icon(icon, color: selected ? accent.onContainer : accent.color),
      label: Text(label),
      labelStyle: TextStyle(color: selected ? accent.onContainer : null),
      selected: selected,
      showCheckmark: false,
      selectedColor: accent.container,
      side: selected ? BorderSide(color: accent.container) : null,
      onSelected: onSelected,
    );
  }
}

// Colores parecidos a los de MAL para que se reconozcan de inmediato.
extension ListStatusStyle on ListStatus {
  Color get seed => switch (this) {
    ListStatus.watching => const Color(0xFF2E9E4F),
    ListStatus.completed => const Color(0xFF2D6CDF),
    ListStatus.onHold => const Color(0xFFE0A100),
    ListStatus.dropped => const Color(0xFFD93A3A),
    ListStatus.planToWatch => const Color(0xFF5F7290), // gris azulado, como el gris de MAL
  };

  IconData get icon => switch (this) {
    ListStatus.watching => Icons.play_circle_outline,
    ListStatus.completed => Icons.check_circle_outline,
    ListStatus.onHold => Icons.pause_circle_outline,
    ListStatus.dropped => Icons.cancel_outlined,
    ListStatus.planToWatch => Icons.bookmark_border,
  };
}

extension AiringStatusStyle on AiringStatus {
  Color get seed => switch (this) {
    AiringStatus.airing => const Color(0xFF2E9E4F),
    AiringStatus.notYetAired => const Color(0xFF0B9BD8),
    AiringStatus.finished => const Color(0xFF5F7290),
  };

  IconData get icon => switch (this) {
    AiringStatus.airing => Icons.live_tv,
    AiringStatus.notYetAired => Icons.schedule,
    AiringStatus.finished => Icons.done_all,
  };
}

extension SeasonStyle on Season {
  Color get seed => switch (this) {
    Season.winter => const Color(0xFF4FA3E0),
    Season.spring => const Color(0xFFE76FA3),
    Season.summer => const Color(0xFFF2A623),
    Season.fall => const Color(0xFFD2691E),
  };

  IconData get icon => switch (this) {
    Season.winter => Icons.ac_unit,
    Season.spring => Icons.local_florist,
    Season.summer => Icons.wb_sunny,
    Season.fall => Icons.eco,
  };
}

extension AnnouncementKindStyle on AnnouncementKind {
  Color get seed => switch (this) {
    AnnouncementKind.newAnime => const Color(0xFF0B9BD8),
    AnnouncementKind.sequel => const Color(0xFF1E9E7A),
    AnnouncementKind.releaseDate => const Color(0xFFF08C00),
  };

  IconData get icon => switch (this) {
    AnnouncementKind.newAnime => Icons.auto_awesome,
    AnnouncementKind.sequel => Icons.queue_play_next,
    AnnouncementKind.releaseDate => Icons.event_available,
  };
}

extension NewsCategoryStyle on NewsCategory {
  Color get seed => switch (this) {
    NewsCategory.newAnime => AnnouncementKind.newAnime.seed,
    NewsCategory.newSeason => AnnouncementKind.sequel.seed,
    NewsCategory.releaseWindow => AnnouncementKind.releaseDate.seed,
    NewsCategory.irrelevant => const Color(0xFF8A8A8A),
  };

  IconData get icon => switch (this) {
    NewsCategory.newAnime => AnnouncementKind.newAnime.icon,
    NewsCategory.newSeason => AnnouncementKind.sequel.icon,
    NewsCategory.releaseWindow => AnnouncementKind.releaseDate.icon,
    NewsCategory.irrelevant => Icons.block,
  };
}

/// Modo de tema elegido en Ajustes, guardado en la base local.
class ThemeModeController extends ValueNotifier<ThemeMode> {
  ThemeModeController(this._db, [super.value = ThemeMode.system]);

  static const key = 'ui.themeMode';

  final AppDatabase _db;

  static Future<ThemeModeController> load(AppDatabase db) async {
    final stored = await db.getValue(key);
    return ThemeModeController(db, ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system);
  }

  Future<void> select(ThemeMode mode) async {
    value = mode;
    await _db.setValue(key, mode.name);
  }
}
