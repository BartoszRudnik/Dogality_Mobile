// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $QuizHistoryTable extends QuizHistory
    with TableInfo<$QuizHistoryTable, QuizHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _breedIdMeta = const VerificationMeta(
    'breedId',
  );
  @override
  late final GeneratedColumn<String> breedId = GeneratedColumn<String>(
    'breed_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchPercentageMeta = const VerificationMeta(
    'matchPercentage',
  );
  @override
  late final GeneratedColumn<int> matchPercentage = GeneratedColumn<int>(
    'match_percentage',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    breedId,
    matchPercentage,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('breed_id')) {
      context.handle(
        _breedIdMeta,
        breedId.isAcceptableOrUnknown(data['breed_id']!, _breedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_breedIdMeta);
    }
    if (data.containsKey('match_percentage')) {
      context.handle(
        _matchPercentageMeta,
        matchPercentage.isAcceptableOrUnknown(
          data['match_percentage']!,
          _matchPercentageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchPercentageMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      breedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_id'],
      )!,
      matchPercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_percentage'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QuizHistoryTable createAlias(String alias) {
    return $QuizHistoryTable(attachedDatabase, alias);
  }
}

class QuizHistoryData extends DataClass implements Insertable<QuizHistoryData> {
  final int id;
  final String breedId;
  final int matchPercentage;
  final DateTime createdAt;
  const QuizHistoryData({
    required this.id,
    required this.breedId,
    required this.matchPercentage,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['breed_id'] = Variable<String>(breedId);
    map['match_percentage'] = Variable<int>(matchPercentage);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QuizHistoryCompanion toCompanion(bool nullToAbsent) {
    return QuizHistoryCompanion(
      id: Value(id),
      breedId: Value(breedId),
      matchPercentage: Value(matchPercentage),
      createdAt: Value(createdAt),
    );
  }

  factory QuizHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizHistoryData(
      id: serializer.fromJson<int>(json['id']),
      breedId: serializer.fromJson<String>(json['breedId']),
      matchPercentage: serializer.fromJson<int>(json['matchPercentage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'breedId': serializer.toJson<String>(breedId),
      'matchPercentage': serializer.toJson<int>(matchPercentage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QuizHistoryData copyWith({
    int? id,
    String? breedId,
    int? matchPercentage,
    DateTime? createdAt,
  }) => QuizHistoryData(
    id: id ?? this.id,
    breedId: breedId ?? this.breedId,
    matchPercentage: matchPercentage ?? this.matchPercentage,
    createdAt: createdAt ?? this.createdAt,
  );
  QuizHistoryData copyWithCompanion(QuizHistoryCompanion data) {
    return QuizHistoryData(
      id: data.id.present ? data.id.value : this.id,
      breedId: data.breedId.present ? data.breedId.value : this.breedId,
      matchPercentage: data.matchPercentage.present
          ? data.matchPercentage.value
          : this.matchPercentage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizHistoryData(')
          ..write('id: $id, ')
          ..write('breedId: $breedId, ')
          ..write('matchPercentage: $matchPercentage, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, breedId, matchPercentage, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizHistoryData &&
          other.id == this.id &&
          other.breedId == this.breedId &&
          other.matchPercentage == this.matchPercentage &&
          other.createdAt == this.createdAt);
}

class QuizHistoryCompanion extends UpdateCompanion<QuizHistoryData> {
  final Value<int> id;
  final Value<String> breedId;
  final Value<int> matchPercentage;
  final Value<DateTime> createdAt;
  const QuizHistoryCompanion({
    this.id = const Value.absent(),
    this.breedId = const Value.absent(),
    this.matchPercentage = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  QuizHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String breedId,
    required int matchPercentage,
    this.createdAt = const Value.absent(),
  }) : breedId = Value(breedId),
       matchPercentage = Value(matchPercentage);
  static Insertable<QuizHistoryData> custom({
    Expression<int>? id,
    Expression<String>? breedId,
    Expression<int>? matchPercentage,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (breedId != null) 'breed_id': breedId,
      if (matchPercentage != null) 'match_percentage': matchPercentage,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  QuizHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? breedId,
    Value<int>? matchPercentage,
    Value<DateTime>? createdAt,
  }) {
    return QuizHistoryCompanion(
      id: id ?? this.id,
      breedId: breedId ?? this.breedId,
      matchPercentage: matchPercentage ?? this.matchPercentage,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (breedId.present) {
      map['breed_id'] = Variable<String>(breedId.value);
    }
    if (matchPercentage.present) {
      map['match_percentage'] = Variable<int>(matchPercentage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizHistoryCompanion(')
          ..write('id: $id, ')
          ..write('breedId: $breedId, ')
          ..write('matchPercentage: $matchPercentage, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $QuizSessionsTable extends QuizSessions
    with TableInfo<$QuizSessionsTable, QuizSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAnswersJsonMeta = const VerificationMeta(
    'userAnswersJson',
  );
  @override
  late final GeneratedColumn<String> userAnswersJson = GeneratedColumn<String>(
    'user_answers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoringVersionMeta = const VerificationMeta(
    'scoringVersion',
  );
  @override
  late final GeneratedColumn<int> scoringVersion = GeneratedColumn<int>(
    'scoring_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    completedAt,
    userAnswersJson,
    scoringVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('user_answers_json')) {
      context.handle(
        _userAnswersJsonMeta,
        userAnswersJson.isAcceptableOrUnknown(
          data['user_answers_json']!,
          _userAnswersJsonMeta,
        ),
      );
    }
    if (data.containsKey('scoring_version')) {
      context.handle(
        _scoringVersionMeta,
        scoringVersion.isAcceptableOrUnknown(
          data['scoring_version']!,
          _scoringVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      userAnswersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answers_json'],
      ),
      scoringVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scoring_version'],
      )!,
    );
  }

  @override
  $QuizSessionsTable createAlias(String alias) {
    return $QuizSessionsTable(attachedDatabase, alias);
  }
}

class QuizSession extends DataClass implements Insertable<QuizSession> {
  final String id;
  final DateTime completedAt;
  final String? userAnswersJson;
  final int scoringVersion;
  const QuizSession({
    required this.id,
    required this.completedAt,
    this.userAnswersJson,
    required this.scoringVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['completed_at'] = Variable<DateTime>(completedAt);
    if (!nullToAbsent || userAnswersJson != null) {
      map['user_answers_json'] = Variable<String>(userAnswersJson);
    }
    map['scoring_version'] = Variable<int>(scoringVersion);
    return map;
  }

  QuizSessionsCompanion toCompanion(bool nullToAbsent) {
    return QuizSessionsCompanion(
      id: Value(id),
      completedAt: Value(completedAt),
      userAnswersJson: userAnswersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswersJson),
      scoringVersion: Value(scoringVersion),
    );
  }

  factory QuizSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizSession(
      id: serializer.fromJson<String>(json['id']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      userAnswersJson: serializer.fromJson<String?>(json['userAnswersJson']),
      scoringVersion: serializer.fromJson<int>(json['scoringVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'userAnswersJson': serializer.toJson<String?>(userAnswersJson),
      'scoringVersion': serializer.toJson<int>(scoringVersion),
    };
  }

  QuizSession copyWith({
    String? id,
    DateTime? completedAt,
    Value<String?> userAnswersJson = const Value.absent(),
    int? scoringVersion,
  }) => QuizSession(
    id: id ?? this.id,
    completedAt: completedAt ?? this.completedAt,
    userAnswersJson: userAnswersJson.present
        ? userAnswersJson.value
        : this.userAnswersJson,
    scoringVersion: scoringVersion ?? this.scoringVersion,
  );
  QuizSession copyWithCompanion(QuizSessionsCompanion data) {
    return QuizSession(
      id: data.id.present ? data.id.value : this.id,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      userAnswersJson: data.userAnswersJson.present
          ? data.userAnswersJson.value
          : this.userAnswersJson,
      scoringVersion: data.scoringVersion.present
          ? data.scoringVersion.value
          : this.scoringVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizSession(')
          ..write('id: $id, ')
          ..write('completedAt: $completedAt, ')
          ..write('userAnswersJson: $userAnswersJson, ')
          ..write('scoringVersion: $scoringVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, completedAt, userAnswersJson, scoringVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizSession &&
          other.id == this.id &&
          other.completedAt == this.completedAt &&
          other.userAnswersJson == this.userAnswersJson &&
          other.scoringVersion == this.scoringVersion);
}

class QuizSessionsCompanion extends UpdateCompanion<QuizSession> {
  final Value<String> id;
  final Value<DateTime> completedAt;
  final Value<String?> userAnswersJson;
  final Value<int> scoringVersion;
  final Value<int> rowid;
  const QuizSessionsCompanion({
    this.id = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.userAnswersJson = const Value.absent(),
    this.scoringVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuizSessionsCompanion.insert({
    required String id,
    required DateTime completedAt,
    this.userAnswersJson = const Value.absent(),
    this.scoringVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       completedAt = Value(completedAt);
  static Insertable<QuizSession> custom({
    Expression<String>? id,
    Expression<DateTime>? completedAt,
    Expression<String>? userAnswersJson,
    Expression<int>? scoringVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (completedAt != null) 'completed_at': completedAt,
      if (userAnswersJson != null) 'user_answers_json': userAnswersJson,
      if (scoringVersion != null) 'scoring_version': scoringVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuizSessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? completedAt,
    Value<String?>? userAnswersJson,
    Value<int>? scoringVersion,
    Value<int>? rowid,
  }) {
    return QuizSessionsCompanion(
      id: id ?? this.id,
      completedAt: completedAt ?? this.completedAt,
      userAnswersJson: userAnswersJson ?? this.userAnswersJson,
      scoringVersion: scoringVersion ?? this.scoringVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (userAnswersJson.present) {
      map['user_answers_json'] = Variable<String>(userAnswersJson.value);
    }
    if (scoringVersion.present) {
      map['scoring_version'] = Variable<int>(scoringVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizSessionsCompanion(')
          ..write('id: $id, ')
          ..write('completedAt: $completedAt, ')
          ..write('userAnswersJson: $userAnswersJson, ')
          ..write('scoringVersion: $scoringVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizMatchesTable extends QuizMatches
    with TableInfo<$QuizMatchesTable, QuizMatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizMatchesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quiz_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _breedIdMeta = const VerificationMeta(
    'breedId',
  );
  @override
  late final GeneratedColumn<String> breedId = GeneratedColumn<String>(
    'breed_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breedNameMeta = const VerificationMeta(
    'breedName',
  );
  @override
  late final GeneratedColumn<String> breedName = GeneratedColumn<String>(
    'breed_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentageMeta = const VerificationMeta(
    'percentage',
  );
  @override
  late final GeneratedColumn<int> percentage = GeneratedColumn<int>(
    'percentage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchReasonsJsonMeta = const VerificationMeta(
    'matchReasonsJson',
  );
  @override
  late final GeneratedColumn<String> matchReasonsJson = GeneratedColumn<String>(
    'match_reasons_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warningsJsonMeta = const VerificationMeta(
    'warningsJson',
  );
  @override
  late final GeneratedColumn<String> warningsJson = GeneratedColumn<String>(
    'warnings_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    breedId,
    breedName,
    imageUrl,
    percentage,
    rank,
    matchReasonsJson,
    warningsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizMatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('breed_id')) {
      context.handle(
        _breedIdMeta,
        breedId.isAcceptableOrUnknown(data['breed_id']!, _breedIdMeta),
      );
    } else if (isInserting) {
      context.missing(_breedIdMeta);
    }
    if (data.containsKey('breed_name')) {
      context.handle(
        _breedNameMeta,
        breedName.isAcceptableOrUnknown(data['breed_name']!, _breedNameMeta),
      );
    } else if (isInserting) {
      context.missing(_breedNameMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_imageUrlMeta);
    }
    if (data.containsKey('percentage')) {
      context.handle(
        _percentageMeta,
        percentage.isAcceptableOrUnknown(data['percentage']!, _percentageMeta),
      );
    } else if (isInserting) {
      context.missing(_percentageMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('match_reasons_json')) {
      context.handle(
        _matchReasonsJsonMeta,
        matchReasonsJson.isAcceptableOrUnknown(
          data['match_reasons_json']!,
          _matchReasonsJsonMeta,
        ),
      );
    }
    if (data.containsKey('warnings_json')) {
      context.handle(
        _warningsJsonMeta,
        warningsJson.isAcceptableOrUnknown(
          data['warnings_json']!,
          _warningsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizMatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizMatche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      breedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_id'],
      )!,
      breedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_name'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      percentage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percentage'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      matchReasonsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_reasons_json'],
      ),
      warningsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warnings_json'],
      ),
    );
  }

  @override
  $QuizMatchesTable createAlias(String alias) {
    return $QuizMatchesTable(attachedDatabase, alias);
  }
}

class QuizMatche extends DataClass implements Insertable<QuizMatche> {
  final int id;
  final String sessionId;
  final String breedId;
  final String breedName;
  final String imageUrl;
  final int percentage;
  final int rank;
  final String? matchReasonsJson;
  final String? warningsJson;
  const QuizMatche({
    required this.id,
    required this.sessionId,
    required this.breedId,
    required this.breedName,
    required this.imageUrl,
    required this.percentage,
    required this.rank,
    this.matchReasonsJson,
    this.warningsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['breed_id'] = Variable<String>(breedId);
    map['breed_name'] = Variable<String>(breedName);
    map['image_url'] = Variable<String>(imageUrl);
    map['percentage'] = Variable<int>(percentage);
    map['rank'] = Variable<int>(rank);
    if (!nullToAbsent || matchReasonsJson != null) {
      map['match_reasons_json'] = Variable<String>(matchReasonsJson);
    }
    if (!nullToAbsent || warningsJson != null) {
      map['warnings_json'] = Variable<String>(warningsJson);
    }
    return map;
  }

  QuizMatchesCompanion toCompanion(bool nullToAbsent) {
    return QuizMatchesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      breedId: Value(breedId),
      breedName: Value(breedName),
      imageUrl: Value(imageUrl),
      percentage: Value(percentage),
      rank: Value(rank),
      matchReasonsJson: matchReasonsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(matchReasonsJson),
      warningsJson: warningsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(warningsJson),
    );
  }

  factory QuizMatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizMatche(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      breedId: serializer.fromJson<String>(json['breedId']),
      breedName: serializer.fromJson<String>(json['breedName']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      percentage: serializer.fromJson<int>(json['percentage']),
      rank: serializer.fromJson<int>(json['rank']),
      matchReasonsJson: serializer.fromJson<String?>(json['matchReasonsJson']),
      warningsJson: serializer.fromJson<String?>(json['warningsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'breedId': serializer.toJson<String>(breedId),
      'breedName': serializer.toJson<String>(breedName),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'percentage': serializer.toJson<int>(percentage),
      'rank': serializer.toJson<int>(rank),
      'matchReasonsJson': serializer.toJson<String?>(matchReasonsJson),
      'warningsJson': serializer.toJson<String?>(warningsJson),
    };
  }

  QuizMatche copyWith({
    int? id,
    String? sessionId,
    String? breedId,
    String? breedName,
    String? imageUrl,
    int? percentage,
    int? rank,
    Value<String?> matchReasonsJson = const Value.absent(),
    Value<String?> warningsJson = const Value.absent(),
  }) => QuizMatche(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    breedId: breedId ?? this.breedId,
    breedName: breedName ?? this.breedName,
    imageUrl: imageUrl ?? this.imageUrl,
    percentage: percentage ?? this.percentage,
    rank: rank ?? this.rank,
    matchReasonsJson: matchReasonsJson.present
        ? matchReasonsJson.value
        : this.matchReasonsJson,
    warningsJson: warningsJson.present ? warningsJson.value : this.warningsJson,
  );
  QuizMatche copyWithCompanion(QuizMatchesCompanion data) {
    return QuizMatche(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      breedId: data.breedId.present ? data.breedId.value : this.breedId,
      breedName: data.breedName.present ? data.breedName.value : this.breedName,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      percentage: data.percentage.present
          ? data.percentage.value
          : this.percentage,
      rank: data.rank.present ? data.rank.value : this.rank,
      matchReasonsJson: data.matchReasonsJson.present
          ? data.matchReasonsJson.value
          : this.matchReasonsJson,
      warningsJson: data.warningsJson.present
          ? data.warningsJson.value
          : this.warningsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizMatche(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('breedId: $breedId, ')
          ..write('breedName: $breedName, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('percentage: $percentage, ')
          ..write('rank: $rank, ')
          ..write('matchReasonsJson: $matchReasonsJson, ')
          ..write('warningsJson: $warningsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    breedId,
    breedName,
    imageUrl,
    percentage,
    rank,
    matchReasonsJson,
    warningsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizMatche &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.breedId == this.breedId &&
          other.breedName == this.breedName &&
          other.imageUrl == this.imageUrl &&
          other.percentage == this.percentage &&
          other.rank == this.rank &&
          other.matchReasonsJson == this.matchReasonsJson &&
          other.warningsJson == this.warningsJson);
}

class QuizMatchesCompanion extends UpdateCompanion<QuizMatche> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String> breedId;
  final Value<String> breedName;
  final Value<String> imageUrl;
  final Value<int> percentage;
  final Value<int> rank;
  final Value<String?> matchReasonsJson;
  final Value<String?> warningsJson;
  const QuizMatchesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.breedId = const Value.absent(),
    this.breedName = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.percentage = const Value.absent(),
    this.rank = const Value.absent(),
    this.matchReasonsJson = const Value.absent(),
    this.warningsJson = const Value.absent(),
  });
  QuizMatchesCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required String breedId,
    required String breedName,
    required String imageUrl,
    required int percentage,
    required int rank,
    this.matchReasonsJson = const Value.absent(),
    this.warningsJson = const Value.absent(),
  }) : sessionId = Value(sessionId),
       breedId = Value(breedId),
       breedName = Value(breedName),
       imageUrl = Value(imageUrl),
       percentage = Value(percentage),
       rank = Value(rank);
  static Insertable<QuizMatche> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? breedId,
    Expression<String>? breedName,
    Expression<String>? imageUrl,
    Expression<int>? percentage,
    Expression<int>? rank,
    Expression<String>? matchReasonsJson,
    Expression<String>? warningsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (breedId != null) 'breed_id': breedId,
      if (breedName != null) 'breed_name': breedName,
      if (imageUrl != null) 'image_url': imageUrl,
      if (percentage != null) 'percentage': percentage,
      if (rank != null) 'rank': rank,
      if (matchReasonsJson != null) 'match_reasons_json': matchReasonsJson,
      if (warningsJson != null) 'warnings_json': warningsJson,
    });
  }

  QuizMatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<String>? breedId,
    Value<String>? breedName,
    Value<String>? imageUrl,
    Value<int>? percentage,
    Value<int>? rank,
    Value<String?>? matchReasonsJson,
    Value<String?>? warningsJson,
  }) {
    return QuizMatchesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      breedId: breedId ?? this.breedId,
      breedName: breedName ?? this.breedName,
      imageUrl: imageUrl ?? this.imageUrl,
      percentage: percentage ?? this.percentage,
      rank: rank ?? this.rank,
      matchReasonsJson: matchReasonsJson ?? this.matchReasonsJson,
      warningsJson: warningsJson ?? this.warningsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (breedId.present) {
      map['breed_id'] = Variable<String>(breedId.value);
    }
    if (breedName.present) {
      map['breed_name'] = Variable<String>(breedName.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (percentage.present) {
      map['percentage'] = Variable<int>(percentage.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (matchReasonsJson.present) {
      map['match_reasons_json'] = Variable<String>(matchReasonsJson.value);
    }
    if (warningsJson.present) {
      map['warnings_json'] = Variable<String>(warningsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizMatchesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('breedId: $breedId, ')
          ..write('breedName: $breedName, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('percentage: $percentage, ')
          ..write('rank: $rank, ')
          ..write('matchReasonsJson: $matchReasonsJson, ')
          ..write('warningsJson: $warningsJson')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $QuizHistoryTable quizHistory = $QuizHistoryTable(this);
  late final $QuizSessionsTable quizSessions = $QuizSessionsTable(this);
  late final $QuizMatchesTable quizMatches = $QuizMatchesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    quizHistory,
    quizSessions,
    quizMatches,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_matches', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$QuizHistoryTableCreateCompanionBuilder =
    QuizHistoryCompanion Function({
      Value<int> id,
      required String breedId,
      required int matchPercentage,
      Value<DateTime> createdAt,
    });
typedef $$QuizHistoryTableUpdateCompanionBuilder =
    QuizHistoryCompanion Function({
      Value<int> id,
      Value<String> breedId,
      Value<int> matchPercentage,
      Value<DateTime> createdAt,
    });

class $$QuizHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $QuizHistoryTable> {
  $$QuizHistoryTableFilterComposer({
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

  ColumnFilters<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchPercentage => $composableBuilder(
    column: $table.matchPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuizHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizHistoryTable> {
  $$QuizHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchPercentage => $composableBuilder(
    column: $table.matchPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizHistoryTable> {
  $$QuizHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get breedId =>
      $composableBuilder(column: $table.breedId, builder: (column) => column);

  GeneratedColumn<int> get matchPercentage => $composableBuilder(
    column: $table.matchPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QuizHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizHistoryTable,
          QuizHistoryData,
          $$QuizHistoryTableFilterComposer,
          $$QuizHistoryTableOrderingComposer,
          $$QuizHistoryTableAnnotationComposer,
          $$QuizHistoryTableCreateCompanionBuilder,
          $$QuizHistoryTableUpdateCompanionBuilder,
          (
            QuizHistoryData,
            BaseReferences<_$AppDatabase, $QuizHistoryTable, QuizHistoryData>,
          ),
          QuizHistoryData,
          PrefetchHooks Function()
        > {
  $$QuizHistoryTableTableManager(_$AppDatabase db, $QuizHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> breedId = const Value.absent(),
                Value<int> matchPercentage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QuizHistoryCompanion(
                id: id,
                breedId: breedId,
                matchPercentage: matchPercentage,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String breedId,
                required int matchPercentage,
                Value<DateTime> createdAt = const Value.absent(),
              }) => QuizHistoryCompanion.insert(
                id: id,
                breedId: breedId,
                matchPercentage: matchPercentage,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizHistoryTable,
      QuizHistoryData,
      $$QuizHistoryTableFilterComposer,
      $$QuizHistoryTableOrderingComposer,
      $$QuizHistoryTableAnnotationComposer,
      $$QuizHistoryTableCreateCompanionBuilder,
      $$QuizHistoryTableUpdateCompanionBuilder,
      (
        QuizHistoryData,
        BaseReferences<_$AppDatabase, $QuizHistoryTable, QuizHistoryData>,
      ),
      QuizHistoryData,
      PrefetchHooks Function()
    >;
typedef $$QuizSessionsTableCreateCompanionBuilder =
    QuizSessionsCompanion Function({
      required String id,
      required DateTime completedAt,
      Value<String?> userAnswersJson,
      Value<int> scoringVersion,
      Value<int> rowid,
    });
typedef $$QuizSessionsTableUpdateCompanionBuilder =
    QuizSessionsCompanion Function({
      Value<String> id,
      Value<DateTime> completedAt,
      Value<String?> userAnswersJson,
      Value<int> scoringVersion,
      Value<int> rowid,
    });

final class $$QuizSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizSessionsTable, QuizSession> {
  $$QuizSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$QuizMatchesTable, List<QuizMatche>>
  _quizMatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.quizMatches,
    aliasName: 'quiz_sessions__id__quiz_matches__session_id',
  );

  $$QuizMatchesTableProcessedTableManager get quizMatchesRefs {
    final manager = $$QuizMatchesTableTableManager(
      $_db,
      $_db.quizMatches,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_quizMatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuizSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswersJson => $composableBuilder(
    column: $table.userAnswersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> quizMatchesRefs(
    Expression<bool> Function($$QuizMatchesTableFilterComposer f) f,
  ) {
    final $$QuizMatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.quizMatches,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizMatchesTableFilterComposer(
            $db: $db,
            $table: $db.quizMatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswersJson => $composableBuilder(
    column: $table.userAnswersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAnswersJson => $composableBuilder(
    column: $table.userAnswersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scoringVersion => $composableBuilder(
    column: $table.scoringVersion,
    builder: (column) => column,
  );

  Expression<T> quizMatchesRefs<T extends Object>(
    Expression<T> Function($$QuizMatchesTableAnnotationComposer a) f,
  ) {
    final $$QuizMatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.quizMatches,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizMatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.quizMatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizSessionsTable,
          QuizSession,
          $$QuizSessionsTableFilterComposer,
          $$QuizSessionsTableOrderingComposer,
          $$QuizSessionsTableAnnotationComposer,
          $$QuizSessionsTableCreateCompanionBuilder,
          $$QuizSessionsTableUpdateCompanionBuilder,
          (QuizSession, $$QuizSessionsTableReferences),
          QuizSession,
          PrefetchHooks Function({bool quizMatchesRefs})
        > {
  $$QuizSessionsTableTableManager(_$AppDatabase db, $QuizSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String?> userAnswersJson = const Value.absent(),
                Value<int> scoringVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizSessionsCompanion(
                id: id,
                completedAt: completedAt,
                userAnswersJson: userAnswersJson,
                scoringVersion: scoringVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime completedAt,
                Value<String?> userAnswersJson = const Value.absent(),
                Value<int> scoringVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizSessionsCompanion.insert(
                id: id,
                completedAt: completedAt,
                userAnswersJson: userAnswersJson,
                scoringVersion: scoringVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({quizMatchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (quizMatchesRefs) db.quizMatches],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (quizMatchesRefs)
                    await $_getPrefetchedData<
                      QuizSession,
                      $QuizSessionsTable,
                      QuizMatche
                    >(
                      currentTable: table,
                      referencedTable: $$QuizSessionsTableReferences
                          ._quizMatchesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QuizSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).quizMatchesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sessionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$QuizSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizSessionsTable,
      QuizSession,
      $$QuizSessionsTableFilterComposer,
      $$QuizSessionsTableOrderingComposer,
      $$QuizSessionsTableAnnotationComposer,
      $$QuizSessionsTableCreateCompanionBuilder,
      $$QuizSessionsTableUpdateCompanionBuilder,
      (QuizSession, $$QuizSessionsTableReferences),
      QuizSession,
      PrefetchHooks Function({bool quizMatchesRefs})
    >;
typedef $$QuizMatchesTableCreateCompanionBuilder =
    QuizMatchesCompanion Function({
      Value<int> id,
      required String sessionId,
      required String breedId,
      required String breedName,
      required String imageUrl,
      required int percentage,
      required int rank,
      Value<String?> matchReasonsJson,
      Value<String?> warningsJson,
    });
typedef $$QuizMatchesTableUpdateCompanionBuilder =
    QuizMatchesCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<String> breedId,
      Value<String> breedName,
      Value<String> imageUrl,
      Value<int> percentage,
      Value<int> rank,
      Value<String?> matchReasonsJson,
      Value<String?> warningsJson,
    });

final class $$QuizMatchesTableReferences
    extends BaseReferences<_$AppDatabase, $QuizMatchesTable, QuizMatche> {
  $$QuizMatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuizSessionsTable _sessionIdTable(_$AppDatabase db) => db.quizSessions
      .createAlias('quiz_matches__session_id__quiz_sessions__id');

  $$QuizSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$QuizSessionsTableTableManager(
      $_db,
      $_db.quizSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuizMatchesTableFilterComposer
    extends Composer<_$AppDatabase, $QuizMatchesTable> {
  $$QuizMatchesTableFilterComposer({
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

  ColumnFilters<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breedName => $composableBuilder(
    column: $table.breedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentage => $composableBuilder(
    column: $table.percentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchReasonsJson => $composableBuilder(
    column: $table.matchReasonsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$QuizSessionsTableFilterComposer get sessionId {
    final $$QuizSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableFilterComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizMatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizMatchesTable> {
  $$QuizMatchesTableOrderingComposer({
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

  ColumnOrderings<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breedName => $composableBuilder(
    column: $table.breedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentage => $composableBuilder(
    column: $table.percentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchReasonsJson => $composableBuilder(
    column: $table.matchReasonsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuizSessionsTableOrderingComposer get sessionId {
    final $$QuizSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizMatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizMatchesTable> {
  $$QuizMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get breedId =>
      $composableBuilder(column: $table.breedId, builder: (column) => column);

  GeneratedColumn<String> get breedName =>
      $composableBuilder(column: $table.breedName, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<int> get percentage => $composableBuilder(
    column: $table.percentage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<String> get matchReasonsJson => $composableBuilder(
    column: $table.matchReasonsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => column,
  );

  $$QuizSessionsTableAnnotationComposer get sessionId {
    final $$QuizSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizMatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizMatchesTable,
          QuizMatche,
          $$QuizMatchesTableFilterComposer,
          $$QuizMatchesTableOrderingComposer,
          $$QuizMatchesTableAnnotationComposer,
          $$QuizMatchesTableCreateCompanionBuilder,
          $$QuizMatchesTableUpdateCompanionBuilder,
          (QuizMatche, $$QuizMatchesTableReferences),
          QuizMatche,
          PrefetchHooks Function({bool sessionId})
        > {
  $$QuizMatchesTableTableManager(_$AppDatabase db, $QuizMatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizMatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizMatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> breedId = const Value.absent(),
                Value<String> breedName = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<int> percentage = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<String?> matchReasonsJson = const Value.absent(),
                Value<String?> warningsJson = const Value.absent(),
              }) => QuizMatchesCompanion(
                id: id,
                sessionId: sessionId,
                breedId: breedId,
                breedName: breedName,
                imageUrl: imageUrl,
                percentage: percentage,
                rank: rank,
                matchReasonsJson: matchReasonsJson,
                warningsJson: warningsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                required String breedId,
                required String breedName,
                required String imageUrl,
                required int percentage,
                required int rank,
                Value<String?> matchReasonsJson = const Value.absent(),
                Value<String?> warningsJson = const Value.absent(),
              }) => QuizMatchesCompanion.insert(
                id: id,
                sessionId: sessionId,
                breedId: breedId,
                breedName: breedName,
                imageUrl: imageUrl,
                percentage: percentage,
                rank: rank,
                matchReasonsJson: matchReasonsJson,
                warningsJson: warningsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizMatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$QuizMatchesTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$QuizMatchesTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$QuizMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizMatchesTable,
      QuizMatche,
      $$QuizMatchesTableFilterComposer,
      $$QuizMatchesTableOrderingComposer,
      $$QuizMatchesTableAnnotationComposer,
      $$QuizMatchesTableCreateCompanionBuilder,
      $$QuizMatchesTableUpdateCompanionBuilder,
      (QuizMatche, $$QuizMatchesTableReferences),
      QuizMatche,
      PrefetchHooks Function({bool sessionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$QuizHistoryTableTableManager get quizHistory =>
      $$QuizHistoryTableTableManager(_db, _db.quizHistory);
  $$QuizSessionsTableTableManager get quizSessions =>
      $$QuizSessionsTableTableManager(_db, _db.quizSessions);
  $$QuizMatchesTableTableManager get quizMatches =>
      $$QuizMatchesTableTableManager(_db, _db.quizMatches);
}
