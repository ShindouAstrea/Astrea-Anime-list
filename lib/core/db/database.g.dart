// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AnimesTable extends Animes with TableInfo<$AnimesTable, AnimeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnimesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishTitleMeta = const VerificationMeta(
    'englishTitle',
  );
  @override
  late final GeneratedColumn<String> englishTitle = GeneratedColumn<String>(
    'english_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AiringStatus?, String>
  airingStatus = GeneratedColumn<String>(
    'airing_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<AiringStatus?>($AnimesTable.$converterairingStatusn);
  static const VerificationMeta _numEpisodesMeta = const VerificationMeta(
    'numEpisodes',
  );
  @override
  late final GeneratedColumn<int> numEpisodes = GeneratedColumn<int>(
    'num_episodes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonYearMeta = const VerificationMeta(
    'seasonYear',
  );
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
    'season_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Season?, String> season =
      GeneratedColumn<String>(
        'season',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Season?>($AnimesTable.$converterseasonn);
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meanMeta = const VerificationMeta('mean');
  @override
  late final GeneratedColumn<double> mean = GeneratedColumn<double>(
    'mean',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> genres =
      GeneratedColumn<String>(
        'genres',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<List<String>>($AnimesTable.$convertergenres);
  static const VerificationMeta _membersMeta = const VerificationMeta(
    'members',
  );
  @override
  late final GeneratedColumn<int> members = GeneratedColumn<int>(
    'members',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    englishTitle,
    imageUrl,
    mediaType,
    airingStatus,
    numEpisodes,
    seasonYear,
    season,
    startDate,
    mean,
    genres,
    members,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'animes';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnimeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('english_title')) {
      context.handle(
        _englishTitleMeta,
        englishTitle.isAcceptableOrUnknown(
          data['english_title']!,
          _englishTitleMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('num_episodes')) {
      context.handle(
        _numEpisodesMeta,
        numEpisodes.isAcceptableOrUnknown(
          data['num_episodes']!,
          _numEpisodesMeta,
        ),
      );
    }
    if (data.containsKey('season_year')) {
      context.handle(
        _seasonYearMeta,
        seasonYear.isAcceptableOrUnknown(data['season_year']!, _seasonYearMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('mean')) {
      context.handle(
        _meanMeta,
        mean.isAcceptableOrUnknown(data['mean']!, _meanMeta),
      );
    }
    if (data.containsKey('members')) {
      context.handle(
        _membersMeta,
        members.isAcceptableOrUnknown(data['members']!, _membersMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnimeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnimeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      englishTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_title'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      ),
      airingStatus: $AnimesTable.$converterairingStatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}airing_status'],
        ),
      ),
      numEpisodes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}num_episodes'],
      ),
      seasonYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_year'],
      ),
      season: $AnimesTable.$converterseasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}season'],
        ),
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      mean: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mean'],
      ),
      genres: $AnimesTable.$convertergenres.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}genres'],
        )!,
      ),
      members: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}members'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $AnimesTable createAlias(String alias) {
    return $AnimesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AiringStatus, String, String>
  $converterairingStatus = const EnumNameConverter<AiringStatus>(
    AiringStatus.values,
  );
  static JsonTypeConverter2<AiringStatus?, String?, String?>
  $converterairingStatusn = JsonTypeConverter2.asNullable(
    $converterairingStatus,
  );
  static JsonTypeConverter2<Season, String, String> $converterseason =
      const EnumNameConverter<Season>(Season.values);
  static JsonTypeConverter2<Season?, String?, String?> $converterseasonn =
      JsonTypeConverter2.asNullable($converterseason);
  static TypeConverter<List<String>, String> $convertergenres =
      const _StringListConverter();
}

class AnimeRow extends DataClass implements Insertable<AnimeRow> {
  final int id;
  final String title;
  final String? englishTitle;
  final String? imageUrl;
  final String? mediaType;
  final AiringStatus? airingStatus;
  final int? numEpisodes;
  final int? seasonYear;
  final Season? season;
  final String? startDate;
  final double? mean;

  /// Géneros en inglés, como los entrega MAL.
  final List<String> genres;

  /// Personas que lo tienen en su lista (popularidad).
  final int? members;
  final DateTime fetchedAt;
  const AnimeRow({
    required this.id,
    required this.title,
    this.englishTitle,
    this.imageUrl,
    this.mediaType,
    this.airingStatus,
    this.numEpisodes,
    this.seasonYear,
    this.season,
    this.startDate,
    this.mean,
    required this.genres,
    this.members,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || englishTitle != null) {
      map['english_title'] = Variable<String>(englishTitle);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || mediaType != null) {
      map['media_type'] = Variable<String>(mediaType);
    }
    if (!nullToAbsent || airingStatus != null) {
      map['airing_status'] = Variable<String>(
        $AnimesTable.$converterairingStatusn.toSql(airingStatus),
      );
    }
    if (!nullToAbsent || numEpisodes != null) {
      map['num_episodes'] = Variable<int>(numEpisodes);
    }
    if (!nullToAbsent || seasonYear != null) {
      map['season_year'] = Variable<int>(seasonYear);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<String>(
        $AnimesTable.$converterseasonn.toSql(season),
      );
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || mean != null) {
      map['mean'] = Variable<double>(mean);
    }
    {
      map['genres'] = Variable<String>(
        $AnimesTable.$convertergenres.toSql(genres),
      );
    }
    if (!nullToAbsent || members != null) {
      map['members'] = Variable<int>(members);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  AnimesCompanion toCompanion(bool nullToAbsent) {
    return AnimesCompanion(
      id: Value(id),
      title: Value(title),
      englishTitle: englishTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(englishTitle),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      mediaType: mediaType == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaType),
      airingStatus: airingStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(airingStatus),
      numEpisodes: numEpisodes == null && nullToAbsent
          ? const Value.absent()
          : Value(numEpisodes),
      seasonYear: seasonYear == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonYear),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      mean: mean == null && nullToAbsent ? const Value.absent() : Value(mean),
      genres: Value(genres),
      members: members == null && nullToAbsent
          ? const Value.absent()
          : Value(members),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AnimeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnimeRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      englishTitle: serializer.fromJson<String?>(json['englishTitle']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      mediaType: serializer.fromJson<String?>(json['mediaType']),
      airingStatus: $AnimesTable.$converterairingStatusn.fromJson(
        serializer.fromJson<String?>(json['airingStatus']),
      ),
      numEpisodes: serializer.fromJson<int?>(json['numEpisodes']),
      seasonYear: serializer.fromJson<int?>(json['seasonYear']),
      season: $AnimesTable.$converterseasonn.fromJson(
        serializer.fromJson<String?>(json['season']),
      ),
      startDate: serializer.fromJson<String?>(json['startDate']),
      mean: serializer.fromJson<double?>(json['mean']),
      genres: serializer.fromJson<List<String>>(json['genres']),
      members: serializer.fromJson<int?>(json['members']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'englishTitle': serializer.toJson<String?>(englishTitle),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'mediaType': serializer.toJson<String?>(mediaType),
      'airingStatus': serializer.toJson<String?>(
        $AnimesTable.$converterairingStatusn.toJson(airingStatus),
      ),
      'numEpisodes': serializer.toJson<int?>(numEpisodes),
      'seasonYear': serializer.toJson<int?>(seasonYear),
      'season': serializer.toJson<String?>(
        $AnimesTable.$converterseasonn.toJson(season),
      ),
      'startDate': serializer.toJson<String?>(startDate),
      'mean': serializer.toJson<double?>(mean),
      'genres': serializer.toJson<List<String>>(genres),
      'members': serializer.toJson<int?>(members),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AnimeRow copyWith({
    int? id,
    String? title,
    Value<String?> englishTitle = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> mediaType = const Value.absent(),
    Value<AiringStatus?> airingStatus = const Value.absent(),
    Value<int?> numEpisodes = const Value.absent(),
    Value<int?> seasonYear = const Value.absent(),
    Value<Season?> season = const Value.absent(),
    Value<String?> startDate = const Value.absent(),
    Value<double?> mean = const Value.absent(),
    List<String>? genres,
    Value<int?> members = const Value.absent(),
    DateTime? fetchedAt,
  }) => AnimeRow(
    id: id ?? this.id,
    title: title ?? this.title,
    englishTitle: englishTitle.present ? englishTitle.value : this.englishTitle,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    mediaType: mediaType.present ? mediaType.value : this.mediaType,
    airingStatus: airingStatus.present ? airingStatus.value : this.airingStatus,
    numEpisodes: numEpisodes.present ? numEpisodes.value : this.numEpisodes,
    seasonYear: seasonYear.present ? seasonYear.value : this.seasonYear,
    season: season.present ? season.value : this.season,
    startDate: startDate.present ? startDate.value : this.startDate,
    mean: mean.present ? mean.value : this.mean,
    genres: genres ?? this.genres,
    members: members.present ? members.value : this.members,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AnimeRow copyWithCompanion(AnimesCompanion data) {
    return AnimeRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      englishTitle: data.englishTitle.present
          ? data.englishTitle.value
          : this.englishTitle,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      airingStatus: data.airingStatus.present
          ? data.airingStatus.value
          : this.airingStatus,
      numEpisodes: data.numEpisodes.present
          ? data.numEpisodes.value
          : this.numEpisodes,
      seasonYear: data.seasonYear.present
          ? data.seasonYear.value
          : this.seasonYear,
      season: data.season.present ? data.season.value : this.season,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      mean: data.mean.present ? data.mean.value : this.mean,
      genres: data.genres.present ? data.genres.value : this.genres,
      members: data.members.present ? data.members.value : this.members,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnimeRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('englishTitle: $englishTitle, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('mediaType: $mediaType, ')
          ..write('airingStatus: $airingStatus, ')
          ..write('numEpisodes: $numEpisodes, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('season: $season, ')
          ..write('startDate: $startDate, ')
          ..write('mean: $mean, ')
          ..write('genres: $genres, ')
          ..write('members: $members, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    englishTitle,
    imageUrl,
    mediaType,
    airingStatus,
    numEpisodes,
    seasonYear,
    season,
    startDate,
    mean,
    genres,
    members,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnimeRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.englishTitle == this.englishTitle &&
          other.imageUrl == this.imageUrl &&
          other.mediaType == this.mediaType &&
          other.airingStatus == this.airingStatus &&
          other.numEpisodes == this.numEpisodes &&
          other.seasonYear == this.seasonYear &&
          other.season == this.season &&
          other.startDate == this.startDate &&
          other.mean == this.mean &&
          other.genres == this.genres &&
          other.members == this.members &&
          other.fetchedAt == this.fetchedAt);
}

class AnimesCompanion extends UpdateCompanion<AnimeRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> englishTitle;
  final Value<String?> imageUrl;
  final Value<String?> mediaType;
  final Value<AiringStatus?> airingStatus;
  final Value<int?> numEpisodes;
  final Value<int?> seasonYear;
  final Value<Season?> season;
  final Value<String?> startDate;
  final Value<double?> mean;
  final Value<List<String>> genres;
  final Value<int?> members;
  final Value<DateTime> fetchedAt;
  const AnimesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.englishTitle = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.airingStatus = const Value.absent(),
    this.numEpisodes = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.season = const Value.absent(),
    this.startDate = const Value.absent(),
    this.mean = const Value.absent(),
    this.genres = const Value.absent(),
    this.members = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  AnimesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.englishTitle = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.airingStatus = const Value.absent(),
    this.numEpisodes = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.season = const Value.absent(),
    this.startDate = const Value.absent(),
    this.mean = const Value.absent(),
    this.genres = const Value.absent(),
    this.members = const Value.absent(),
    required DateTime fetchedAt,
  }) : title = Value(title),
       fetchedAt = Value(fetchedAt);
  static Insertable<AnimeRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? englishTitle,
    Expression<String>? imageUrl,
    Expression<String>? mediaType,
    Expression<String>? airingStatus,
    Expression<int>? numEpisodes,
    Expression<int>? seasonYear,
    Expression<String>? season,
    Expression<String>? startDate,
    Expression<double>? mean,
    Expression<String>? genres,
    Expression<int>? members,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (englishTitle != null) 'english_title': englishTitle,
      if (imageUrl != null) 'image_url': imageUrl,
      if (mediaType != null) 'media_type': mediaType,
      if (airingStatus != null) 'airing_status': airingStatus,
      if (numEpisodes != null) 'num_episodes': numEpisodes,
      if (seasonYear != null) 'season_year': seasonYear,
      if (season != null) 'season': season,
      if (startDate != null) 'start_date': startDate,
      if (mean != null) 'mean': mean,
      if (genres != null) 'genres': genres,
      if (members != null) 'members': members,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  AnimesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? englishTitle,
    Value<String?>? imageUrl,
    Value<String?>? mediaType,
    Value<AiringStatus?>? airingStatus,
    Value<int?>? numEpisodes,
    Value<int?>? seasonYear,
    Value<Season?>? season,
    Value<String?>? startDate,
    Value<double?>? mean,
    Value<List<String>>? genres,
    Value<int?>? members,
    Value<DateTime>? fetchedAt,
  }) {
    return AnimesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      englishTitle: englishTitle ?? this.englishTitle,
      imageUrl: imageUrl ?? this.imageUrl,
      mediaType: mediaType ?? this.mediaType,
      airingStatus: airingStatus ?? this.airingStatus,
      numEpisodes: numEpisodes ?? this.numEpisodes,
      seasonYear: seasonYear ?? this.seasonYear,
      season: season ?? this.season,
      startDate: startDate ?? this.startDate,
      mean: mean ?? this.mean,
      genres: genres ?? this.genres,
      members: members ?? this.members,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (englishTitle.present) {
      map['english_title'] = Variable<String>(englishTitle.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (airingStatus.present) {
      map['airing_status'] = Variable<String>(
        $AnimesTable.$converterairingStatusn.toSql(airingStatus.value),
      );
    }
    if (numEpisodes.present) {
      map['num_episodes'] = Variable<int>(numEpisodes.value);
    }
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (season.present) {
      map['season'] = Variable<String>(
        $AnimesTable.$converterseasonn.toSql(season.value),
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (mean.present) {
      map['mean'] = Variable<double>(mean.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(
        $AnimesTable.$convertergenres.toSql(genres.value),
      );
    }
    if (members.present) {
      map['members'] = Variable<int>(members.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnimesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('englishTitle: $englishTitle, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('mediaType: $mediaType, ')
          ..write('airingStatus: $airingStatus, ')
          ..write('numEpisodes: $numEpisodes, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('season: $season, ')
          ..write('startDate: $startDate, ')
          ..write('mean: $mean, ')
          ..write('genres: $genres, ')
          ..write('members: $members, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $ListEntriesTable extends ListEntries
    with TableInfo<$ListEntriesTable, ListEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _animeIdMeta = const VerificationMeta(
    'animeId',
  );
  @override
  late final GeneratedColumn<int> animeId = GeneratedColumn<int>(
    'anime_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES animes (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ListStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ListStatus>($ListEntriesTable.$converterstatus);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _episodesWatchedMeta = const VerificationMeta(
    'episodesWatched',
  );
  @override
  late final GeneratedColumn<int> episodesWatched = GeneratedColumn<int>(
    'episodes_watched',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isRewatchingMeta = const VerificationMeta(
    'isRewatching',
  );
  @override
  late final GeneratedColumn<bool> isRewatching = GeneratedColumn<bool>(
    'is_rewatching',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rewatching" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    animeId,
    status,
    score,
    episodesWatched,
    isRewatching,
    updatedAt,
    pendingSync,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anime_id')) {
      context.handle(
        _animeIdMeta,
        animeId.isAcceptableOrUnknown(data['anime_id']!, _animeIdMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('episodes_watched')) {
      context.handle(
        _episodesWatchedMeta,
        episodesWatched.isAcceptableOrUnknown(
          data['episodes_watched']!,
          _episodesWatchedMeta,
        ),
      );
    }
    if (data.containsKey('is_rewatching')) {
      context.handle(
        _isRewatchingMeta,
        isRewatching.isAcceptableOrUnknown(
          data['is_rewatching']!,
          _isRewatchingMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {animeId};
  @override
  ListEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListEntry(
      animeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anime_id'],
      )!,
      status: $ListEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      episodesWatched: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episodes_watched'],
      )!,
      isRewatching: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rewatching'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $ListEntriesTable createAlias(String alias) {
    return $ListEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ListStatus, String, String> $converterstatus =
      const EnumNameConverter<ListStatus>(ListStatus.values);
}

class ListEntry extends DataClass implements Insertable<ListEntry> {
  final int animeId;
  final ListStatus status;
  final int score;
  final int episodesWatched;
  final bool isRewatching;
  final DateTime updatedAt;

  /// Hay cambios locales que todavía no se enviaron a MAL.
  final bool pendingSync;

  /// Se quitó de la lista; se borra del todo cuando MAL lo confirma.
  final bool deleted;
  const ListEntry({
    required this.animeId,
    required this.status,
    required this.score,
    required this.episodesWatched,
    required this.isRewatching,
    required this.updatedAt,
    required this.pendingSync,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anime_id'] = Variable<int>(animeId);
    {
      map['status'] = Variable<String>(
        $ListEntriesTable.$converterstatus.toSql(status),
      );
    }
    map['score'] = Variable<int>(score);
    map['episodes_watched'] = Variable<int>(episodesWatched);
    map['is_rewatching'] = Variable<bool>(isRewatching);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['pending_sync'] = Variable<bool>(pendingSync);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  ListEntriesCompanion toCompanion(bool nullToAbsent) {
    return ListEntriesCompanion(
      animeId: Value(animeId),
      status: Value(status),
      score: Value(score),
      episodesWatched: Value(episodesWatched),
      isRewatching: Value(isRewatching),
      updatedAt: Value(updatedAt),
      pendingSync: Value(pendingSync),
      deleted: Value(deleted),
    );
  }

  factory ListEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListEntry(
      animeId: serializer.fromJson<int>(json['animeId']),
      status: $ListEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      score: serializer.fromJson<int>(json['score']),
      episodesWatched: serializer.fromJson<int>(json['episodesWatched']),
      isRewatching: serializer.fromJson<bool>(json['isRewatching']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'animeId': serializer.toJson<int>(animeId),
      'status': serializer.toJson<String>(
        $ListEntriesTable.$converterstatus.toJson(status),
      ),
      'score': serializer.toJson<int>(score),
      'episodesWatched': serializer.toJson<int>(episodesWatched),
      'isRewatching': serializer.toJson<bool>(isRewatching),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  ListEntry copyWith({
    int? animeId,
    ListStatus? status,
    int? score,
    int? episodesWatched,
    bool? isRewatching,
    DateTime? updatedAt,
    bool? pendingSync,
    bool? deleted,
  }) => ListEntry(
    animeId: animeId ?? this.animeId,
    status: status ?? this.status,
    score: score ?? this.score,
    episodesWatched: episodesWatched ?? this.episodesWatched,
    isRewatching: isRewatching ?? this.isRewatching,
    updatedAt: updatedAt ?? this.updatedAt,
    pendingSync: pendingSync ?? this.pendingSync,
    deleted: deleted ?? this.deleted,
  );
  ListEntry copyWithCompanion(ListEntriesCompanion data) {
    return ListEntry(
      animeId: data.animeId.present ? data.animeId.value : this.animeId,
      status: data.status.present ? data.status.value : this.status,
      score: data.score.present ? data.score.value : this.score,
      episodesWatched: data.episodesWatched.present
          ? data.episodesWatched.value
          : this.episodesWatched,
      isRewatching: data.isRewatching.present
          ? data.isRewatching.value
          : this.isRewatching,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListEntry(')
          ..write('animeId: $animeId, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('episodesWatched: $episodesWatched, ')
          ..write('isRewatching: $isRewatching, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    animeId,
    status,
    score,
    episodesWatched,
    isRewatching,
    updatedAt,
    pendingSync,
    deleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListEntry &&
          other.animeId == this.animeId &&
          other.status == this.status &&
          other.score == this.score &&
          other.episodesWatched == this.episodesWatched &&
          other.isRewatching == this.isRewatching &&
          other.updatedAt == this.updatedAt &&
          other.pendingSync == this.pendingSync &&
          other.deleted == this.deleted);
}

class ListEntriesCompanion extends UpdateCompanion<ListEntry> {
  final Value<int> animeId;
  final Value<ListStatus> status;
  final Value<int> score;
  final Value<int> episodesWatched;
  final Value<bool> isRewatching;
  final Value<DateTime> updatedAt;
  final Value<bool> pendingSync;
  final Value<bool> deleted;
  const ListEntriesCompanion({
    this.animeId = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.episodesWatched = const Value.absent(),
    this.isRewatching = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.deleted = const Value.absent(),
  });
  ListEntriesCompanion.insert({
    this.animeId = const Value.absent(),
    required ListStatus status,
    this.score = const Value.absent(),
    this.episodesWatched = const Value.absent(),
    this.isRewatching = const Value.absent(),
    required DateTime updatedAt,
    this.pendingSync = const Value.absent(),
    this.deleted = const Value.absent(),
  }) : status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<ListEntry> custom({
    Expression<int>? animeId,
    Expression<String>? status,
    Expression<int>? score,
    Expression<int>? episodesWatched,
    Expression<bool>? isRewatching,
    Expression<DateTime>? updatedAt,
    Expression<bool>? pendingSync,
    Expression<bool>? deleted,
  }) {
    return RawValuesInsertable({
      if (animeId != null) 'anime_id': animeId,
      if (status != null) 'status': status,
      if (score != null) 'score': score,
      if (episodesWatched != null) 'episodes_watched': episodesWatched,
      if (isRewatching != null) 'is_rewatching': isRewatching,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (deleted != null) 'deleted': deleted,
    });
  }

  ListEntriesCompanion copyWith({
    Value<int>? animeId,
    Value<ListStatus>? status,
    Value<int>? score,
    Value<int>? episodesWatched,
    Value<bool>? isRewatching,
    Value<DateTime>? updatedAt,
    Value<bool>? pendingSync,
    Value<bool>? deleted,
  }) {
    return ListEntriesCompanion(
      animeId: animeId ?? this.animeId,
      status: status ?? this.status,
      score: score ?? this.score,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      isRewatching: isRewatching ?? this.isRewatching,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (animeId.present) {
      map['anime_id'] = Variable<int>(animeId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ListEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (episodesWatched.present) {
      map['episodes_watched'] = Variable<int>(episodesWatched.value);
    }
    if (isRewatching.present) {
      map['is_rewatching'] = Variable<bool>(isRewatching.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListEntriesCompanion(')
          ..write('animeId: $animeId, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('episodesWatched: $episodesWatched, ')
          ..write('isRewatching: $isRewatching, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementsTable extends Announcements
    with TableInfo<$AnnouncementsTable, Announcement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnnouncementKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AnnouncementKind>($AnnouncementsTable.$converterkind);
  static const VerificationMeta _animeIdMeta = const VerificationMeta(
    'animeId',
  );
  @override
  late final GeneratedColumn<int> animeId = GeneratedColumn<int>(
    'anime_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES animes (id)',
    ),
  );
  static const VerificationMeta _relatedAnimeIdMeta = const VerificationMeta(
    'relatedAnimeId',
  );
  @override
  late final GeneratedColumn<int> relatedAnimeId = GeneratedColumn<int>(
    'related_anime_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES animes (id)',
    ),
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    animeId,
    relatedAnimeId,
    detail,
    createdAt,
    seen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Announcement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('anime_id')) {
      context.handle(
        _animeIdMeta,
        animeId.isAcceptableOrUnknown(data['anime_id']!, _animeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_animeIdMeta);
    }
    if (data.containsKey('related_anime_id')) {
      context.handle(
        _relatedAnimeIdMeta,
        relatedAnimeId.isAcceptableOrUnknown(
          data['related_anime_id']!,
          _relatedAnimeIdMeta,
        ),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, animeId, detail},
  ];
  @override
  Announcement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Announcement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $AnnouncementsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      animeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anime_id'],
      )!,
      relatedAnimeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}related_anime_id'],
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $AnnouncementsTable createAlias(String alias) {
    return $AnnouncementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AnnouncementKind, String, String> $converterkind =
      const EnumNameConverter<AnnouncementKind>(AnnouncementKind.values);
}

class Announcement extends DataClass implements Insertable<Announcement> {
  final int id;
  final AnnouncementKind kind;
  final int animeId;

  /// Para [AnnouncementKind.sequel]: el anime de tu lista del que es secuela.
  final int? relatedAnimeId;

  /// Texto del aviso ("Primavera 2027", "Invierno 2027 → Primavera 2027").
  final String detail;
  final DateTime createdAt;
  final bool seen;
  const Announcement({
    required this.id,
    required this.kind,
    required this.animeId,
    this.relatedAnimeId,
    required this.detail,
    required this.createdAt,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $AnnouncementsTable.$converterkind.toSql(kind),
      );
    }
    map['anime_id'] = Variable<int>(animeId);
    if (!nullToAbsent || relatedAnimeId != null) {
      map['related_anime_id'] = Variable<int>(relatedAnimeId);
    }
    map['detail'] = Variable<String>(detail);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  AnnouncementsCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementsCompanion(
      id: Value(id),
      kind: Value(kind),
      animeId: Value(animeId),
      relatedAnimeId: relatedAnimeId == null && nullToAbsent
          ? const Value.absent()
          : Value(relatedAnimeId),
      detail: Value(detail),
      createdAt: Value(createdAt),
      seen: Value(seen),
    );
  }

  factory Announcement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Announcement(
      id: serializer.fromJson<int>(json['id']),
      kind: $AnnouncementsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      animeId: serializer.fromJson<int>(json['animeId']),
      relatedAnimeId: serializer.fromJson<int?>(json['relatedAnimeId']),
      detail: serializer.fromJson<String>(json['detail']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $AnnouncementsTable.$converterkind.toJson(kind),
      ),
      'animeId': serializer.toJson<int>(animeId),
      'relatedAnimeId': serializer.toJson<int?>(relatedAnimeId),
      'detail': serializer.toJson<String>(detail),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  Announcement copyWith({
    int? id,
    AnnouncementKind? kind,
    int? animeId,
    Value<int?> relatedAnimeId = const Value.absent(),
    String? detail,
    DateTime? createdAt,
    bool? seen,
  }) => Announcement(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    animeId: animeId ?? this.animeId,
    relatedAnimeId: relatedAnimeId.present
        ? relatedAnimeId.value
        : this.relatedAnimeId,
    detail: detail ?? this.detail,
    createdAt: createdAt ?? this.createdAt,
    seen: seen ?? this.seen,
  );
  Announcement copyWithCompanion(AnnouncementsCompanion data) {
    return Announcement(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      animeId: data.animeId.present ? data.animeId.value : this.animeId,
      relatedAnimeId: data.relatedAnimeId.present
          ? data.relatedAnimeId.value
          : this.relatedAnimeId,
      detail: data.detail.present ? data.detail.value : this.detail,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Announcement(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('animeId: $animeId, ')
          ..write('relatedAnimeId: $relatedAnimeId, ')
          ..write('detail: $detail, ')
          ..write('createdAt: $createdAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, animeId, relatedAnimeId, detail, createdAt, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Announcement &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.animeId == this.animeId &&
          other.relatedAnimeId == this.relatedAnimeId &&
          other.detail == this.detail &&
          other.createdAt == this.createdAt &&
          other.seen == this.seen);
}

class AnnouncementsCompanion extends UpdateCompanion<Announcement> {
  final Value<int> id;
  final Value<AnnouncementKind> kind;
  final Value<int> animeId;
  final Value<int?> relatedAnimeId;
  final Value<String> detail;
  final Value<DateTime> createdAt;
  final Value<bool> seen;
  const AnnouncementsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.animeId = const Value.absent(),
    this.relatedAnimeId = const Value.absent(),
    this.detail = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.seen = const Value.absent(),
  });
  AnnouncementsCompanion.insert({
    this.id = const Value.absent(),
    required AnnouncementKind kind,
    required int animeId,
    this.relatedAnimeId = const Value.absent(),
    required String detail,
    required DateTime createdAt,
    this.seen = const Value.absent(),
  }) : kind = Value(kind),
       animeId = Value(animeId),
       detail = Value(detail),
       createdAt = Value(createdAt);
  static Insertable<Announcement> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? animeId,
    Expression<int>? relatedAnimeId,
    Expression<String>? detail,
    Expression<DateTime>? createdAt,
    Expression<bool>? seen,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (animeId != null) 'anime_id': animeId,
      if (relatedAnimeId != null) 'related_anime_id': relatedAnimeId,
      if (detail != null) 'detail': detail,
      if (createdAt != null) 'created_at': createdAt,
      if (seen != null) 'seen': seen,
    });
  }

  AnnouncementsCompanion copyWith({
    Value<int>? id,
    Value<AnnouncementKind>? kind,
    Value<int>? animeId,
    Value<int?>? relatedAnimeId,
    Value<String>? detail,
    Value<DateTime>? createdAt,
    Value<bool>? seen,
  }) {
    return AnnouncementsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      animeId: animeId ?? this.animeId,
      relatedAnimeId: relatedAnimeId ?? this.relatedAnimeId,
      detail: detail ?? this.detail,
      createdAt: createdAt ?? this.createdAt,
      seen: seen ?? this.seen,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AnnouncementsTable.$converterkind.toSql(kind.value),
      );
    }
    if (animeId.present) {
      map['anime_id'] = Variable<int>(animeId.value);
    }
    if (relatedAnimeId.present) {
      map['related_anime_id'] = Variable<int>(relatedAnimeId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('animeId: $animeId, ')
          ..write('relatedAnimeId: $relatedAnimeId, ')
          ..write('detail: $detail, ')
          ..write('createdAt: $createdAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementSnapshotTable extends AnnouncementSnapshot
    with TableInfo<$AnnouncementSnapshotTable, SnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementSnapshotTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _animeIdMeta = const VerificationMeta(
    'animeId',
  );
  @override
  late final GeneratedColumn<int> animeId = GeneratedColumn<int>(
    'anime_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonYearMeta = const VerificationMeta(
    'seasonYear',
  );
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
    'season_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Season?, String> season =
      GeneratedColumn<String>(
        'season',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Season?>($AnnouncementSnapshotTable.$converterseasonn);
  @override
  List<GeneratedColumn> get $columns => [animeId, seasonYear, season];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcement_snapshot';
  @override
  VerificationContext validateIntegrity(
    Insertable<SnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anime_id')) {
      context.handle(
        _animeIdMeta,
        animeId.isAcceptableOrUnknown(data['anime_id']!, _animeIdMeta),
      );
    }
    if (data.containsKey('season_year')) {
      context.handle(
        _seasonYearMeta,
        seasonYear.isAcceptableOrUnknown(data['season_year']!, _seasonYearMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {animeId};
  @override
  SnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SnapshotRow(
      animeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anime_id'],
      )!,
      seasonYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_year'],
      ),
      season: $AnnouncementSnapshotTable.$converterseasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}season'],
        ),
      ),
    );
  }

  @override
  $AnnouncementSnapshotTable createAlias(String alias) {
    return $AnnouncementSnapshotTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Season, String, String> $converterseason =
      const EnumNameConverter<Season>(Season.values);
  static JsonTypeConverter2<Season?, String?, String?> $converterseasonn =
      JsonTypeConverter2.asNullable($converterseason);
}

class SnapshotRow extends DataClass implements Insertable<SnapshotRow> {
  final int animeId;
  final int? seasonYear;
  final Season? season;
  const SnapshotRow({required this.animeId, this.seasonYear, this.season});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anime_id'] = Variable<int>(animeId);
    if (!nullToAbsent || seasonYear != null) {
      map['season_year'] = Variable<int>(seasonYear);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<String>(
        $AnnouncementSnapshotTable.$converterseasonn.toSql(season),
      );
    }
    return map;
  }

  AnnouncementSnapshotCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementSnapshotCompanion(
      animeId: Value(animeId),
      seasonYear: seasonYear == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonYear),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
    );
  }

  factory SnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SnapshotRow(
      animeId: serializer.fromJson<int>(json['animeId']),
      seasonYear: serializer.fromJson<int?>(json['seasonYear']),
      season: $AnnouncementSnapshotTable.$converterseasonn.fromJson(
        serializer.fromJson<String?>(json['season']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'animeId': serializer.toJson<int>(animeId),
      'seasonYear': serializer.toJson<int?>(seasonYear),
      'season': serializer.toJson<String?>(
        $AnnouncementSnapshotTable.$converterseasonn.toJson(season),
      ),
    };
  }

  SnapshotRow copyWith({
    int? animeId,
    Value<int?> seasonYear = const Value.absent(),
    Value<Season?> season = const Value.absent(),
  }) => SnapshotRow(
    animeId: animeId ?? this.animeId,
    seasonYear: seasonYear.present ? seasonYear.value : this.seasonYear,
    season: season.present ? season.value : this.season,
  );
  SnapshotRow copyWithCompanion(AnnouncementSnapshotCompanion data) {
    return SnapshotRow(
      animeId: data.animeId.present ? data.animeId.value : this.animeId,
      seasonYear: data.seasonYear.present
          ? data.seasonYear.value
          : this.seasonYear,
      season: data.season.present ? data.season.value : this.season,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotRow(')
          ..write('animeId: $animeId, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('season: $season')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(animeId, seasonYear, season);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SnapshotRow &&
          other.animeId == this.animeId &&
          other.seasonYear == this.seasonYear &&
          other.season == this.season);
}

class AnnouncementSnapshotCompanion extends UpdateCompanion<SnapshotRow> {
  final Value<int> animeId;
  final Value<int?> seasonYear;
  final Value<Season?> season;
  const AnnouncementSnapshotCompanion({
    this.animeId = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.season = const Value.absent(),
  });
  AnnouncementSnapshotCompanion.insert({
    this.animeId = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.season = const Value.absent(),
  });
  static Insertable<SnapshotRow> custom({
    Expression<int>? animeId,
    Expression<int>? seasonYear,
    Expression<String>? season,
  }) {
    return RawValuesInsertable({
      if (animeId != null) 'anime_id': animeId,
      if (seasonYear != null) 'season_year': seasonYear,
      if (season != null) 'season': season,
    });
  }

  AnnouncementSnapshotCompanion copyWith({
    Value<int>? animeId,
    Value<int?>? seasonYear,
    Value<Season?>? season,
  }) {
    return AnnouncementSnapshotCompanion(
      animeId: animeId ?? this.animeId,
      seasonYear: seasonYear ?? this.seasonYear,
      season: season ?? this.season,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (animeId.present) {
      map['anime_id'] = Variable<int>(animeId.value);
    }
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (season.present) {
      map['season'] = Variable<String>(
        $AnnouncementSnapshotTable.$converterseasonn.toSql(season.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementSnapshotCompanion(')
          ..write('animeId: $animeId, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('season: $season')
          ..write(')'))
        .toString();
  }
}

class $AnimeDetailsCacheTable extends AnimeDetailsCache
    with TableInfo<$AnimeDetailsCacheTable, AnimeDetailsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnimeDetailsCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _animeIdMeta = const VerificationMeta(
    'animeId',
  );
  @override
  late final GeneratedColumn<int> animeId = GeneratedColumn<int>(
    'anime_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [animeId, json, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anime_details_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnimeDetailsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anime_id')) {
      context.handle(
        _animeIdMeta,
        animeId.isAcceptableOrUnknown(data['anime_id']!, _animeIdMeta),
      );
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {animeId};
  @override
  AnimeDetailsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnimeDetailsRow(
      animeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anime_id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $AnimeDetailsCacheTable createAlias(String alias) {
    return $AnimeDetailsCacheTable(attachedDatabase, alias);
  }
}

class AnimeDetailsRow extends DataClass implements Insertable<AnimeDetailsRow> {
  final int animeId;
  final String json;
  final DateTime fetchedAt;
  const AnimeDetailsRow({
    required this.animeId,
    required this.json,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anime_id'] = Variable<int>(animeId);
    map['json'] = Variable<String>(json);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  AnimeDetailsCacheCompanion toCompanion(bool nullToAbsent) {
    return AnimeDetailsCacheCompanion(
      animeId: Value(animeId),
      json: Value(json),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AnimeDetailsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnimeDetailsRow(
      animeId: serializer.fromJson<int>(json['animeId']),
      json: serializer.fromJson<String>(json['json']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'animeId': serializer.toJson<int>(animeId),
      'json': serializer.toJson<String>(json),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AnimeDetailsRow copyWith({int? animeId, String? json, DateTime? fetchedAt}) =>
      AnimeDetailsRow(
        animeId: animeId ?? this.animeId,
        json: json ?? this.json,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  AnimeDetailsRow copyWithCompanion(AnimeDetailsCacheCompanion data) {
    return AnimeDetailsRow(
      animeId: data.animeId.present ? data.animeId.value : this.animeId,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnimeDetailsRow(')
          ..write('animeId: $animeId, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(animeId, json, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnimeDetailsRow &&
          other.animeId == this.animeId &&
          other.json == this.json &&
          other.fetchedAt == this.fetchedAt);
}

class AnimeDetailsCacheCompanion extends UpdateCompanion<AnimeDetailsRow> {
  final Value<int> animeId;
  final Value<String> json;
  final Value<DateTime> fetchedAt;
  const AnimeDetailsCacheCompanion({
    this.animeId = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  AnimeDetailsCacheCompanion.insert({
    this.animeId = const Value.absent(),
    required String json,
    required DateTime fetchedAt,
  }) : json = Value(json),
       fetchedAt = Value(fetchedAt);
  static Insertable<AnimeDetailsRow> custom({
    Expression<int>? animeId,
    Expression<String>? json,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (animeId != null) 'anime_id': animeId,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  AnimeDetailsCacheCompanion copyWith({
    Value<int>? animeId,
    Value<String>? json,
    Value<DateTime>? fetchedAt,
  }) {
    return AnimeDetailsCacheCompanion(
      animeId: animeId ?? this.animeId,
      json: json ?? this.json,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (animeId.present) {
      map['anime_id'] = Variable<int>(animeId.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnimeDetailsCacheCompanion(')
          ..write('animeId: $animeId, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $KeyValuesTable extends KeyValues
    with TableInfo<$KeyValuesTable, KeyValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KeyValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyValue(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KeyValuesTable createAlias(String alias) {
    return $KeyValuesTable(attachedDatabase, alias);
  }
}

class KeyValue extends DataClass implements Insertable<KeyValue> {
  final String key;
  final String value;
  const KeyValue({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KeyValuesCompanion toCompanion(bool nullToAbsent) {
    return KeyValuesCompanion(key: Value(key), value: Value(value));
  }

  factory KeyValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyValue(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KeyValue copyWith({String? key, String? value}) =>
      KeyValue(key: key ?? this.key, value: value ?? this.value);
  KeyValue copyWithCompanion(KeyValuesCompanion data) {
    return KeyValue(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyValue(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyValue && other.key == this.key && other.value == this.value);
}

class KeyValuesCompanion extends UpdateCompanion<KeyValue> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KeyValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KeyValue> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyValuesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KeyValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AnimesTable animes = $AnimesTable(this);
  late final $ListEntriesTable listEntries = $ListEntriesTable(this);
  late final $AnnouncementsTable announcements = $AnnouncementsTable(this);
  late final $AnnouncementSnapshotTable announcementSnapshot =
      $AnnouncementSnapshotTable(this);
  late final $AnimeDetailsCacheTable animeDetailsCache =
      $AnimeDetailsCacheTable(this);
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    animes,
    listEntries,
    announcements,
    announcementSnapshot,
    animeDetailsCache,
    keyValues,
  ];
}

typedef $$AnimesTableCreateCompanionBuilder = AnimesCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> englishTitle,
  Value<String?> imageUrl,
  Value<String?> mediaType,
  Value<AiringStatus?> airingStatus,
  Value<int?> numEpisodes,
  Value<int?> seasonYear,
  Value<Season?> season,
  Value<String?> startDate,
  Value<double?> mean,
  Value<List<String>> genres,
  Value<int?> members,
  required DateTime fetchedAt,
});
typedef $$AnimesTableUpdateCompanionBuilder = AnimesCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> englishTitle,
  Value<String?> imageUrl,
  Value<String?> mediaType,
  Value<AiringStatus?> airingStatus,
  Value<int?> numEpisodes,
  Value<int?> seasonYear,
  Value<Season?> season,
  Value<String?> startDate,
  Value<double?> mean,
  Value<List<String>> genres,
  Value<int?> members,
  Value<DateTime> fetchedAt,
});

final class $$AnimesTableReferences
    extends BaseReferences<_$AppDatabase, $AnimesTable, AnimeRow> {
  $$AnimesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ListEntriesTable, List<ListEntry>>
  _listEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.listEntries,
    aliasName: 'animes__id__list_entries__anime_id',
  );

  $$ListEntriesTableProcessedTableManager get listEntriesRefs {
    final manager = $$ListEntriesTableTableManager(
      $_db,
      $_db.listEntries,
    ).filter((f) => f.animeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnnouncementsTable, List<Announcement>>
  _announcementsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.announcements,
    aliasName: 'animes__id__announcements__anime_id',
  );

  $$AnnouncementsTableProcessedTableManager get announcements {
    final manager = $$AnnouncementsTableTableManager(
      $_db,
      $_db.announcements,
    ).filter((f) => f.animeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_announcementsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnnouncementsTable, List<Announcement>>
  _sequelAnnouncementsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.announcements,
    aliasName: 'animes__id__announcements__related_anime_id',
  );

  $$AnnouncementsTableProcessedTableManager get sequelAnnouncements {
    final manager = $$AnnouncementsTableTableManager(
      $_db,
      $_db.announcements,
    ).filter((f) => f.relatedAnimeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sequelAnnouncementsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AnimesTableFilterComposer
    extends Composer<_$AppDatabase, $AnimesTable> {
  $$AnimesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishTitle => $composableBuilder(
    column: $table.englishTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AiringStatus?, AiringStatus, String>
  get airingStatus => $composableBuilder(
    column: $table.airingStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get numEpisodes => $composableBuilder(
    column: $table.numEpisodes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Season?, Season, String> get season =>
      $composableBuilder(
        column: $table.season,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mean => $composableBuilder(
    column: $table.mean,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get members => $composableBuilder(
    column: $table.members,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> listEntriesRefs(
    Expression<bool> Function($$ListEntriesTableFilterComposer f) f,
  ) {
    final $$ListEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listEntries,
      getReferencedColumn: (t) => t.animeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListEntriesTableFilterComposer(
            $db: $db,
            $table: $db.listEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> announcements(
    Expression<bool> Function($$AnnouncementsTableFilterComposer f) f,
  ) {
    final $$AnnouncementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.announcements,
      getReferencedColumn: (t) => t.animeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnouncementsTableFilterComposer(
            $db: $db,
            $table: $db.announcements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sequelAnnouncements(
    Expression<bool> Function($$AnnouncementsTableFilterComposer f) f,
  ) {
    final $$AnnouncementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.announcements,
      getReferencedColumn: (t) => t.relatedAnimeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnouncementsTableFilterComposer(
            $db: $db,
            $table: $db.announcements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnimesTableOrderingComposer
    extends Composer<_$AppDatabase, $AnimesTable> {
  $$AnimesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishTitle => $composableBuilder(
    column: $table.englishTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get airingStatus => $composableBuilder(
    column: $table.airingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numEpisodes => $composableBuilder(
    column: $table.numEpisodes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mean => $composableBuilder(
    column: $table.mean,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get members => $composableBuilder(
    column: $table.members,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnimesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnimesTable> {
  $$AnimesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get englishTitle => $composableBuilder(
    column: $table.englishTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AiringStatus?, String> get airingStatus =>
      $composableBuilder(
        column: $table.airingStatus,
        builder: (column) => column,
      );

  GeneratedColumn<int> get numEpisodes => $composableBuilder(
    column: $table.numEpisodes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Season?, String> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<double> get mean =>
      $composableBuilder(column: $table.mean, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<int> get members =>
      $composableBuilder(column: $table.members, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  Expression<T> listEntriesRefs<T extends Object>(
    Expression<T> Function($$ListEntriesTableAnnotationComposer a) f,
  ) {
    final $$ListEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listEntries,
      getReferencedColumn: (t) => t.animeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.listEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> announcements<T extends Object>(
    Expression<T> Function($$AnnouncementsTableAnnotationComposer a) f,
  ) {
    final $$AnnouncementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.announcements,
      getReferencedColumn: (t) => t.animeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnouncementsTableAnnotationComposer(
            $db: $db,
            $table: $db.announcements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sequelAnnouncements<T extends Object>(
    Expression<T> Function($$AnnouncementsTableAnnotationComposer a) f,
  ) {
    final $$AnnouncementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.announcements,
      getReferencedColumn: (t) => t.relatedAnimeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnnouncementsTableAnnotationComposer(
            $db: $db,
            $table: $db.announcements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnimesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnimesTable,
          AnimeRow,
          $$AnimesTableFilterComposer,
          $$AnimesTableOrderingComposer,
          $$AnimesTableAnnotationComposer,
          $$AnimesTableCreateCompanionBuilder,
          $$AnimesTableUpdateCompanionBuilder,
          (AnimeRow, $$AnimesTableReferences),
          AnimeRow,
          PrefetchHooks Function({
            bool listEntriesRefs,
            bool announcements,
            bool sequelAnnouncements,
          })
        > {
  $$AnimesTableTableManager(_$AppDatabase db, $AnimesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnimesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnimesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnimesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> englishTitle = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<AiringStatus?> airingStatus = const Value.absent(),
                Value<int?> numEpisodes = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<Season?> season = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<double?> mean = const Value.absent(),
                Value<List<String>> genres = const Value.absent(),
                Value<int?> members = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => AnimesCompanion(
                id: id,
                title: title,
                englishTitle: englishTitle,
                imageUrl: imageUrl,
                mediaType: mediaType,
                airingStatus: airingStatus,
                numEpisodes: numEpisodes,
                seasonYear: seasonYear,
                season: season,
                startDate: startDate,
                mean: mean,
                genres: genres,
                members: members,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> englishTitle = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<AiringStatus?> airingStatus = const Value.absent(),
                Value<int?> numEpisodes = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<Season?> season = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<double?> mean = const Value.absent(),
                Value<List<String>> genres = const Value.absent(),
                Value<int?> members = const Value.absent(),
                required DateTime fetchedAt,
              }) => AnimesCompanion.insert(
                id: id,
                title: title,
                englishTitle: englishTitle,
                imageUrl: imageUrl,
                mediaType: mediaType,
                airingStatus: airingStatus,
                numEpisodes: numEpisodes,
                seasonYear: seasonYear,
                season: season,
                startDate: startDate,
                mean: mean,
                genres: genres,
                members: members,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnimesTable, AnimeRow>(table),
                  $$AnimesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                listEntriesRefs = false,
                announcements = false,
                sequelAnnouncements = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (listEntriesRefs) db.listEntries,
                    if (announcements) db.announcements,
                    if (sequelAnnouncements) db.announcements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (listEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          AnimeRow,
                          $AnimesTable,
                          ListEntry,
                          $ListEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnimesTableReferences
                              ._listEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnimesTableReferences(
                                db,
                                table,
                                p0,
                              ).listEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'anime_id',
                          typedResults: items,
                        ),
                      if (announcements)
                        await $_getPrefetchedDataByColumns<
                          AnimeRow,
                          $AnimesTable,
                          Announcement,
                          $AnnouncementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnimesTableReferences
                              ._announcementsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnimesTableReferences(
                                db,
                                table,
                                p0,
                              ).announcements,
                          currentColumn: 'id',
                          referencedColumn: 'anime_id',
                          typedResults: items,
                        ),
                      if (sequelAnnouncements)
                        await $_getPrefetchedDataByColumns<
                          AnimeRow,
                          $AnimesTable,
                          Announcement,
                          $AnnouncementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnimesTableReferences
                              ._sequelAnnouncementsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnimesTableReferences(
                                db,
                                table,
                                p0,
                              ).sequelAnnouncements,
                          currentColumn: 'id',
                          referencedColumn: 'related_anime_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AnimesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnimesTable,
      AnimeRow,
      $$AnimesTableFilterComposer,
      $$AnimesTableOrderingComposer,
      $$AnimesTableAnnotationComposer,
      $$AnimesTableCreateCompanionBuilder,
      $$AnimesTableUpdateCompanionBuilder,
      (AnimeRow, $$AnimesTableReferences),
      AnimeRow,
      PrefetchHooks Function({
        bool listEntriesRefs,
        bool announcements,
        bool sequelAnnouncements,
      })
    >;
typedef $$ListEntriesTableCreateCompanionBuilder =
    ListEntriesCompanion Function({
      Value<int> animeId,
      required ListStatus status,
      Value<int> score,
      Value<int> episodesWatched,
      Value<bool> isRewatching,
      required DateTime updatedAt,
      Value<bool> pendingSync,
      Value<bool> deleted,
    });
typedef $$ListEntriesTableUpdateCompanionBuilder =
    ListEntriesCompanion Function({
      Value<int> animeId,
      Value<ListStatus> status,
      Value<int> score,
      Value<int> episodesWatched,
      Value<bool> isRewatching,
      Value<DateTime> updatedAt,
      Value<bool> pendingSync,
      Value<bool> deleted,
    });

final class $$ListEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $ListEntriesTable, ListEntry> {
  $$ListEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnimesTable _animeIdTable(_$AppDatabase db) =>
      db.animes.createAlias('list_entries__anime_id__animes__id');

  $$AnimesTableProcessedTableManager get animeId {
    final $_column = $_itemColumn<int>('anime_id')!;

    final manager = $$AnimesTableTableManager(
      $_db,
      $_db.animes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_animeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ListEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ListEntriesTable> {
  $$ListEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<ListStatus, ListStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodesWatched => $composableBuilder(
    column: $table.episodesWatched,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRewatching => $composableBuilder(
    column: $table.isRewatching,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  $$AnimesTableFilterComposer get animeId {
    final $$AnimesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableFilterComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ListEntriesTable> {
  $$ListEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodesWatched => $composableBuilder(
    column: $table.episodesWatched,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRewatching => $composableBuilder(
    column: $table.isRewatching,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnimesTableOrderingComposer get animeId {
    final $$AnimesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableOrderingComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListEntriesTable> {
  $$ListEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<ListStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get episodesWatched => $composableBuilder(
    column: $table.episodesWatched,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRewatching => $composableBuilder(
    column: $table.isRewatching,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  $$AnimesTableAnnotationComposer get animeId {
    final $$AnimesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableAnnotationComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListEntriesTable,
          ListEntry,
          $$ListEntriesTableFilterComposer,
          $$ListEntriesTableOrderingComposer,
          $$ListEntriesTableAnnotationComposer,
          $$ListEntriesTableCreateCompanionBuilder,
          $$ListEntriesTableUpdateCompanionBuilder,
          (ListEntry, $$ListEntriesTableReferences),
          ListEntry,
          PrefetchHooks Function({bool animeId})
        > {
  $$ListEntriesTableTableManager(_$AppDatabase db, $ListEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                Value<ListStatus> status = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> episodesWatched = const Value.absent(),
                Value<bool> isRewatching = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
              }) => ListEntriesCompanion(
                animeId: animeId,
                status: status,
                score: score,
                episodesWatched: episodesWatched,
                isRewatching: isRewatching,
                updatedAt: updatedAt,
                pendingSync: pendingSync,
                deleted: deleted,
              ),
          createCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                required ListStatus status,
                Value<int> score = const Value.absent(),
                Value<int> episodesWatched = const Value.absent(),
                Value<bool> isRewatching = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> pendingSync = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
              }) => ListEntriesCompanion.insert(
                animeId: animeId,
                status: status,
                score: score,
                episodesWatched: episodesWatched,
                isRewatching: isRewatching,
                updatedAt: updatedAt,
                pendingSync: pendingSync,
                deleted: deleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListEntriesTable, ListEntry>(table),
                  $$ListEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({animeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (animeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.animeId,
                        referencedTable: $$ListEntriesTableReferences
                            ._animeIdTable(db),
                        referencedColumn: $$ListEntriesTableReferences
                            ._animeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ListEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListEntriesTable,
      ListEntry,
      $$ListEntriesTableFilterComposer,
      $$ListEntriesTableOrderingComposer,
      $$ListEntriesTableAnnotationComposer,
      $$ListEntriesTableCreateCompanionBuilder,
      $$ListEntriesTableUpdateCompanionBuilder,
      (ListEntry, $$ListEntriesTableReferences),
      ListEntry,
      PrefetchHooks Function({bool animeId})
    >;
typedef $$AnnouncementsTableCreateCompanionBuilder =
    AnnouncementsCompanion Function({
      Value<int> id,
      required AnnouncementKind kind,
      required int animeId,
      Value<int?> relatedAnimeId,
      required String detail,
      required DateTime createdAt,
      Value<bool> seen,
    });
typedef $$AnnouncementsTableUpdateCompanionBuilder =
    AnnouncementsCompanion Function({
      Value<int> id,
      Value<AnnouncementKind> kind,
      Value<int> animeId,
      Value<int?> relatedAnimeId,
      Value<String> detail,
      Value<DateTime> createdAt,
      Value<bool> seen,
    });

final class $$AnnouncementsTableReferences
    extends BaseReferences<_$AppDatabase, $AnnouncementsTable, Announcement> {
  $$AnnouncementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AnimesTable _animeIdTable(_$AppDatabase db) =>
      db.animes.createAlias('announcements__anime_id__animes__id');

  $$AnimesTableProcessedTableManager get animeId {
    final $_column = $_itemColumn<int>('anime_id')!;

    final manager = $$AnimesTableTableManager(
      $_db,
      $_db.animes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_animeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AnimesTable _relatedAnimeIdTable(_$AppDatabase db) =>
      db.animes.createAlias('announcements__related_anime_id__animes__id');

  $$AnimesTableProcessedTableManager? get relatedAnimeId {
    final $_column = $_itemColumn<int>('related_anime_id');
    if ($_column == null) return null;
    final manager = $$AnimesTableTableManager(
      $_db,
      $_db.animes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_relatedAnimeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnnouncementsTableFilterComposer
    extends Composer<_$AppDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnnouncementKind, AnnouncementKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );

  $$AnimesTableFilterComposer get animeId {
    final $$AnimesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableFilterComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnimesTableFilterComposer get relatedAnimeId {
    final $$AnimesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relatedAnimeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableFilterComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnouncementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnimesTableOrderingComposer get animeId {
    final $$AnimesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableOrderingComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnimesTableOrderingComposer get relatedAnimeId {
    final $$AnimesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relatedAnimeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableOrderingComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnouncementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnnouncementsTable> {
  $$AnnouncementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AnnouncementKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);

  $$AnimesTableAnnotationComposer get animeId {
    final $$AnimesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.animeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableAnnotationComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AnimesTableAnnotationComposer get relatedAnimeId {
    final $$AnimesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.relatedAnimeId,
      referencedTable: $db.animes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnimesTableAnnotationComposer(
            $db: $db,
            $table: $db.animes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnnouncementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnnouncementsTable,
          Announcement,
          $$AnnouncementsTableFilterComposer,
          $$AnnouncementsTableOrderingComposer,
          $$AnnouncementsTableAnnotationComposer,
          $$AnnouncementsTableCreateCompanionBuilder,
          $$AnnouncementsTableUpdateCompanionBuilder,
          (Announcement, $$AnnouncementsTableReferences),
          Announcement,
          PrefetchHooks Function({bool animeId, bool relatedAnimeId})
        > {
  $$AnnouncementsTableTableManager(_$AppDatabase db, $AnnouncementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnouncementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AnnouncementKind> kind = const Value.absent(),
                Value<int> animeId = const Value.absent(),
                Value<int?> relatedAnimeId = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> seen = const Value.absent(),
              }) => AnnouncementsCompanion(
                id: id,
                kind: kind,
                animeId: animeId,
                relatedAnimeId: relatedAnimeId,
                detail: detail,
                createdAt: createdAt,
                seen: seen,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required AnnouncementKind kind,
                required int animeId,
                Value<int?> relatedAnimeId = const Value.absent(),
                required String detail,
                required DateTime createdAt,
                Value<bool> seen = const Value.absent(),
              }) => AnnouncementsCompanion.insert(
                id: id,
                kind: kind,
                animeId: animeId,
                relatedAnimeId: relatedAnimeId,
                detail: detail,
                createdAt: createdAt,
                seen: seen,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnouncementsTable, Announcement>(table),
                  $$AnnouncementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({animeId = false, relatedAnimeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (animeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.animeId,
                        referencedTable: $$AnnouncementsTableReferences
                            ._animeIdTable(db),
                        referencedColumn: $$AnnouncementsTableReferences
                            ._animeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (relatedAnimeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.relatedAnimeId,
                        referencedTable: $$AnnouncementsTableReferences
                            ._relatedAnimeIdTable(db),
                        referencedColumn: $$AnnouncementsTableReferences
                            ._relatedAnimeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnnouncementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnnouncementsTable,
      Announcement,
      $$AnnouncementsTableFilterComposer,
      $$AnnouncementsTableOrderingComposer,
      $$AnnouncementsTableAnnotationComposer,
      $$AnnouncementsTableCreateCompanionBuilder,
      $$AnnouncementsTableUpdateCompanionBuilder,
      (Announcement, $$AnnouncementsTableReferences),
      Announcement,
      PrefetchHooks Function({bool animeId, bool relatedAnimeId})
    >;
typedef $$AnnouncementSnapshotTableCreateCompanionBuilder =
    AnnouncementSnapshotCompanion Function({
      Value<int> animeId,
      Value<int?> seasonYear,
      Value<Season?> season,
    });
typedef $$AnnouncementSnapshotTableUpdateCompanionBuilder =
    AnnouncementSnapshotCompanion Function({
      Value<int> animeId,
      Value<int?> seasonYear,
      Value<Season?> season,
    });

class $$AnnouncementSnapshotTableFilterComposer
    extends Composer<_$AppDatabase, $AnnouncementSnapshotTable> {
  $$AnnouncementSnapshotTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get animeId => $composableBuilder(
    column: $table.animeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Season?, Season, String> get season =>
      $composableBuilder(
        column: $table.season,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AnnouncementSnapshotTableOrderingComposer
    extends Composer<_$AppDatabase, $AnnouncementSnapshotTable> {
  $$AnnouncementSnapshotTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get animeId => $composableBuilder(
    column: $table.animeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnouncementSnapshotTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnnouncementSnapshotTable> {
  $$AnnouncementSnapshotTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get animeId =>
      $composableBuilder(column: $table.animeId, builder: (column) => column);

  GeneratedColumn<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Season?, String> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);
}

class $$AnnouncementSnapshotTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnnouncementSnapshotTable,
          SnapshotRow,
          $$AnnouncementSnapshotTableFilterComposer,
          $$AnnouncementSnapshotTableOrderingComposer,
          $$AnnouncementSnapshotTableAnnotationComposer,
          $$AnnouncementSnapshotTableCreateCompanionBuilder,
          $$AnnouncementSnapshotTableUpdateCompanionBuilder,
          (
            SnapshotRow,
            BaseReferences<
              _$AppDatabase,
              $AnnouncementSnapshotTable,
              SnapshotRow
            >,
          ),
          SnapshotRow,
          PrefetchHooks Function()
        > {
  $$AnnouncementSnapshotTableTableManager(
    _$AppDatabase db,
    $AnnouncementSnapshotTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementSnapshotTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementSnapshotTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AnnouncementSnapshotTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<Season?> season = const Value.absent(),
              }) => AnnouncementSnapshotCompanion(
                animeId: animeId,
                seasonYear: seasonYear,
                season: season,
              ),
          createCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<Season?> season = const Value.absent(),
              }) => AnnouncementSnapshotCompanion.insert(
                animeId: animeId,
                seasonYear: seasonYear,
                season: season,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnouncementSnapshotTable, SnapshotRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AnnouncementSnapshotTable,
                    SnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnouncementSnapshotTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnnouncementSnapshotTable,
      SnapshotRow,
      $$AnnouncementSnapshotTableFilterComposer,
      $$AnnouncementSnapshotTableOrderingComposer,
      $$AnnouncementSnapshotTableAnnotationComposer,
      $$AnnouncementSnapshotTableCreateCompanionBuilder,
      $$AnnouncementSnapshotTableUpdateCompanionBuilder,
      (
        SnapshotRow,
        BaseReferences<_$AppDatabase, $AnnouncementSnapshotTable, SnapshotRow>,
      ),
      SnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$AnimeDetailsCacheTableCreateCompanionBuilder =
    AnimeDetailsCacheCompanion Function({
      Value<int> animeId,
      required String json,
      required DateTime fetchedAt,
    });
typedef $$AnimeDetailsCacheTableUpdateCompanionBuilder =
    AnimeDetailsCacheCompanion Function({
      Value<int> animeId,
      Value<String> json,
      Value<DateTime> fetchedAt,
    });

class $$AnimeDetailsCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AnimeDetailsCacheTable> {
  $$AnimeDetailsCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get animeId => $composableBuilder(
    column: $table.animeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnimeDetailsCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AnimeDetailsCacheTable> {
  $$AnimeDetailsCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get animeId => $composableBuilder(
    column: $table.animeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnimeDetailsCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnimeDetailsCacheTable> {
  $$AnimeDetailsCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get animeId =>
      $composableBuilder(column: $table.animeId, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$AnimeDetailsCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnimeDetailsCacheTable,
          AnimeDetailsRow,
          $$AnimeDetailsCacheTableFilterComposer,
          $$AnimeDetailsCacheTableOrderingComposer,
          $$AnimeDetailsCacheTableAnnotationComposer,
          $$AnimeDetailsCacheTableCreateCompanionBuilder,
          $$AnimeDetailsCacheTableUpdateCompanionBuilder,
          (
            AnimeDetailsRow,
            BaseReferences<
              _$AppDatabase,
              $AnimeDetailsCacheTable,
              AnimeDetailsRow
            >,
          ),
          AnimeDetailsRow,
          PrefetchHooks Function()
        > {
  $$AnimeDetailsCacheTableTableManager(
    _$AppDatabase db,
    $AnimeDetailsCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnimeDetailsCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnimeDetailsCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnimeDetailsCacheTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => AnimeDetailsCacheCompanion(
                animeId: animeId,
                json: json,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> animeId = const Value.absent(),
                required String json,
                required DateTime fetchedAt,
              }) => AnimeDetailsCacheCompanion.insert(
                animeId: animeId,
                json: json,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnimeDetailsCacheTable, AnimeDetailsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AnimeDetailsCacheTable,
                    AnimeDetailsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnimeDetailsCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnimeDetailsCacheTable,
      AnimeDetailsRow,
      $$AnimeDetailsCacheTableFilterComposer,
      $$AnimeDetailsCacheTableOrderingComposer,
      $$AnimeDetailsCacheTableAnnotationComposer,
      $$AnimeDetailsCacheTableCreateCompanionBuilder,
      $$AnimeDetailsCacheTableUpdateCompanionBuilder,
      (
        AnimeDetailsRow,
        BaseReferences<_$AppDatabase, $AnimeDetailsCacheTable, AnimeDetailsRow>,
      ),
      AnimeDetailsRow,
      PrefetchHooks Function()
    >;
typedef $$KeyValuesTableCreateCompanionBuilder = KeyValuesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KeyValuesTableUpdateCompanionBuilder = KeyValuesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KeyValuesTableFilterComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KeyValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeyValuesTable,
          KeyValue,
          $$KeyValuesTableFilterComposer,
          $$KeyValuesTableOrderingComposer,
          $$KeyValuesTableAnnotationComposer,
          $$KeyValuesTableCreateCompanionBuilder,
          $$KeyValuesTableUpdateCompanionBuilder,
          (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
          KeyValue,
          PrefetchHooks Function()
        > {
  $$KeyValuesTableTableManager(_$AppDatabase db, $KeyValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeyValuesTable, KeyValue>(table),
                  BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeyValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeyValuesTable,
      KeyValue,
      $$KeyValuesTableFilterComposer,
      $$KeyValuesTableOrderingComposer,
      $$KeyValuesTableAnnotationComposer,
      $$KeyValuesTableCreateCompanionBuilder,
      $$KeyValuesTableUpdateCompanionBuilder,
      (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
      KeyValue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AnimesTableTableManager get animes =>
      $$AnimesTableTableManager(_db, _db.animes);
  $$ListEntriesTableTableManager get listEntries =>
      $$ListEntriesTableTableManager(_db, _db.listEntries);
  $$AnnouncementsTableTableManager get announcements =>
      $$AnnouncementsTableTableManager(_db, _db.announcements);
  $$AnnouncementSnapshotTableTableManager get announcementSnapshot =>
      $$AnnouncementSnapshotTableTableManager(_db, _db.announcementSnapshot);
  $$AnimeDetailsCacheTableTableManager get animeDetailsCache =>
      $$AnimeDetailsCacheTableTableManager(_db, _db.animeDetailsCache);
  $$KeyValuesTableTableManager get keyValues =>
      $$KeyValuesTableTableManager(_db, _db.keyValues);
}
