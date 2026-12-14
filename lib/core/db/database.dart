import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../mal/mal_models.dart';

part 'database.g.dart';

/// Caché local de los animes que la app ya conoce (de tu lista, temporadas,
/// búsquedas y avisos). No es una copia del catálogo completo de MAL.
@DataClassName('AnimeRow')
class Animes extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get englishTitle => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get mediaType => text().nullable()();
  TextColumn get airingStatus => textEnum<AiringStatus>().nullable()();
  IntColumn get numEpisodes => integer().nullable()();
  IntColumn get seasonYear => integer().nullable()();
  TextColumn get season => textEnum<Season>().nullable()();
  TextColumn get startDate => text().nullable()();
  RealColumn get mean => real().nullable()();

  /// Géneros en inglés, como los entrega MAL.
  TextColumn get genres => text().map(const _StringListConverter()).withDefault(const Constant(''))();

  /// Personas que lo tienen en su lista (popularidad).
  IntColumn get members => integer().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Lista de textos guardada en una sola columna, separada por "|".
class _StringListConverter extends TypeConverter<List<String>, String> {
  const _StringListConverter();

  @override
  List<String> fromSql(String fromDb) => fromDb.isEmpty ? const [] : fromDb.split('|');

  @override
  String toSql(List<String> value) => value.join('|');
}

/// Tu lista. Es la fuente de verdad de la app: funciona igual sin cuenta.
@DataClassName('ListEntry')
class ListEntries extends Table {
  IntColumn get animeId => integer().references(Animes, #id)();
  TextColumn get status => textEnum<ListStatus>()();
  IntColumn get score => integer().withDefault(const Constant(0))();
  IntColumn get episodesWatched => integer().withDefault(const Constant(0))();
  BoolColumn get isRewatching => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  /// Hay cambios locales que todavía no se enviaron a MAL.
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();

  /// Se quitó de la lista; se borra del todo cuando MAL lo confirma.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {animeId};
}

enum AnnouncementKind {
  newAnime('Anime anunciado'),
  sequel('Secuela de tu lista'),
  releaseDate('Fecha confirmada');

  const AnnouncementKind(this.label);

  final String label;
}

/// Avisos detectados comparando el catálogo de MAL con la última revisión.
@DataClassName('Announcement')
class Announcements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<AnnouncementKind>()();
  @ReferenceName('announcements')
  IntColumn get animeId => integer().references(Animes, #id)();

  /// Para [AnnouncementKind.sequel]: el anime de tu lista del que es secuela.
  @ReferenceName('sequelAnnouncements')
  IntColumn get relatedAnimeId => integer().nullable().references(Animes, #id)();

  /// Texto del aviso ("Primavera 2027", "Invierno 2027 → Primavera 2027").
  TextColumn get detail => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, animeId, detail},
  ];
}

/// Lo que se sabía de cada anime anunciado en la última revisión, para
/// detectar animes nuevos y cambios de temporada.
@DataClassName('SnapshotRow')
class AnnouncementSnapshot extends Table {
  IntColumn get animeId => integer()();
  IntColumn get seasonYear => integer().nullable()();
  TextColumn get season => textEnum<Season>().nullable()();

  @override
  Set<Column> get primaryKey => {animeId};
}

/// Ficha completa de un anime (sinopsis, géneros, relacionados...) tal como la
/// entrega MAL, para volver a verla sin conexión. Solo se guardan las fichas
/// que abriste.
@DataClassName('AnimeDetailsRow')
class AnimeDetailsCache extends Table {
  IntColumn get animeId => integer()();
  TextColumn get json => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {animeId};
}

class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

typedef ListItem = ({AnimeRow anime, ListEntry entry});
typedef CatalogItem = ({AnimeRow anime, ListEntry? entry});
typedef AnnouncementItem = ({Announcement announcement, AnimeRow anime, AnimeRow? related, ListEntry? entry});

@DriftDatabase(tables: [Animes, ListEntries, Announcements, AnnouncementSnapshot, AnimeDetailsCache, KeyValues])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? open());

  /// La base del teléfono. Se comparte entre isolates para que la revisión
  /// en segundo plano y la app abierta usen la misma conexión.
  static QueryExecutor open() =>
      driftDatabase(name: 'astrea', native: const DriftNativeOptions(shareAcrossIsolates: true));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(animeDetailsCache);
        await m.addColumn(animes, animes.genres);
        await m.addColumn(animes, animes.members);
        // Para llenar géneros y popularidad: la próxima sincronización baja la
        // lista completa y las temporadas se vuelven a pedir.
        await (delete(keyValues)..where((k) => k.key.equals('list.lastFullSync') | k.key.like('season.%'))).go();
      }
    },
    beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
  );

  // ---------------------------------------------------------------- Animes

  Future<void> upsertAnimes(Iterable<MalAnime> items, {DateTime? now}) async {
    final fetchedAt = now ?? DateTime.now();
    await batch((b) => b.insertAllOnConflictUpdate(animes, [for (final a in items) _animeCompanion(a, fetchedAt)]));
  }

  Future<AnimeRow?> anime(int id) => (select(animes)..where((a) => a.id.equals(id))).getSingleOrNull();

  Stream<AnimeRow?> watchAnime(int id) => (select(animes)..where((a) => a.id.equals(id))).watchSingleOrNull();

  Future<AnimeDetailsRow?> animeDetails(int id) =>
      (select(animeDetailsCache)..where((d) => d.animeId.equals(id))).getSingleOrNull();

  Future<void> saveAnimeDetails(int id, String json, DateTime fetchedAt) => into(animeDetailsCache)
      .insertOnConflictUpdate(AnimeDetailsCacheCompanion.insert(animeId: Value(id), json: json, fetchedAt: fetchedAt));

  Stream<List<CatalogItem>> watchSeason(AnimeSeason season) {
    // Lo quitado de tu lista (pendiente de sincronizar) se sigue viendo en la
    // temporada, como no agregado.
    final query =
        select(animes).join([
            leftOuterJoin(listEntries, listEntries.animeId.equalsExp(animes.id) & listEntries.deleted.equals(false)),
          ])
          ..where(animes.seasonYear.equals(season.year) & animes.season.equalsValue(season.season))
      ..orderBy([OrderingTerm.desc(animes.mean), OrderingTerm.asc(animes.title)]);
    return query.watch().map((rows) => [for (final r in rows) (anime: r.readTable(animes), entry: r.readTableOrNull(listEntries))]);
  }

  // ---------------------------------------------------------------- Mi lista

  Stream<List<ListItem>> watchList(ListStatus status) {
    final query = select(listEntries).join([innerJoin(animes, animes.id.equalsExp(listEntries.animeId))])
      ..where(listEntries.status.equalsValue(status) & listEntries.deleted.equals(false))
      ..orderBy([OrderingTerm.desc(listEntries.updatedAt)]);
    return query.watch().map((rows) => [for (final r in rows) (anime: r.readTable(animes), entry: r.readTable(listEntries))]);
  }

  Stream<ListEntry?> watchEntry(int animeId) =>
      (select(listEntries)..where((e) => e.animeId.equals(animeId) & e.deleted.equals(false))).watchSingleOrNull();

  Future<ListEntry?> entry(int animeId) =>
      (select(listEntries)..where((e) => e.animeId.equals(animeId))).getSingleOrNull();

  Future<List<ListEntry>> allEntries() => select(listEntries).get();

  Future<List<ListEntry>> pendingEntries() => (select(listEntries)..where((e) => e.pendingSync.equals(true))).get();

  Future<void> saveEntry(ListEntriesCompanion entry) => into(listEntries).insertOnConflictUpdate(entry);

  Future<void> deleteEntry(int animeId) => (delete(listEntries)..where((e) => e.animeId.equals(animeId))).go();

  Future<void> deleteEntries(Iterable<int> animeIds) =>
      (delete(listEntries)..where((e) => e.animeId.isIn(animeIds))).go();

  /// Guarda animes y entradas de tu lista en una sola escritura (una página
  /// de la sincronización): las pantallas abiertas se actualizan una vez y no
  /// una por anime.
  Future<void> saveListPage(Iterable<MalAnime> items, List<ListEntriesCompanion> entries, {DateTime? now}) {
    final fetchedAt = now ?? DateTime.now();
    return batch((b) {
      b.insertAllOnConflictUpdate(animes, [for (final a in items) _animeCompanion(a, fetchedAt)]);
      b.insertAllOnConflictUpdate(listEntries, entries);
    });
  }

  /// Los animes de tu lista (para ofrecer sus géneros como filtro).
  Future<List<AnimeRow>> listAnimes() {
    final query = select(animes).join([innerJoin(listEntries, listEntries.animeId.equalsExp(animes.id))])
      ..where(listEntries.deleted.equals(false));
    return query.map((row) => row.readTable(animes)).get();
  }

  /// Los animes de tu lista en [status] que no han terminado de emitirse (o
  /// que no se sabe), para los avisos de episodios.
  Future<List<ListItem>> unfinishedListItems(ListStatus status) {
    final query = select(listEntries).join([innerJoin(animes, animes.id.equalsExp(listEntries.animeId))])
      ..where(
        listEntries.status.equalsValue(status) &
            listEntries.deleted.equals(false) &
            (animes.airingStatus.isNull() | animes.airingStatus.equalsValue(AiringStatus.finished).not()),
      );
    return query.map((r) => (anime: r.readTable(animes), entry: r.readTable(listEntries))).get();
  }

  Future<Set<int>> listAnimeIds() async {
    final query = selectOnly(listEntries)
      ..addColumns([listEntries.animeId])
      ..where(listEntries.deleted.equals(false));
    return {for (final row in await query.get()) row.read(listEntries.animeId)!};
  }

  // ---------------------------------------------------------------- Avisos

  Stream<List<AnnouncementItem>> watchAnnouncements() => _announcementItems().watch().map(_readAnnouncements);

  /// Los que todavía no se vieron en la pestaña Avisos, del más nuevo al más antiguo.
  Future<List<AnnouncementItem>> unseenAnnouncements() async =>
      _readAnnouncements(await (_announcementItems()..where(announcements.seen.equals(false))).get());

  Future<int> maxAnnouncementId() async {
    final max = announcements.id.max();
    return (await (selectOnly(announcements)..addColumns([max])).getSingle()).read(max) ?? 0;
  }

  static const _relatedAnimes = 'related';

  JoinedSelectStatement<HasResultSet, dynamic> _announcementItems() {
    final related = alias(animes, _relatedAnimes);
    return select(announcements).join([
      innerJoin(animes, animes.id.equalsExp(announcements.animeId)),
      leftOuterJoin(related, related.id.equalsExp(announcements.relatedAnimeId)),
      leftOuterJoin(listEntries, listEntries.animeId.equalsExp(announcements.animeId) & listEntries.deleted.equals(false)),
    ])..orderBy([OrderingTerm.desc(announcements.createdAt), OrderingTerm.desc(announcements.id)]);
  }

  List<AnnouncementItem> _readAnnouncements(List<TypedResult> rows) {
    final related = alias(animes, _relatedAnimes);
    return [
      for (final r in rows)
        (
          announcement: r.readTable(announcements),
          anime: r.readTable(animes),
          related: r.readTableOrNull(related),
          entry: r.readTableOrNull(listEntries),
        ),
    ];
  }

  Stream<int> watchUnseenAnnouncements() {
    final count = announcements.id.count();
    final query = selectOnly(announcements)
      ..addColumns([count])
      ..where(announcements.seen.equals(false));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<void> markAnnouncementsSeen() =>
      (update(announcements)..where((a) => a.seen.equals(false))).write(const AnnouncementsCompanion(seen: Value(true)));

  Future<void> addAnnouncements(Iterable<AnnouncementsCompanion> items) =>
      batch((b) => b.insertAll(announcements, items, mode: InsertMode.insertOrIgnore));

  Future<Map<int, SnapshotRow>> snapshot() async => {
    for (final row in await select(announcementSnapshot).get()) row.animeId: row,
  };

  Future<void> saveSnapshot(Iterable<MalAnime> items) => batch(
    (b) => b.insertAllOnConflictUpdate(announcementSnapshot, [
      for (final a in items)
        AnnouncementSnapshotCompanion.insert(
          animeId: Value(a.id),
          seasonYear: Value(a.startSeason?.year),
          season: Value(a.startSeason?.season),
        ),
    ]),
  );

  // ---------------------------------------------------------------- Ajustes

  Future<String?> getValue(String key) async =>
      (await (select(keyValues)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watchValue(String key) =>
      (select(keyValues)..where((k) => k.key.equals(key))).watchSingleOrNull().map((row) => row?.value);

  Future<void> setValue(String key, String? value) => value == null
      ? (delete(keyValues)..where((k) => k.key.equals(key))).go()
      : into(keyValues).insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));

  Future<bool> hasValuesWithPrefix(String prefix) async =>
      (await (select(keyValues)
                ..where((k) => k.key.like('$prefix%'))
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<DateTime?> getDate(String key) async => DateTime.tryParse(await getValue(key) ?? '');

  Future<void> setDate(String key, DateTime? value) => setValue(key, value?.toUtc().toIso8601String());
}

AnimesCompanion _animeCompanion(MalAnime a, DateTime fetchedAt) => AnimesCompanion.insert(
  id: Value(a.id),
  title: a.title,
  englishTitle: Value(a.englishTitle),
  imageUrl: Value(a.imageUrl),
  mediaType: Value(a.mediaType),
  airingStatus: Value(a.status),
  numEpisodes: Value(a.numEpisodes),
  seasonYear: Value(a.startSeason?.year),
  season: Value(a.startSeason?.season),
  startDate: Value(a.startDate),
  mean: Value(a.mean),
  genres: Value(a.genres),
  members: Value(a.members),
  fetchedAt: fetchedAt,
);

extension AnimeRowX on AnimeRow {
  AnimeSeason? get startSeason => seasonYear == null || season == null ? null : AnimeSeason(seasonYear!, season!);
}
