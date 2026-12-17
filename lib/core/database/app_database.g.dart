// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SymptomLogsTable extends SymptomLogs
    with TableInfo<$SymptomLogsTable, SymptomLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SymptomLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symptomMeta = const VerificationMeta(
    'symptom',
  );
  @override
  late final GeneratedColumn<String> symptom = GeneratedColumn<String>(
    'symptom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _bodySiteMeta = const VerificationMeta(
    'bodySite',
  );
  @override
  late final GeneratedColumn<String> bodySite = GeneratedColumn<String>(
    'body_site',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    symptom,
    severity,
    notes,
    photoId,
    corrections,
    bodySite,
    startedAt,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'symptom_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SymptomLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('symptom')) {
      context.handle(
        _symptomMeta,
        symptom.isAcceptableOrUnknown(data['symptom']!, _symptomMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    if (data.containsKey('body_site')) {
      context.handle(
        _bodySiteMeta,
        bodySite.isAcceptableOrUnknown(data['body_site']!, _bodySiteMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SymptomLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SymptomLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      symptom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
      bodySite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_site'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $SymptomLogsTable createAlias(String alias) {
    return $SymptomLogsTable(attachedDatabase, alias);
  }
}

class SymptomLog extends DataClass implements Insertable<SymptomLog> {
  final String id;
  final DateTime timestamp;
  final String symptom;
  final int severity;
  final String notes;

  /// Attached photo (schema v9), a [PhotoRows] id or null. Photos are
  /// files next to the store; the row is the reference.
  final String? photoId;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;

  /// Body site (schema v16, v34): canonical key like 'head',
  /// 'abdomen', 'joints'; empty when not recorded.
  final String bodySite;

  /// Symptom start/end (schema v16, v34): when the symptom
  /// itself began/ended, distinct from [timestamp] (when it
  /// was logged — backdating moves the log time, these carry
  /// the episode span). Null when not recorded.
  final DateTime? startedAt;
  final DateTime? endedAt;
  const SymptomLog({
    required this.id,
    required this.timestamp,
    required this.symptom,
    required this.severity,
    required this.notes,
    this.photoId,
    required this.corrections,
    required this.bodySite,
    this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['symptom'] = Variable<String>(symptom);
    map['severity'] = Variable<int>(severity);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    map['corrections'] = Variable<String>(corrections);
    map['body_site'] = Variable<String>(bodySite);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  SymptomLogsCompanion toCompanion(bool nullToAbsent) {
    return SymptomLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      symptom: Value(symptom),
      severity: Value(severity),
      notes: Value(notes),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      corrections: Value(corrections),
      bodySite: Value(bodySite),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
    );
  }

  factory SymptomLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SymptomLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      symptom: serializer.fromJson<String>(json['symptom']),
      severity: serializer.fromJson<int>(json['severity']),
      notes: serializer.fromJson<String>(json['notes']),
      photoId: serializer.fromJson<String?>(json['photoId']),
      corrections: serializer.fromJson<String>(json['corrections']),
      bodySite: serializer.fromJson<String>(json['bodySite']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'symptom': serializer.toJson<String>(symptom),
      'severity': serializer.toJson<int>(severity),
      'notes': serializer.toJson<String>(notes),
      'photoId': serializer.toJson<String?>(photoId),
      'corrections': serializer.toJson<String>(corrections),
      'bodySite': serializer.toJson<String>(bodySite),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  SymptomLog copyWith({
    String? id,
    DateTime? timestamp,
    String? symptom,
    int? severity,
    String? notes,
    Value<String?> photoId = const Value.absent(),
    String? corrections,
    String? bodySite,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> endedAt = const Value.absent(),
  }) => SymptomLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    symptom: symptom ?? this.symptom,
    severity: severity ?? this.severity,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
    corrections: corrections ?? this.corrections,
    bodySite: bodySite ?? this.bodySite,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  SymptomLog copyWithCompanion(SymptomLogsCompanion data) {
    return SymptomLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      symptom: data.symptom.present ? data.symptom.value : this.symptom,
      severity: data.severity.present ? data.severity.value : this.severity,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
      bodySite: data.bodySite.present ? data.bodySite.value : this.bodySite,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SymptomLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('symptom: $symptom, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('bodySite: $bodySite, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    symptom,
    severity,
    notes,
    photoId,
    corrections,
    bodySite,
    startedAt,
    endedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.symptom == this.symptom &&
          other.severity == this.severity &&
          other.notes == this.notes &&
          other.photoId == this.photoId &&
          other.corrections == this.corrections &&
          other.bodySite == this.bodySite &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class SymptomLogsCompanion extends UpdateCompanion<SymptomLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> symptom;
  final Value<int> severity;
  final Value<String> notes;
  final Value<String?> photoId;
  final Value<String> corrections;
  final Value<String> bodySite;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> rowid;
  const SymptomLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.symptom = const Value.absent(),
    this.severity = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.bodySite = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SymptomLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String symptom,
    required int severity,
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.bodySite = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       symptom = Value(symptom),
       severity = Value(severity);
  static Insertable<SymptomLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? symptom,
    Expression<int>? severity,
    Expression<String>? notes,
    Expression<String>? photoId,
    Expression<String>? corrections,
    Expression<String>? bodySite,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (symptom != null) 'symptom': symptom,
      if (severity != null) 'severity': severity,
      if (notes != null) 'notes': notes,
      if (photoId != null) 'photo_id': photoId,
      if (corrections != null) 'corrections': corrections,
      if (bodySite != null) 'body_site': bodySite,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SymptomLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? symptom,
    Value<int>? severity,
    Value<String>? notes,
    Value<String?>? photoId,
    Value<String>? corrections,
    Value<String>? bodySite,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? rowid,
  }) {
    return SymptomLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      symptom: symptom ?? this.symptom,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
      photoId: photoId ?? this.photoId,
      corrections: corrections ?? this.corrections,
      bodySite: bodySite ?? this.bodySite,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (symptom.present) {
      map['symptom'] = Variable<String>(symptom.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (bodySite.present) {
      map['body_site'] = Variable<String>(bodySite.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SymptomLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('symptom: $symptom, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('bodySite: $bodySite, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealLogsTable extends MealLogs with TableInfo<$MealLogsTable, MealLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodsMeta = const VerificationMeta('foods');
  @override
  late final GeneratedColumn<String> foods = GeneratedColumn<String>(
    'foods',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _glutenFreeMeta = const VerificationMeta(
    'glutenFree',
  );
  @override
  late final GeneratedColumn<bool> glutenFree = GeneratedColumn<bool>(
    'gluten_free',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gluten_free" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ateOutMeta = const VerificationMeta('ateOut');
  @override
  late final GeneratedColumn<bool> ateOut = GeneratedColumn<bool>(
    'ate_out',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ate_out" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    mealType,
    foods,
    glutenFree,
    ateOut,
    notes,
    photoId,
    corrections,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('foods')) {
      context.handle(
        _foodsMeta,
        foods.isAcceptableOrUnknown(data['foods']!, _foodsMeta),
      );
    } else if (isInserting) {
      context.missing(_foodsMeta);
    }
    if (data.containsKey('gluten_free')) {
      context.handle(
        _glutenFreeMeta,
        glutenFree.isAcceptableOrUnknown(data['gluten_free']!, _glutenFreeMeta),
      );
    }
    if (data.containsKey('ate_out')) {
      context.handle(
        _ateOutMeta,
        ateOut.isAcceptableOrUnknown(data['ate_out']!, _ateOutMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      foods: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foods'],
      )!,
      glutenFree: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gluten_free'],
      )!,
      ateOut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ate_out'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final String id;
  final DateTime timestamp;
  final String mealType;
  final String foods;
  final bool glutenFree;
  final bool ateOut;
  final String notes;

  /// Attached photo (schema v9), a [PhotoRows] id or null.
  final String? photoId;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;
  const MealLog({
    required this.id,
    required this.timestamp,
    required this.mealType,
    required this.foods,
    required this.glutenFree,
    required this.ateOut,
    required this.notes,
    this.photoId,
    required this.corrections,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['meal_type'] = Variable<String>(mealType);
    map['foods'] = Variable<String>(foods);
    map['gluten_free'] = Variable<bool>(glutenFree);
    map['ate_out'] = Variable<bool>(ateOut);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    map['corrections'] = Variable<String>(corrections);
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      mealType: Value(mealType),
      foods: Value(foods),
      glutenFree: Value(glutenFree),
      ateOut: Value(ateOut),
      notes: Value(notes),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      corrections: Value(corrections),
    );
  }

  factory MealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      mealType: serializer.fromJson<String>(json['mealType']),
      foods: serializer.fromJson<String>(json['foods']),
      glutenFree: serializer.fromJson<bool>(json['glutenFree']),
      ateOut: serializer.fromJson<bool>(json['ateOut']),
      notes: serializer.fromJson<String>(json['notes']),
      photoId: serializer.fromJson<String?>(json['photoId']),
      corrections: serializer.fromJson<String>(json['corrections']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'mealType': serializer.toJson<String>(mealType),
      'foods': serializer.toJson<String>(foods),
      'glutenFree': serializer.toJson<bool>(glutenFree),
      'ateOut': serializer.toJson<bool>(ateOut),
      'notes': serializer.toJson<String>(notes),
      'photoId': serializer.toJson<String?>(photoId),
      'corrections': serializer.toJson<String>(corrections),
    };
  }

  MealLog copyWith({
    String? id,
    DateTime? timestamp,
    String? mealType,
    String? foods,
    bool? glutenFree,
    bool? ateOut,
    String? notes,
    Value<String?> photoId = const Value.absent(),
    String? corrections,
  }) => MealLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    mealType: mealType ?? this.mealType,
    foods: foods ?? this.foods,
    glutenFree: glutenFree ?? this.glutenFree,
    ateOut: ateOut ?? this.ateOut,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
    corrections: corrections ?? this.corrections,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      foods: data.foods.present ? data.foods.value : this.foods,
      glutenFree: data.glutenFree.present
          ? data.glutenFree.value
          : this.glutenFree,
      ateOut: data.ateOut.present ? data.ateOut.value : this.ateOut,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('mealType: $mealType, ')
          ..write('foods: $foods, ')
          ..write('glutenFree: $glutenFree, ')
          ..write('ateOut: $ateOut, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    mealType,
    foods,
    glutenFree,
    ateOut,
    notes,
    photoId,
    corrections,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.mealType == this.mealType &&
          other.foods == this.foods &&
          other.glutenFree == this.glutenFree &&
          other.ateOut == this.ateOut &&
          other.notes == this.notes &&
          other.photoId == this.photoId &&
          other.corrections == this.corrections);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> mealType;
  final Value<String> foods;
  final Value<bool> glutenFree;
  final Value<bool> ateOut;
  final Value<String> notes;
  final Value<String?> photoId;
  final Value<String> corrections;
  final Value<int> rowid;
  const MealLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.mealType = const Value.absent(),
    this.foods = const Value.absent(),
    this.glutenFree = const Value.absent(),
    this.ateOut = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String mealType,
    required String foods,
    this.glutenFree = const Value.absent(),
    this.ateOut = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       mealType = Value(mealType),
       foods = Value(foods);
  static Insertable<MealLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? mealType,
    Expression<String>? foods,
    Expression<bool>? glutenFree,
    Expression<bool>? ateOut,
    Expression<String>? notes,
    Expression<String>? photoId,
    Expression<String>? corrections,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (mealType != null) 'meal_type': mealType,
      if (foods != null) 'foods': foods,
      if (glutenFree != null) 'gluten_free': glutenFree,
      if (ateOut != null) 'ate_out': ateOut,
      if (notes != null) 'notes': notes,
      if (photoId != null) 'photo_id': photoId,
      if (corrections != null) 'corrections': corrections,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? mealType,
    Value<String>? foods,
    Value<bool>? glutenFree,
    Value<bool>? ateOut,
    Value<String>? notes,
    Value<String?>? photoId,
    Value<String>? corrections,
    Value<int>? rowid,
  }) {
    return MealLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      mealType: mealType ?? this.mealType,
      foods: foods ?? this.foods,
      glutenFree: glutenFree ?? this.glutenFree,
      ateOut: ateOut ?? this.ateOut,
      notes: notes ?? this.notes,
      photoId: photoId ?? this.photoId,
      corrections: corrections ?? this.corrections,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (foods.present) {
      map['foods'] = Variable<String>(foods.value);
    }
    if (glutenFree.present) {
      map['gluten_free'] = Variable<bool>(glutenFree.value);
    }
    if (ateOut.present) {
      map['ate_out'] = Variable<bool>(ateOut.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('mealType: $mealType, ')
          ..write('foods: $foods, ')
          ..write('glutenFree: $glutenFree, ')
          ..write('ateOut: $ateOut, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationLogsTable extends MedicationLogs
    with TableInfo<$MedicationLogsTable, MedicationLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('taken'),
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _scheduledForMeta = const VerificationMeta(
    'scheduledFor',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledFor = GeneratedColumn<DateTime>(
    'scheduled_for',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    name,
    dose,
    notes,
    status,
    photoId,
    corrections,
    scheduledFor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    } else if (isInserting) {
      context.missing(_doseMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
        _scheduledForMeta,
        scheduledFor.isAcceptableOrUnknown(
          data['scheduled_for']!,
          _scheduledForMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
      scheduledFor: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_for'],
      ),
    );
  }

  @override
  $MedicationLogsTable createAlias(String alias) {
    return $MedicationLogsTable(attachedDatabase, alias);
  }
}

class MedicationLog extends DataClass implements Insertable<MedicationLog> {
  final String id;
  final DateTime timestamp;
  final String name;
  final String dose;
  final String notes;

  /// 'taken' or 'skipped' (medication pack, schema v6).
  final String status;

  /// Attached photo (schema v9), a [PhotoRows] id or null: the
  /// bottle-label photo a dose was logged from, when it was.
  final String? photoId;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;

  /// The scheduled dose this log answers (schema v15), when
  /// Taken/Skip was tapped on a due-list row; null otherwise.
  /// Binds a late tap to its dose (see MedicationEntry).
  final DateTime? scheduledFor;
  const MedicationLog({
    required this.id,
    required this.timestamp,
    required this.name,
    required this.dose,
    required this.notes,
    required this.status,
    this.photoId,
    required this.corrections,
    this.scheduledFor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['name'] = Variable<String>(name);
    map['dose'] = Variable<String>(dose);
    map['notes'] = Variable<String>(notes);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    map['corrections'] = Variable<String>(corrections);
    if (!nullToAbsent || scheduledFor != null) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor);
    }
    return map;
  }

  MedicationLogsCompanion toCompanion(bool nullToAbsent) {
    return MedicationLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      name: Value(name),
      dose: Value(dose),
      notes: Value(notes),
      status: Value(status),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      corrections: Value(corrections),
      scheduledFor: scheduledFor == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledFor),
    );
  }

  factory MedicationLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      name: serializer.fromJson<String>(json['name']),
      dose: serializer.fromJson<String>(json['dose']),
      notes: serializer.fromJson<String>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      photoId: serializer.fromJson<String?>(json['photoId']),
      corrections: serializer.fromJson<String>(json['corrections']),
      scheduledFor: serializer.fromJson<DateTime?>(json['scheduledFor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'name': serializer.toJson<String>(name),
      'dose': serializer.toJson<String>(dose),
      'notes': serializer.toJson<String>(notes),
      'status': serializer.toJson<String>(status),
      'photoId': serializer.toJson<String?>(photoId),
      'corrections': serializer.toJson<String>(corrections),
      'scheduledFor': serializer.toJson<DateTime?>(scheduledFor),
    };
  }

  MedicationLog copyWith({
    String? id,
    DateTime? timestamp,
    String? name,
    String? dose,
    String? notes,
    String? status,
    Value<String?> photoId = const Value.absent(),
    String? corrections,
    Value<DateTime?> scheduledFor = const Value.absent(),
  }) => MedicationLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    name: name ?? this.name,
    dose: dose ?? this.dose,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    photoId: photoId.present ? photoId.value : this.photoId,
    corrections: corrections ?? this.corrections,
    scheduledFor: scheduledFor.present ? scheduledFor.value : this.scheduledFor,
  );
  MedicationLog copyWithCompanion(MedicationLogsCompanion data) {
    return MedicationLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      name: data.name.present ? data.name.value : this.name,
      dose: data.dose.present ? data.dose.value : this.dose,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('scheduledFor: $scheduledFor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    name,
    dose,
    notes,
    status,
    photoId,
    corrections,
    scheduledFor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.name == this.name &&
          other.dose == this.dose &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.photoId == this.photoId &&
          other.corrections == this.corrections &&
          other.scheduledFor == this.scheduledFor);
}

class MedicationLogsCompanion extends UpdateCompanion<MedicationLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> name;
  final Value<String> dose;
  final Value<String> notes;
  final Value<String> status;
  final Value<String?> photoId;
  final Value<String> corrections;
  final Value<DateTime?> scheduledFor;
  final Value<int> rowid;
  const MedicationLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.name = const Value.absent(),
    this.dose = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String name,
    required String dose,
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       name = Value(name),
       dose = Value(dose);
  static Insertable<MedicationLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? name,
    Expression<String>? dose,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? photoId,
    Expression<String>? corrections,
    Expression<DateTime>? scheduledFor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (name != null) 'name': name,
      if (dose != null) 'dose': dose,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (photoId != null) 'photo_id': photoId,
      if (corrections != null) 'corrections': corrections,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? name,
    Value<String>? dose,
    Value<String>? notes,
    Value<String>? status,
    Value<String?>? photoId,
    Value<String>? corrections,
    Value<DateTime?>? scheduledFor,
    Value<int>? rowid,
  }) {
    return MedicationLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      photoId: photoId ?? this.photoId,
      corrections: corrections ?? this.corrections,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllergyProfileRowsTable extends AllergyProfileRows
    with TableInfo<$AllergyProfileRowsTable, AllergyProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllergyProfileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<String> packId = GeneratedColumn<String>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('celiac'),
  );
  static const VerificationMeta _allergensMeta = const VerificationMeta(
    'allergens',
  );
  @override
  late final GeneratedColumn<String> allergens = GeneratedColumn<String>(
    'allergens',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _customAllergensMeta = const VerificationMeta(
    'customAllergens',
  );
  @override
  late final GeneratedColumn<String> customAllergens = GeneratedColumn<String>(
    'custom_allergens',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packId,
    allergens,
    customAllergens,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allergy_profile_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllergyProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    }
    if (data.containsKey('allergens')) {
      context.handle(
        _allergensMeta,
        allergens.isAcceptableOrUnknown(data['allergens']!, _allergensMeta),
      );
    }
    if (data.containsKey('custom_allergens')) {
      context.handle(
        _customAllergensMeta,
        customAllergens.isAcceptableOrUnknown(
          data['custom_allergens']!,
          _customAllergensMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AllergyProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllergyProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_id'],
      )!,
      allergens: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergens'],
      )!,
      customAllergens: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_allergens'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $AllergyProfileRowsTable createAlias(String alias) {
    return $AllergyProfileRowsTable(attachedDatabase, alias);
  }
}

class AllergyProfileRow extends DataClass
    implements Insertable<AllergyProfileRow> {
  final int id;
  final String packId;
  final String allergens;
  final String customAllergens;
  final DateTime? updatedAt;
  const AllergyProfileRow({
    required this.id,
    required this.packId,
    required this.allergens,
    required this.customAllergens,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pack_id'] = Variable<String>(packId);
    map['allergens'] = Variable<String>(allergens);
    map['custom_allergens'] = Variable<String>(customAllergens);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  AllergyProfileRowsCompanion toCompanion(bool nullToAbsent) {
    return AllergyProfileRowsCompanion(
      id: Value(id),
      packId: Value(packId),
      allergens: Value(allergens),
      customAllergens: Value(customAllergens),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory AllergyProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllergyProfileRow(
      id: serializer.fromJson<int>(json['id']),
      packId: serializer.fromJson<String>(json['packId']),
      allergens: serializer.fromJson<String>(json['allergens']),
      customAllergens: serializer.fromJson<String>(json['customAllergens']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packId': serializer.toJson<String>(packId),
      'allergens': serializer.toJson<String>(allergens),
      'customAllergens': serializer.toJson<String>(customAllergens),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  AllergyProfileRow copyWith({
    int? id,
    String? packId,
    String? allergens,
    String? customAllergens,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => AllergyProfileRow(
    id: id ?? this.id,
    packId: packId ?? this.packId,
    allergens: allergens ?? this.allergens,
    customAllergens: customAllergens ?? this.customAllergens,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  AllergyProfileRow copyWithCompanion(AllergyProfileRowsCompanion data) {
    return AllergyProfileRow(
      id: data.id.present ? data.id.value : this.id,
      packId: data.packId.present ? data.packId.value : this.packId,
      allergens: data.allergens.present ? data.allergens.value : this.allergens,
      customAllergens: data.customAllergens.present
          ? data.customAllergens.value
          : this.customAllergens,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllergyProfileRow(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('allergens: $allergens, ')
          ..write('customAllergens: $customAllergens, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, packId, allergens, customAllergens, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllergyProfileRow &&
          other.id == this.id &&
          other.packId == this.packId &&
          other.allergens == this.allergens &&
          other.customAllergens == this.customAllergens &&
          other.updatedAt == this.updatedAt);
}

class AllergyProfileRowsCompanion extends UpdateCompanion<AllergyProfileRow> {
  final Value<int> id;
  final Value<String> packId;
  final Value<String> allergens;
  final Value<String> customAllergens;
  final Value<DateTime?> updatedAt;
  const AllergyProfileRowsCompanion({
    this.id = const Value.absent(),
    this.packId = const Value.absent(),
    this.allergens = const Value.absent(),
    this.customAllergens = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AllergyProfileRowsCompanion.insert({
    this.id = const Value.absent(),
    this.packId = const Value.absent(),
    this.allergens = const Value.absent(),
    this.customAllergens = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<AllergyProfileRow> custom({
    Expression<int>? id,
    Expression<String>? packId,
    Expression<String>? allergens,
    Expression<String>? customAllergens,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packId != null) 'pack_id': packId,
      if (allergens != null) 'allergens': allergens,
      if (customAllergens != null) 'custom_allergens': customAllergens,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AllergyProfileRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? packId,
    Value<String>? allergens,
    Value<String>? customAllergens,
    Value<DateTime?>? updatedAt,
  }) {
    return AllergyProfileRowsCompanion(
      id: id ?? this.id,
      packId: packId ?? this.packId,
      allergens: allergens ?? this.allergens,
      customAllergens: customAllergens ?? this.customAllergens,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<String>(packId.value);
    }
    if (allergens.present) {
      map['allergens'] = Variable<String>(allergens.value);
    }
    if (customAllergens.present) {
      map['custom_allergens'] = Variable<String>(customAllergens.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllergyProfileRowsCompanion(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('allergens: $allergens, ')
          ..write('customAllergens: $customAllergens, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductCacheRowsTable extends ProductCacheRows
    with TableInfo<$ProductCacheRowsTable, ProductCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductCacheRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandsMeta = const VerificationMeta('brands');
  @override
  late final GeneratedColumn<String> brands = GeneratedColumn<String>(
    'brands',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ingredientsTextMeta = const VerificationMeta(
    'ingredientsText',
  );
  @override
  late final GeneratedColumn<String> ingredientsText = GeneratedColumn<String>(
    'ingredients_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _allergenKeysMeta = const VerificationMeta(
    'allergenKeys',
  );
  @override
  late final GeneratedColumn<String> allergenKeys = GeneratedColumn<String>(
    'allergen_keys',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _traceKeysMeta = const VerificationMeta(
    'traceKeys',
  );
  @override
  late final GeneratedColumn<String> traceKeys = GeneratedColumn<String>(
    'trace_keys',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _hasAllergenDataMeta = const VerificationMeta(
    'hasAllergenData',
  );
  @override
  late final GeneratedColumn<bool> hasAllergenData = GeneratedColumn<bool>(
    'has_allergen_data',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_allergen_data" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    barcode,
    name,
    brands,
    ingredientsText,
    allergenKeys,
    traceKeys,
    hasAllergenData,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_cache_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('brands')) {
      context.handle(
        _brandsMeta,
        brands.isAcceptableOrUnknown(data['brands']!, _brandsMeta),
      );
    }
    if (data.containsKey('ingredients_text')) {
      context.handle(
        _ingredientsTextMeta,
        ingredientsText.isAcceptableOrUnknown(
          data['ingredients_text']!,
          _ingredientsTextMeta,
        ),
      );
    }
    if (data.containsKey('allergen_keys')) {
      context.handle(
        _allergenKeysMeta,
        allergenKeys.isAcceptableOrUnknown(
          data['allergen_keys']!,
          _allergenKeysMeta,
        ),
      );
    }
    if (data.containsKey('trace_keys')) {
      context.handle(
        _traceKeysMeta,
        traceKeys.isAcceptableOrUnknown(data['trace_keys']!, _traceKeysMeta),
      );
    }
    if (data.containsKey('has_allergen_data')) {
      context.handle(
        _hasAllergenDataMeta,
        hasAllergenData.isAcceptableOrUnknown(
          data['has_allergen_data']!,
          _hasAllergenDataMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  ProductCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductCacheRow(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brands: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brands'],
      )!,
      ingredientsText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredients_text'],
      )!,
      allergenKeys: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergen_keys'],
      )!,
      traceKeys: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trace_keys'],
      )!,
      hasAllergenData: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_allergen_data'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ProductCacheRowsTable createAlias(String alias) {
    return $ProductCacheRowsTable(attachedDatabase, alias);
  }
}

class ProductCacheRow extends DataClass implements Insertable<ProductCacheRow> {
  final String barcode;
  final String name;
  final String brands;
  final String ingredientsText;
  final String allergenKeys;
  final String traceKeys;
  final bool hasAllergenData;
  final DateTime fetchedAt;
  const ProductCacheRow({
    required this.barcode,
    required this.name,
    required this.brands,
    required this.ingredientsText,
    required this.allergenKeys,
    required this.traceKeys,
    required this.hasAllergenData,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['name'] = Variable<String>(name);
    map['brands'] = Variable<String>(brands);
    map['ingredients_text'] = Variable<String>(ingredientsText);
    map['allergen_keys'] = Variable<String>(allergenKeys);
    map['trace_keys'] = Variable<String>(traceKeys);
    map['has_allergen_data'] = Variable<bool>(hasAllergenData);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ProductCacheRowsCompanion toCompanion(bool nullToAbsent) {
    return ProductCacheRowsCompanion(
      barcode: Value(barcode),
      name: Value(name),
      brands: Value(brands),
      ingredientsText: Value(ingredientsText),
      allergenKeys: Value(allergenKeys),
      traceKeys: Value(traceKeys),
      hasAllergenData: Value(hasAllergenData),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ProductCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductCacheRow(
      barcode: serializer.fromJson<String>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      brands: serializer.fromJson<String>(json['brands']),
      ingredientsText: serializer.fromJson<String>(json['ingredientsText']),
      allergenKeys: serializer.fromJson<String>(json['allergenKeys']),
      traceKeys: serializer.fromJson<String>(json['traceKeys']),
      hasAllergenData: serializer.fromJson<bool>(json['hasAllergenData']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'name': serializer.toJson<String>(name),
      'brands': serializer.toJson<String>(brands),
      'ingredientsText': serializer.toJson<String>(ingredientsText),
      'allergenKeys': serializer.toJson<String>(allergenKeys),
      'traceKeys': serializer.toJson<String>(traceKeys),
      'hasAllergenData': serializer.toJson<bool>(hasAllergenData),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ProductCacheRow copyWith({
    String? barcode,
    String? name,
    String? brands,
    String? ingredientsText,
    String? allergenKeys,
    String? traceKeys,
    bool? hasAllergenData,
    DateTime? fetchedAt,
  }) => ProductCacheRow(
    barcode: barcode ?? this.barcode,
    name: name ?? this.name,
    brands: brands ?? this.brands,
    ingredientsText: ingredientsText ?? this.ingredientsText,
    allergenKeys: allergenKeys ?? this.allergenKeys,
    traceKeys: traceKeys ?? this.traceKeys,
    hasAllergenData: hasAllergenData ?? this.hasAllergenData,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  ProductCacheRow copyWithCompanion(ProductCacheRowsCompanion data) {
    return ProductCacheRow(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      brands: data.brands.present ? data.brands.value : this.brands,
      ingredientsText: data.ingredientsText.present
          ? data.ingredientsText.value
          : this.ingredientsText,
      allergenKeys: data.allergenKeys.present
          ? data.allergenKeys.value
          : this.allergenKeys,
      traceKeys: data.traceKeys.present ? data.traceKeys.value : this.traceKeys,
      hasAllergenData: data.hasAllergenData.present
          ? data.hasAllergenData.value
          : this.hasAllergenData,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductCacheRow(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brands: $brands, ')
          ..write('ingredientsText: $ingredientsText, ')
          ..write('allergenKeys: $allergenKeys, ')
          ..write('traceKeys: $traceKeys, ')
          ..write('hasAllergenData: $hasAllergenData, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    barcode,
    name,
    brands,
    ingredientsText,
    allergenKeys,
    traceKeys,
    hasAllergenData,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductCacheRow &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.brands == this.brands &&
          other.ingredientsText == this.ingredientsText &&
          other.allergenKeys == this.allergenKeys &&
          other.traceKeys == this.traceKeys &&
          other.hasAllergenData == this.hasAllergenData &&
          other.fetchedAt == this.fetchedAt);
}

class ProductCacheRowsCompanion extends UpdateCompanion<ProductCacheRow> {
  final Value<String> barcode;
  final Value<String> name;
  final Value<String> brands;
  final Value<String> ingredientsText;
  final Value<String> allergenKeys;
  final Value<String> traceKeys;
  final Value<bool> hasAllergenData;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ProductCacheRowsCompanion({
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.brands = const Value.absent(),
    this.ingredientsText = const Value.absent(),
    this.allergenKeys = const Value.absent(),
    this.traceKeys = const Value.absent(),
    this.hasAllergenData = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductCacheRowsCompanion.insert({
    required String barcode,
    this.name = const Value.absent(),
    this.brands = const Value.absent(),
    this.ingredientsText = const Value.absent(),
    this.allergenKeys = const Value.absent(),
    this.traceKeys = const Value.absent(),
    this.hasAllergenData = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       fetchedAt = Value(fetchedAt);
  static Insertable<ProductCacheRow> custom({
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<String>? brands,
    Expression<String>? ingredientsText,
    Expression<String>? allergenKeys,
    Expression<String>? traceKeys,
    Expression<bool>? hasAllergenData,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (brands != null) 'brands': brands,
      if (ingredientsText != null) 'ingredients_text': ingredientsText,
      if (allergenKeys != null) 'allergen_keys': allergenKeys,
      if (traceKeys != null) 'trace_keys': traceKeys,
      if (hasAllergenData != null) 'has_allergen_data': hasAllergenData,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductCacheRowsCompanion copyWith({
    Value<String>? barcode,
    Value<String>? name,
    Value<String>? brands,
    Value<String>? ingredientsText,
    Value<String>? allergenKeys,
    Value<String>? traceKeys,
    Value<bool>? hasAllergenData,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ProductCacheRowsCompanion(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brands: brands ?? this.brands,
      ingredientsText: ingredientsText ?? this.ingredientsText,
      allergenKeys: allergenKeys ?? this.allergenKeys,
      traceKeys: traceKeys ?? this.traceKeys,
      hasAllergenData: hasAllergenData ?? this.hasAllergenData,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brands.present) {
      map['brands'] = Variable<String>(brands.value);
    }
    if (ingredientsText.present) {
      map['ingredients_text'] = Variable<String>(ingredientsText.value);
    }
    if (allergenKeys.present) {
      map['allergen_keys'] = Variable<String>(allergenKeys.value);
    }
    if (traceKeys.present) {
      map['trace_keys'] = Variable<String>(traceKeys.value);
    }
    if (hasAllergenData.present) {
      map['has_allergen_data'] = Variable<bool>(hasAllergenData.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductCacheRowsCompanion(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brands: $brands, ')
          ..write('ingredientsText: $ingredientsText, ')
          ..write('allergenKeys: $allergenKeys, ')
          ..write('traceKeys: $traceKeys, ')
          ..write('hasAllergenData: $hasAllergenData, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteRowsTable extends FavoriteRows
    with TableInfo<$FavoriteRowsTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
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
  @override
  List<GeneratedColumn> get $columns => [id, kind, label, payload, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoriteRowsTable createAlias(String alias) {
    return $FavoriteRowsTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final String id;
  final String kind;
  final String label;
  final String payload;
  final DateTime createdAt;
  const FavoriteRow({
    required this.id,
    required this.kind,
    required this.label,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoriteRowsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      label: Value(label),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteRow copyWith({
    String? id,
    String? kind,
    String? label,
    String? payload,
    DateTime? createdAt,
  }) => FavoriteRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  FavoriteRow copyWithCompanion(FavoriteRowsCompanion data) {
    return FavoriteRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, label, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class FavoriteRowsCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavoriteRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteRowsCompanion.insert({
    required String id,
    required String kind,
    required String label,
    required String payload,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       label = Value(label),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<FavoriteRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? label,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoriteRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VitalLogsTable extends VitalLogs
    with TableInfo<$VitalLogsTable, VitalLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VitalLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Sitting'),
  );
  static const VerificationMeta _heartRateMeta = const VerificationMeta(
    'heartRate',
  );
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
    'heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _systolicMeta = const VerificationMeta(
    'systolic',
  );
  @override
  late final GeneratedColumn<int> systolic = GeneratedColumn<int>(
    'systolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diastolicMeta = const VerificationMeta(
    'diastolic',
  );
  @override
  late final GeneratedColumn<int> diastolic = GeneratedColumn<int>(
    'diastolic',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    position,
    heartRate,
    systolic,
    diastolic,
    notes,
    photoId,
    corrections,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vital_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<VitalLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('heart_rate')) {
      context.handle(
        _heartRateMeta,
        heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta),
      );
    }
    if (data.containsKey('systolic')) {
      context.handle(
        _systolicMeta,
        systolic.isAcceptableOrUnknown(data['systolic']!, _systolicMeta),
      );
    }
    if (data.containsKey('diastolic')) {
      context.handle(
        _diastolicMeta,
        diastolic.isAcceptableOrUnknown(data['diastolic']!, _diastolicMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VitalLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VitalLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      )!,
      heartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate'],
      ),
      systolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}systolic'],
      ),
      diastolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diastolic'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
    );
  }

  @override
  $VitalLogsTable createAlias(String alias) {
    return $VitalLogsTable(attachedDatabase, alias);
  }
}

class VitalLog extends DataClass implements Insertable<VitalLog> {
  final String id;
  final DateTime timestamp;
  final String position;
  final int? heartRate;
  final int? systolic;
  final int? diastolic;
  final String notes;

  /// Attached photo (schema v9), a [PhotoRows] id or null: the cuff
  /// display photo a reading was taken from, when it was.
  final String? photoId;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;
  const VitalLog({
    required this.id,
    required this.timestamp,
    required this.position,
    this.heartRate,
    this.systolic,
    this.diastolic,
    required this.notes,
    this.photoId,
    required this.corrections,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['position'] = Variable<String>(position);
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    if (!nullToAbsent || systolic != null) {
      map['systolic'] = Variable<int>(systolic);
    }
    if (!nullToAbsent || diastolic != null) {
      map['diastolic'] = Variable<int>(diastolic);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    map['corrections'] = Variable<String>(corrections);
    return map;
  }

  VitalLogsCompanion toCompanion(bool nullToAbsent) {
    return VitalLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      position: Value(position),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
      systolic: systolic == null && nullToAbsent
          ? const Value.absent()
          : Value(systolic),
      diastolic: diastolic == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolic),
      notes: Value(notes),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      corrections: Value(corrections),
    );
  }

  factory VitalLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VitalLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      position: serializer.fromJson<String>(json['position']),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
      systolic: serializer.fromJson<int?>(json['systolic']),
      diastolic: serializer.fromJson<int?>(json['diastolic']),
      notes: serializer.fromJson<String>(json['notes']),
      photoId: serializer.fromJson<String?>(json['photoId']),
      corrections: serializer.fromJson<String>(json['corrections']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'position': serializer.toJson<String>(position),
      'heartRate': serializer.toJson<int?>(heartRate),
      'systolic': serializer.toJson<int?>(systolic),
      'diastolic': serializer.toJson<int?>(diastolic),
      'notes': serializer.toJson<String>(notes),
      'photoId': serializer.toJson<String?>(photoId),
      'corrections': serializer.toJson<String>(corrections),
    };
  }

  VitalLog copyWith({
    String? id,
    DateTime? timestamp,
    String? position,
    Value<int?> heartRate = const Value.absent(),
    Value<int?> systolic = const Value.absent(),
    Value<int?> diastolic = const Value.absent(),
    String? notes,
    Value<String?> photoId = const Value.absent(),
    String? corrections,
  }) => VitalLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    position: position ?? this.position,
    heartRate: heartRate.present ? heartRate.value : this.heartRate,
    systolic: systolic.present ? systolic.value : this.systolic,
    diastolic: diastolic.present ? diastolic.value : this.diastolic,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
    corrections: corrections ?? this.corrections,
  );
  VitalLog copyWithCompanion(VitalLogsCompanion data) {
    return VitalLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      position: data.position.present ? data.position.value : this.position,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
      systolic: data.systolic.present ? data.systolic.value : this.systolic,
      diastolic: data.diastolic.present ? data.diastolic.value : this.diastolic,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VitalLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('position: $position, ')
          ..write('heartRate: $heartRate, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    position,
    heartRate,
    systolic,
    diastolic,
    notes,
    photoId,
    corrections,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VitalLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.position == this.position &&
          other.heartRate == this.heartRate &&
          other.systolic == this.systolic &&
          other.diastolic == this.diastolic &&
          other.notes == this.notes &&
          other.photoId == this.photoId &&
          other.corrections == this.corrections);
}

class VitalLogsCompanion extends UpdateCompanion<VitalLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> position;
  final Value<int?> heartRate;
  final Value<int?> systolic;
  final Value<int?> diastolic;
  final Value<String> notes;
  final Value<String?> photoId;
  final Value<String> corrections;
  final Value<int> rowid;
  const VitalLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.position = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.systolic = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VitalLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    this.position = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.systolic = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp);
  static Insertable<VitalLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? position,
    Expression<int>? heartRate,
    Expression<int>? systolic,
    Expression<int>? diastolic,
    Expression<String>? notes,
    Expression<String>? photoId,
    Expression<String>? corrections,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (position != null) 'position': position,
      if (heartRate != null) 'heart_rate': heartRate,
      if (systolic != null) 'systolic': systolic,
      if (diastolic != null) 'diastolic': diastolic,
      if (notes != null) 'notes': notes,
      if (photoId != null) 'photo_id': photoId,
      if (corrections != null) 'corrections': corrections,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VitalLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? position,
    Value<int?>? heartRate,
    Value<int?>? systolic,
    Value<int?>? diastolic,
    Value<String>? notes,
    Value<String?>? photoId,
    Value<String>? corrections,
    Value<int>? rowid,
  }) {
    return VitalLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      position: position ?? this.position,
      heartRate: heartRate ?? this.heartRate,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      notes: notes ?? this.notes,
      photoId: photoId ?? this.photoId,
      corrections: corrections ?? this.corrections,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    if (systolic.present) {
      map['systolic'] = Variable<int>(systolic.value);
    }
    if (diastolic.present) {
      map['diastolic'] = Variable<int>(diastolic.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VitalLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('position: $position, ')
          ..write('heartRate: $heartRate, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('notes: $notes, ')
          ..write('photoId: $photoId, ')
          ..write('corrections: $corrections, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchedTriggerRowsTable extends WatchedTriggerRows
    with TableInfo<$WatchedTriggerRowsTable, WatchedTriggerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchedTriggerRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _watchedAtMeta = const VerificationMeta(
    'watchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> watchedAt = GeneratedColumn<DateTime>(
    'watched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, category, watchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watched_trigger_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchedTriggerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('watched_at')) {
      context.handle(
        _watchedAtMeta,
        watchedAt.isAcceptableOrUnknown(data['watched_at']!, _watchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_watchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  WatchedTriggerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchedTriggerRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      watchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watched_at'],
      )!,
    );
  }

  @override
  $WatchedTriggerRowsTable createAlias(String alias) {
    return $WatchedTriggerRowsTable(attachedDatabase, alias);
  }
}

class WatchedTriggerRow extends DataClass
    implements Insertable<WatchedTriggerRow> {
  final String name;
  final String category;
  final DateTime watchedAt;
  const WatchedTriggerRow({
    required this.name,
    required this.category,
    required this.watchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['watched_at'] = Variable<DateTime>(watchedAt);
    return map;
  }

  WatchedTriggerRowsCompanion toCompanion(bool nullToAbsent) {
    return WatchedTriggerRowsCompanion(
      name: Value(name),
      category: Value(category),
      watchedAt: Value(watchedAt),
    );
  }

  factory WatchedTriggerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchedTriggerRow(
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      watchedAt: serializer.fromJson<DateTime>(json['watchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'watchedAt': serializer.toJson<DateTime>(watchedAt),
    };
  }

  WatchedTriggerRow copyWith({
    String? name,
    String? category,
    DateTime? watchedAt,
  }) => WatchedTriggerRow(
    name: name ?? this.name,
    category: category ?? this.category,
    watchedAt: watchedAt ?? this.watchedAt,
  );
  WatchedTriggerRow copyWithCompanion(WatchedTriggerRowsCompanion data) {
    return WatchedTriggerRow(
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      watchedAt: data.watchedAt.present ? data.watchedAt.value : this.watchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchedTriggerRow(')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('watchedAt: $watchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, category, watchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchedTriggerRow &&
          other.name == this.name &&
          other.category == this.category &&
          other.watchedAt == this.watchedAt);
}

class WatchedTriggerRowsCompanion extends UpdateCompanion<WatchedTriggerRow> {
  final Value<String> name;
  final Value<String> category;
  final Value<DateTime> watchedAt;
  final Value<int> rowid;
  const WatchedTriggerRowsCompanion({
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.watchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchedTriggerRowsCompanion.insert({
    required String name,
    this.category = const Value.absent(),
    required DateTime watchedAt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       watchedAt = Value(watchedAt);
  static Insertable<WatchedTriggerRow> custom({
    Expression<String>? name,
    Expression<String>? category,
    Expression<DateTime>? watchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (watchedAt != null) 'watched_at': watchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchedTriggerRowsCompanion copyWith({
    Value<String>? name,
    Value<String>? category,
    Value<DateTime>? watchedAt,
    Value<int>? rowid,
  }) {
    return WatchedTriggerRowsCompanion(
      name: name ?? this.name,
      category: category ?? this.category,
      watchedAt: watchedAt ?? this.watchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (watchedAt.present) {
      map['watched_at'] = Variable<DateTime>(watchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchedTriggerRowsCompanion(')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PantryItemRowsTable extends PantryItemRows
    with TableInfo<$PantryItemRowsTable, PantryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PantryItemRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Other'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    barcode,
    quantity,
    expiryDate,
    addedAt,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pantry_item_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PantryItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PantryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PantryItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
    );
  }

  @override
  $PantryItemRowsTable createAlias(String alias) {
    return $PantryItemRowsTable(attachedDatabase, alias);
  }
}

class PantryItemRow extends DataClass implements Insertable<PantryItemRow> {
  final String id;
  final String name;
  final String? barcode;
  final double quantity;
  final DateTime? expiryDate;
  final DateTime addedAt;

  /// Filing category (schema v10, 2026-11-20 pantry improvements):
  /// one of the canonical kPantryCategories values; rows written
  /// before v10 land in 'Other' by the column default.
  final String category;
  const PantryItemRow({
    required this.id,
    required this.name,
    this.barcode,
    required this.quantity,
    this.expiryDate,
    required this.addedAt,
    required this.category,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    map['category'] = Variable<String>(category);
    return map;
  }

  PantryItemRowsCompanion toCompanion(bool nullToAbsent) {
    return PantryItemRowsCompanion(
      id: Value(id),
      name: Value(name),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      quantity: Value(quantity),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      addedAt: Value(addedAt),
      category: Value(category),
    );
  }

  factory PantryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PantryItemRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      quantity: serializer.fromJson<double>(json['quantity']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      category: serializer.fromJson<String>(json['category']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'barcode': serializer.toJson<String?>(barcode),
      'quantity': serializer.toJson<double>(quantity),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'category': serializer.toJson<String>(category),
    };
  }

  PantryItemRow copyWith({
    String? id,
    String? name,
    Value<String?> barcode = const Value.absent(),
    double? quantity,
    Value<DateTime?> expiryDate = const Value.absent(),
    DateTime? addedAt,
    String? category,
  }) => PantryItemRow(
    id: id ?? this.id,
    name: name ?? this.name,
    barcode: barcode.present ? barcode.value : this.barcode,
    quantity: quantity ?? this.quantity,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    addedAt: addedAt ?? this.addedAt,
    category: category ?? this.category,
  );
  PantryItemRow copyWithCompanion(PantryItemRowsCompanion data) {
    return PantryItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PantryItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('quantity: $quantity, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, barcode, quantity, expiryDate, addedAt, category);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PantryItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.barcode == this.barcode &&
          other.quantity == this.quantity &&
          other.expiryDate == this.expiryDate &&
          other.addedAt == this.addedAt &&
          other.category == this.category);
}

class PantryItemRowsCompanion extends UpdateCompanion<PantryItemRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> barcode;
  final Value<double> quantity;
  final Value<DateTime?> expiryDate;
  final Value<DateTime> addedAt;
  final Value<String> category;
  final Value<int> rowid;
  const PantryItemRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.barcode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.category = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PantryItemRowsCompanion.insert({
    required String id,
    required String name,
    this.barcode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.expiryDate = const Value.absent(),
    required DateTime addedAt,
    this.category = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       addedAt = Value(addedAt);
  static Insertable<PantryItemRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? barcode,
    Expression<double>? quantity,
    Expression<DateTime>? expiryDate,
    Expression<DateTime>? addedAt,
    Expression<String>? category,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (barcode != null) 'barcode': barcode,
      if (quantity != null) 'quantity': quantity,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (addedAt != null) 'added_at': addedAt,
      if (category != null) 'category': category,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PantryItemRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? barcode,
    Value<double>? quantity,
    Value<DateTime?>? expiryDate,
    Value<DateTime>? addedAt,
    Value<String>? category,
    Value<int>? rowid,
  }) {
    return PantryItemRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      addedAt: addedAt ?? this.addedAt,
      category: category ?? this.category,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PantryItemRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('barcode: $barcode, ')
          ..write('quantity: $quantity, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('category: $category, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsRowsTable extends AppSettingsRows
    with TableInfo<$AppSettingsRowsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsRowsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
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
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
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
  $AppSettingsRowsTable createAlias(String alias) {
    return $AppSettingsRowsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final String key;
  final String value;
  const AppSettingsRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsRowsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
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

  AppSettingsRow copyWith({String? key, String? value}) =>
      AppSettingsRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingsRow copyWithCompanion(AppSettingsRowsCompanion data) {
    return AppSettingsRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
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
      (other is AppSettingsRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsRowsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsRowsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsRowsCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<AppSettingsRow> custom({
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

  AppSettingsRowsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsRowsCompanion(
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
    return (StringBuffer('AppSettingsRowsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationScheduleRowsTable extends MedicationScheduleRows
    with TableInfo<$MedicationScheduleRowsTable, MedicationScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationScheduleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _timesMeta = const VerificationMeta('times');
  @override
  late final GeneratedColumn<String> times = GeneratedColumn<String>(
    'times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _glutenStatusMeta = const VerificationMeta(
    'glutenStatus',
  );
  @override
  late final GeneratedColumn<String> glutenStatus = GeneratedColumn<String>(
    'gluten_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('not_checked'),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    dose,
    times,
    glutenStatus,
    active,
    createdAt,
    photoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_schedule_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    }
    if (data.containsKey('times')) {
      context.handle(
        _timesMeta,
        times.isAcceptableOrUnknown(data['times']!, _timesMeta),
      );
    }
    if (data.containsKey('gluten_status')) {
      context.handle(
        _glutenStatusMeta,
        glutenStatus.isAcceptableOrUnknown(
          data['gluten_status']!,
          _glutenStatusMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      times: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times'],
      )!,
      glutenStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gluten_status'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
    );
  }

  @override
  $MedicationScheduleRowsTable createAlias(String alias) {
    return $MedicationScheduleRowsTable(attachedDatabase, alias);
  }
}

class MedicationScheduleRow extends DataClass
    implements Insertable<MedicationScheduleRow> {
  final String id;
  final String name;
  final String dose;
  final String times;
  final String glutenStatus;
  final bool active;
  final DateTime createdAt;

  /// Attached photo (schema v9), a [PhotoRows] id or null: a bottle
  /// label photo kept with the medication at import, when the user
  /// chose to keep one.
  final String? photoId;
  const MedicationScheduleRow({
    required this.id,
    required this.name,
    required this.dose,
    required this.times,
    required this.glutenStatus,
    required this.active,
    required this.createdAt,
    this.photoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['dose'] = Variable<String>(dose);
    map['times'] = Variable<String>(times);
    map['gluten_status'] = Variable<String>(glutenStatus);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    return map;
  }

  MedicationScheduleRowsCompanion toCompanion(bool nullToAbsent) {
    return MedicationScheduleRowsCompanion(
      id: Value(id),
      name: Value(name),
      dose: Value(dose),
      times: Value(times),
      glutenStatus: Value(glutenStatus),
      active: Value(active),
      createdAt: Value(createdAt),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
    );
  }

  factory MedicationScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dose: serializer.fromJson<String>(json['dose']),
      times: serializer.fromJson<String>(json['times']),
      glutenStatus: serializer.fromJson<String>(json['glutenStatus']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      photoId: serializer.fromJson<String?>(json['photoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'dose': serializer.toJson<String>(dose),
      'times': serializer.toJson<String>(times),
      'glutenStatus': serializer.toJson<String>(glutenStatus),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'photoId': serializer.toJson<String?>(photoId),
    };
  }

  MedicationScheduleRow copyWith({
    String? id,
    String? name,
    String? dose,
    String? times,
    String? glutenStatus,
    bool? active,
    DateTime? createdAt,
    Value<String?> photoId = const Value.absent(),
  }) => MedicationScheduleRow(
    id: id ?? this.id,
    name: name ?? this.name,
    dose: dose ?? this.dose,
    times: times ?? this.times,
    glutenStatus: glutenStatus ?? this.glutenStatus,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
    photoId: photoId.present ? photoId.value : this.photoId,
  );
  MedicationScheduleRow copyWithCompanion(
    MedicationScheduleRowsCompanion data,
  ) {
    return MedicationScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dose: data.dose.present ? data.dose.value : this.dose,
      times: data.times.present ? data.times.value : this.times,
      glutenStatus: data.glutenStatus.present
          ? data.glutenStatus.value
          : this.glutenStatus,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationScheduleRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('times: $times, ')
          ..write('glutenStatus: $glutenStatus, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('photoId: $photoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dose,
    times,
    glutenStatus,
    active,
    createdAt,
    photoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationScheduleRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.dose == this.dose &&
          other.times == this.times &&
          other.glutenStatus == this.glutenStatus &&
          other.active == this.active &&
          other.createdAt == this.createdAt &&
          other.photoId == this.photoId);
}

class MedicationScheduleRowsCompanion
    extends UpdateCompanion<MedicationScheduleRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> dose;
  final Value<String> times;
  final Value<String> glutenStatus;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  final Value<String?> photoId;
  final Value<int> rowid;
  const MedicationScheduleRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dose = const Value.absent(),
    this.times = const Value.absent(),
    this.glutenStatus = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.photoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationScheduleRowsCompanion.insert({
    required String id,
    required String name,
    this.dose = const Value.absent(),
    this.times = const Value.absent(),
    this.glutenStatus = const Value.absent(),
    this.active = const Value.absent(),
    required DateTime createdAt,
    this.photoId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<MedicationScheduleRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? dose,
    Expression<String>? times,
    Expression<String>? glutenStatus,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
    Expression<String>? photoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dose != null) 'dose': dose,
      if (times != null) 'times': times,
      if (glutenStatus != null) 'gluten_status': glutenStatus,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (photoId != null) 'photo_id': photoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationScheduleRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? dose,
    Value<String>? times,
    Value<String>? glutenStatus,
    Value<bool>? active,
    Value<DateTime>? createdAt,
    Value<String?>? photoId,
    Value<int>? rowid,
  }) {
    return MedicationScheduleRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      times: times ?? this.times,
      glutenStatus: glutenStatus ?? this.glutenStatus,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      photoId: photoId ?? this.photoId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
    }
    if (glutenStatus.present) {
      map['gluten_status'] = Variable<String>(glutenStatus.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationScheduleRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('times: $times, ')
          ..write('glutenStatus: $glutenStatus, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('photoId: $photoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeRowsTable extends RecipeRows
    with TableInfo<$RecipeRowsTable, RecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ingredientsMeta = const VerificationMeta(
    'ingredients',
  );
  @override
  late final GeneratedColumn<String> ingredients = GeneratedColumn<String>(
    'ingredients',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<String> steps = GeneratedColumn<String>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    source,
    ingredients,
    steps,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('ingredients')) {
      context.handle(
        _ingredientsMeta,
        ingredients.isAcceptableOrUnknown(
          data['ingredients']!,
          _ingredientsMeta,
        ),
      );
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      ingredients: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredients'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecipeRowsTable createAlias(String alias) {
    return $RecipeRowsTable(attachedDatabase, alias);
  }
}

class RecipeRow extends DataClass implements Insertable<RecipeRow> {
  final String id;
  final String title;
  final String source;
  final String ingredients;
  final String steps;
  final String notes;
  final DateTime createdAt;
  const RecipeRow({
    required this.id,
    required this.title,
    required this.source,
    required this.ingredients,
    required this.steps,
    required this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['source'] = Variable<String>(source);
    map['ingredients'] = Variable<String>(ingredients);
    map['steps'] = Variable<String>(steps);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecipeRowsCompanion toCompanion(bool nullToAbsent) {
    return RecipeRowsCompanion(
      id: Value(id),
      title: Value(title),
      source: Value(source),
      ingredients: Value(ingredients),
      steps: Value(steps),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory RecipeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      source: serializer.fromJson<String>(json['source']),
      ingredients: serializer.fromJson<String>(json['ingredients']),
      steps: serializer.fromJson<String>(json['steps']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'source': serializer.toJson<String>(source),
      'ingredients': serializer.toJson<String>(ingredients),
      'steps': serializer.toJson<String>(steps),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecipeRow copyWith({
    String? id,
    String? title,
    String? source,
    String? ingredients,
    String? steps,
    String? notes,
    DateTime? createdAt,
  }) => RecipeRow(
    id: id ?? this.id,
    title: title ?? this.title,
    source: source ?? this.source,
    ingredients: ingredients ?? this.ingredients,
    steps: steps ?? this.steps,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  RecipeRow copyWithCompanion(RecipeRowsCompanion data) {
    return RecipeRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      source: data.source.present ? data.source.value : this.source,
      ingredients: data.ingredients.present
          ? data.ingredients.value
          : this.ingredients,
      steps: data.steps.present ? data.steps.value : this.steps,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('source: $source, ')
          ..write('ingredients: $ingredients, ')
          ..write('steps: $steps, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, source, ingredients, steps, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.source == this.source &&
          other.ingredients == this.ingredients &&
          other.steps == this.steps &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class RecipeRowsCompanion extends UpdateCompanion<RecipeRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> source;
  final Value<String> ingredients;
  final Value<String> steps;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RecipeRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.source = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.steps = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeRowsCompanion.insert({
    required String id,
    required String title,
    this.source = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.steps = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<RecipeRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? source,
    Expression<String>? ingredients,
    Expression<String>? steps,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (source != null) 'source': source,
      if (ingredients != null) 'ingredients': ingredients,
      if (steps != null) 'steps': steps,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? source,
    Value<String>? ingredients,
    Value<String>? steps,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return RecipeRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      source: source ?? this.source,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (ingredients.present) {
      map['ingredients'] = Variable<String>(ingredients.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(steps.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('source: $source, ')
          ..write('ingredients: $ingredients, ')
          ..write('steps: $steps, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrustedProductRowsTable extends TrustedProductRows
    with TableInfo<$TrustedProductRowsTable, TrustedProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrustedProductRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _markedAtMeta = const VerificationMeta(
    'markedAt',
  );
  @override
  late final GeneratedColumn<DateTime> markedAt = GeneratedColumn<DateTime>(
    'marked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verdictLevelMeta = const VerificationMeta(
    'verdictLevel',
  );
  @override
  late final GeneratedColumn<String> verdictLevel = GeneratedColumn<String>(
    'verdict_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('caution'),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    barcode,
    name,
    markedAt,
    verdictLevel,
    fingerprint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trusted_product_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrustedProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('marked_at')) {
      context.handle(
        _markedAtMeta,
        markedAt.isAcceptableOrUnknown(data['marked_at']!, _markedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_markedAtMeta);
    }
    if (data.containsKey('verdict_level')) {
      context.handle(
        _verdictLevelMeta,
        verdictLevel.isAcceptableOrUnknown(
          data['verdict_level']!,
          _verdictLevelMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  TrustedProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrustedProductRow(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      markedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}marked_at'],
      )!,
      verdictLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict_level'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
    );
  }

  @override
  $TrustedProductRowsTable createAlias(String alias) {
    return $TrustedProductRowsTable(attachedDatabase, alias);
  }
}

class TrustedProductRow extends DataClass
    implements Insertable<TrustedProductRow> {
  final String barcode;
  final String name;
  final DateTime markedAt;

  /// The app verdict level at marking time ('caution').
  final String verdictLevel;

  /// Fingerprint of the label data the verdict was computed from
  /// (see labelDataFingerprint in trusted_product.dart).
  final String fingerprint;
  const TrustedProductRow({
    required this.barcode,
    required this.name,
    required this.markedAt,
    required this.verdictLevel,
    required this.fingerprint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['name'] = Variable<String>(name);
    map['marked_at'] = Variable<DateTime>(markedAt);
    map['verdict_level'] = Variable<String>(verdictLevel);
    map['fingerprint'] = Variable<String>(fingerprint);
    return map;
  }

  TrustedProductRowsCompanion toCompanion(bool nullToAbsent) {
    return TrustedProductRowsCompanion(
      barcode: Value(barcode),
      name: Value(name),
      markedAt: Value(markedAt),
      verdictLevel: Value(verdictLevel),
      fingerprint: Value(fingerprint),
    );
  }

  factory TrustedProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrustedProductRow(
      barcode: serializer.fromJson<String>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      markedAt: serializer.fromJson<DateTime>(json['markedAt']),
      verdictLevel: serializer.fromJson<String>(json['verdictLevel']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'name': serializer.toJson<String>(name),
      'markedAt': serializer.toJson<DateTime>(markedAt),
      'verdictLevel': serializer.toJson<String>(verdictLevel),
      'fingerprint': serializer.toJson<String>(fingerprint),
    };
  }

  TrustedProductRow copyWith({
    String? barcode,
    String? name,
    DateTime? markedAt,
    String? verdictLevel,
    String? fingerprint,
  }) => TrustedProductRow(
    barcode: barcode ?? this.barcode,
    name: name ?? this.name,
    markedAt: markedAt ?? this.markedAt,
    verdictLevel: verdictLevel ?? this.verdictLevel,
    fingerprint: fingerprint ?? this.fingerprint,
  );
  TrustedProductRow copyWithCompanion(TrustedProductRowsCompanion data) {
    return TrustedProductRow(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      markedAt: data.markedAt.present ? data.markedAt.value : this.markedAt,
      verdictLevel: data.verdictLevel.present
          ? data.verdictLevel.value
          : this.verdictLevel,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrustedProductRow(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('markedAt: $markedAt, ')
          ..write('verdictLevel: $verdictLevel, ')
          ..write('fingerprint: $fingerprint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(barcode, name, markedAt, verdictLevel, fingerprint);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrustedProductRow &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.markedAt == this.markedAt &&
          other.verdictLevel == this.verdictLevel &&
          other.fingerprint == this.fingerprint);
}

class TrustedProductRowsCompanion extends UpdateCompanion<TrustedProductRow> {
  final Value<String> barcode;
  final Value<String> name;
  final Value<DateTime> markedAt;
  final Value<String> verdictLevel;
  final Value<String> fingerprint;
  final Value<int> rowid;
  const TrustedProductRowsCompanion({
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.markedAt = const Value.absent(),
    this.verdictLevel = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrustedProductRowsCompanion.insert({
    required String barcode,
    this.name = const Value.absent(),
    required DateTime markedAt,
    this.verdictLevel = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       markedAt = Value(markedAt);
  static Insertable<TrustedProductRow> custom({
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<DateTime>? markedAt,
    Expression<String>? verdictLevel,
    Expression<String>? fingerprint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (markedAt != null) 'marked_at': markedAt,
      if (verdictLevel != null) 'verdict_level': verdictLevel,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrustedProductRowsCompanion copyWith({
    Value<String>? barcode,
    Value<String>? name,
    Value<DateTime>? markedAt,
    Value<String>? verdictLevel,
    Value<String>? fingerprint,
    Value<int>? rowid,
  }) {
    return TrustedProductRowsCompanion(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      markedAt: markedAt ?? this.markedAt,
      verdictLevel: verdictLevel ?? this.verdictLevel,
      fingerprint: fingerprint ?? this.fingerprint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (markedAt.present) {
      map['marked_at'] = Variable<DateTime>(markedAt.value);
    }
    if (verdictLevel.present) {
      map['verdict_level'] = Variable<String>(verdictLevel.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrustedProductRowsCompanion(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('markedAt: $markedAt, ')
          ..write('verdictLevel: $verdictLevel, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareTeamRowsTable extends CareTeamRows
    with TableInfo<$CareTeamRowsTable, CareTeamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareTeamRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _contactMeta = const VerificationMeta(
    'contact',
  );
  @override
  late final GeneratedColumn<String> contact = GeneratedColumn<String>(
    'contact',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [id, name, role, contact, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_team_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareTeamRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('contact')) {
      context.handle(
        _contactMeta,
        contact.isAcceptableOrUnknown(data['contact']!, _contactMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareTeamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareTeamRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      contact: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CareTeamRowsTable createAlias(String alias) {
    return $CareTeamRowsTable(attachedDatabase, alias);
  }
}

class CareTeamRow extends DataClass implements Insertable<CareTeamRow> {
  final String id;
  final String name;
  final String role;
  final String contact;
  final DateTime createdAt;
  const CareTeamRow({
    required this.id,
    required this.name,
    required this.role,
    required this.contact,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['contact'] = Variable<String>(contact);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CareTeamRowsCompanion toCompanion(bool nullToAbsent) {
    return CareTeamRowsCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      contact: Value(contact),
      createdAt: Value(createdAt),
    );
  }

  factory CareTeamRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareTeamRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      contact: serializer.fromJson<String>(json['contact']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'contact': serializer.toJson<String>(contact),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CareTeamRow copyWith({
    String? id,
    String? name,
    String? role,
    String? contact,
    DateTime? createdAt,
  }) => CareTeamRow(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    contact: contact ?? this.contact,
    createdAt: createdAt ?? this.createdAt,
  );
  CareTeamRow copyWithCompanion(CareTeamRowsCompanion data) {
    return CareTeamRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      contact: data.contact.present ? data.contact.value : this.contact,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareTeamRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('contact: $contact, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, role, contact, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareTeamRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.contact == this.contact &&
          other.createdAt == this.createdAt);
}

class CareTeamRowsCompanion extends UpdateCompanion<CareTeamRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  final Value<String> contact;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CareTeamRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.contact = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareTeamRowsCompanion.insert({
    required String id,
    required String name,
    this.role = const Value.absent(),
    this.contact = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<CareTeamRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? contact,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (contact != null) 'contact': contact,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareTeamRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? role,
    Value<String>? contact,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CareTeamRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      contact: contact ?? this.contact,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (contact.present) {
      map['contact'] = Variable<String>(contact.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareTeamRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('contact: $contact, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotoRowsTable extends PhotoRows
    with TableInfo<$PhotoRowsTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, fileName, byteSize, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PhotoRowsTable createAlias(String alias) {
    return $PhotoRowsTable(attachedDatabase, alias);
  }
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  final String id;

  /// File name inside the photos folder (the photo's id with a .jpg
  /// extension); the thumbnail appends _thumb before the extension.
  final String fileName;

  /// Byte size of the stored (downscaled) image file.
  final int byteSize;
  final DateTime createdAt;
  const PhotoRow({
    required this.id,
    required this.fileName,
    required this.byteSize,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['byte_size'] = Variable<int>(byteSize);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PhotoRowsCompanion toCompanion(bool nullToAbsent) {
    return PhotoRowsCompanion(
      id: Value(id),
      fileName: Value(fileName),
      byteSize: Value(byteSize),
      createdAt: Value(createdAt),
    );
  }

  factory PhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'byteSize': serializer.toJson<int>(byteSize),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PhotoRow copyWith({
    String? id,
    String? fileName,
    int? byteSize,
    DateTime? createdAt,
  }) => PhotoRow(
    id: id ?? this.id,
    fileName: fileName ?? this.fileName,
    byteSize: byteSize ?? this.byteSize,
    createdAt: createdAt ?? this.createdAt,
  );
  PhotoRow copyWithCompanion(PhotoRowsCompanion data) {
    return PhotoRow(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('byteSize: $byteSize, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fileName, byteSize, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.byteSize == this.byteSize &&
          other.createdAt == this.createdAt);
}

class PhotoRowsCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<int> byteSize;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PhotoRowsCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoRowsCompanion.insert({
    required String id,
    required String fileName,
    required int byteSize,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       byteSize = Value(byteSize),
       createdAt = Value(createdAt);
  static Insertable<PhotoRow> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<int>? byteSize,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (byteSize != null) 'byte_size': byteSize,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? fileName,
    Value<int>? byteSize,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PhotoRowsCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      byteSize: byteSize ?? this.byteSize,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRowsCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('byteSize: $byteSize, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NetworkCallRowsTable extends NetworkCallRows
    with TableInfo<$NetworkCallRowsTable, NetworkCallRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetworkCallRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endpointClassMeta = const VerificationMeta(
    'endpointClass',
  );
  @override
  late final GeneratedColumn<String> endpointClass = GeneratedColumn<String>(
    'endpoint_class',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ok'),
  );
  static const VerificationMeta _responseBytesMeta = const VerificationMeta(
    'responseBytes',
  );
  @override
  late final GeneratedColumn<int> responseBytes = GeneratedColumn<int>(
    'response_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    endpointClass,
    detail,
    outcome,
    responseBytes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'network_call_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<NetworkCallRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('endpoint_class')) {
      context.handle(
        _endpointClassMeta,
        endpointClass.isAcceptableOrUnknown(
          data['endpoint_class']!,
          _endpointClassMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endpointClassMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('response_bytes')) {
      context.handle(
        _responseBytesMeta,
        responseBytes.isAcceptableOrUnknown(
          data['response_bytes']!,
          _responseBytesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetworkCallRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetworkCallRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      endpointClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint_class'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      responseBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_bytes'],
      ),
    );
  }

  @override
  $NetworkCallRowsTable createAlias(String alias) {
    return $NetworkCallRowsTable(attachedDatabase, alias);
  }
}

class NetworkCallRow extends DataClass implements Insertable<NetworkCallRow> {
  final String id;
  final DateTime at;

  /// Call kind: 'barcode_lookup' (the Open Food Facts product call)
  /// or 'brave_backup_lookup' (the Brave web-search backup call).
  final String endpointClass;

  /// What was sent: the barcode digits for a lookup.
  final String detail;

  /// 'ok', 'not_found', or 'error'.
  final String outcome;

  /// Response body size in bytes, when a response arrived.
  final int? responseBytes;
  const NetworkCallRow({
    required this.id,
    required this.at,
    required this.endpointClass,
    required this.detail,
    required this.outcome,
    this.responseBytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<DateTime>(at);
    map['endpoint_class'] = Variable<String>(endpointClass);
    map['detail'] = Variable<String>(detail);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || responseBytes != null) {
      map['response_bytes'] = Variable<int>(responseBytes);
    }
    return map;
  }

  NetworkCallRowsCompanion toCompanion(bool nullToAbsent) {
    return NetworkCallRowsCompanion(
      id: Value(id),
      at: Value(at),
      endpointClass: Value(endpointClass),
      detail: Value(detail),
      outcome: Value(outcome),
      responseBytes: responseBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(responseBytes),
    );
  }

  factory NetworkCallRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetworkCallRow(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      endpointClass: serializer.fromJson<String>(json['endpointClass']),
      detail: serializer.fromJson<String>(json['detail']),
      outcome: serializer.fromJson<String>(json['outcome']),
      responseBytes: serializer.fromJson<int?>(json['responseBytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<DateTime>(at),
      'endpointClass': serializer.toJson<String>(endpointClass),
      'detail': serializer.toJson<String>(detail),
      'outcome': serializer.toJson<String>(outcome),
      'responseBytes': serializer.toJson<int?>(responseBytes),
    };
  }

  NetworkCallRow copyWith({
    String? id,
    DateTime? at,
    String? endpointClass,
    String? detail,
    String? outcome,
    Value<int?> responseBytes = const Value.absent(),
  }) => NetworkCallRow(
    id: id ?? this.id,
    at: at ?? this.at,
    endpointClass: endpointClass ?? this.endpointClass,
    detail: detail ?? this.detail,
    outcome: outcome ?? this.outcome,
    responseBytes: responseBytes.present
        ? responseBytes.value
        : this.responseBytes,
  );
  NetworkCallRow copyWithCompanion(NetworkCallRowsCompanion data) {
    return NetworkCallRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      endpointClass: data.endpointClass.present
          ? data.endpointClass.value
          : this.endpointClass,
      detail: data.detail.present ? data.detail.value : this.detail,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      responseBytes: data.responseBytes.present
          ? data.responseBytes.value
          : this.responseBytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetworkCallRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('endpointClass: $endpointClass, ')
          ..write('detail: $detail, ')
          ..write('outcome: $outcome, ')
          ..write('responseBytes: $responseBytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, endpointClass, detail, outcome, responseBytes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetworkCallRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.endpointClass == this.endpointClass &&
          other.detail == this.detail &&
          other.outcome == this.outcome &&
          other.responseBytes == this.responseBytes);
}

class NetworkCallRowsCompanion extends UpdateCompanion<NetworkCallRow> {
  final Value<String> id;
  final Value<DateTime> at;
  final Value<String> endpointClass;
  final Value<String> detail;
  final Value<String> outcome;
  final Value<int?> responseBytes;
  final Value<int> rowid;
  const NetworkCallRowsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.endpointClass = const Value.absent(),
    this.detail = const Value.absent(),
    this.outcome = const Value.absent(),
    this.responseBytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NetworkCallRowsCompanion.insert({
    required String id,
    required DateTime at,
    required String endpointClass,
    this.detail = const Value.absent(),
    this.outcome = const Value.absent(),
    this.responseBytes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       endpointClass = Value(endpointClass);
  static Insertable<NetworkCallRow> custom({
    Expression<String>? id,
    Expression<DateTime>? at,
    Expression<String>? endpointClass,
    Expression<String>? detail,
    Expression<String>? outcome,
    Expression<int>? responseBytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (endpointClass != null) 'endpoint_class': endpointClass,
      if (detail != null) 'detail': detail,
      if (outcome != null) 'outcome': outcome,
      if (responseBytes != null) 'response_bytes': responseBytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NetworkCallRowsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? at,
    Value<String>? endpointClass,
    Value<String>? detail,
    Value<String>? outcome,
    Value<int?>? responseBytes,
    Value<int>? rowid,
  }) {
    return NetworkCallRowsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      endpointClass: endpointClass ?? this.endpointClass,
      detail: detail ?? this.detail,
      outcome: outcome ?? this.outcome,
      responseBytes: responseBytes ?? this.responseBytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (endpointClass.present) {
      map['endpoint_class'] = Variable<String>(endpointClass.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (responseBytes.present) {
      map['response_bytes'] = Variable<int>(responseBytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetworkCallRowsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('endpointClass: $endpointClass, ')
          ..write('detail: $detail, ')
          ..write('outcome: $outcome, ')
          ..write('responseBytes: $responseBytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FlareEpisodeRowsTable extends FlareEpisodeRows
    with TableInfo<$FlareEpisodeRowsTable, FlareEpisodeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlareEpisodeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<String> packId = GeneratedColumn<String>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yao'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('suggested'),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('app'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triggersMeta = const VerificationMeta(
    'triggers',
  );
  @override
  late final GeneratedColumn<String> triggers = GeneratedColumn<String>(
    'triggers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _whatHelpedMeta = const VerificationMeta(
    'whatHelped',
  );
  @override
  late final GeneratedColumn<String> whatHelped = GeneratedColumn<String>(
    'what_helped',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packId,
    startedAt,
    endedAt,
    status,
    origin,
    notes,
    createdAt,
    updatedAt,
    severity,
    triggers,
    whatHelped,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flare_episode_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FlareEpisodeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('triggers')) {
      context.handle(
        _triggersMeta,
        triggers.isAcceptableOrUnknown(data['triggers']!, _triggersMeta),
      );
    }
    if (data.containsKey('what_helped')) {
      context.handle(
        _whatHelpedMeta,
        whatHelped.isAcceptableOrUnknown(data['what_helped']!, _whatHelpedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FlareEpisodeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlareEpisodeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      ),
      triggers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triggers'],
      )!,
      whatHelped: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}what_helped'],
      )!,
    );
  }

  @override
  $FlareEpisodeRowsTable createAlias(String alias) {
    return $FlareEpisodeRowsTable(attachedDatabase, alias);
  }
}

class FlareEpisodeRow extends DataClass implements Insertable<FlareEpisodeRow> {
  final String id;
  final String packId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String status;
  final String origin;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Flare detail (schema v16, v34): peak severity 0-5
  /// (null when not recorded), suspected triggers and what
  /// helped, in the user's own words. Never dosing advice.
  final int? severity;
  final String triggers;
  final String whatHelped;
  const FlareEpisodeRow({
    required this.id,
    required this.packId,
    required this.startedAt,
    this.endedAt,
    required this.status,
    required this.origin,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.severity,
    required this.triggers,
    required this.whatHelped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pack_id'] = Variable<String>(packId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['status'] = Variable<String>(status);
    map['origin'] = Variable<String>(origin);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || severity != null) {
      map['severity'] = Variable<int>(severity);
    }
    map['triggers'] = Variable<String>(triggers);
    map['what_helped'] = Variable<String>(whatHelped);
    return map;
  }

  FlareEpisodeRowsCompanion toCompanion(bool nullToAbsent) {
    return FlareEpisodeRowsCompanion(
      id: Value(id),
      packId: Value(packId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      status: Value(status),
      origin: Value(origin),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      severity: severity == null && nullToAbsent
          ? const Value.absent()
          : Value(severity),
      triggers: Value(triggers),
      whatHelped: Value(whatHelped),
    );
  }

  factory FlareEpisodeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlareEpisodeRow(
      id: serializer.fromJson<String>(json['id']),
      packId: serializer.fromJson<String>(json['packId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      status: serializer.fromJson<String>(json['status']),
      origin: serializer.fromJson<String>(json['origin']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      severity: serializer.fromJson<int?>(json['severity']),
      triggers: serializer.fromJson<String>(json['triggers']),
      whatHelped: serializer.fromJson<String>(json['whatHelped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packId': serializer.toJson<String>(packId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'status': serializer.toJson<String>(status),
      'origin': serializer.toJson<String>(origin),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'severity': serializer.toJson<int?>(severity),
      'triggers': serializer.toJson<String>(triggers),
      'whatHelped': serializer.toJson<String>(whatHelped),
    };
  }

  FlareEpisodeRow copyWith({
    String? id,
    String? packId,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? status,
    String? origin,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> severity = const Value.absent(),
    String? triggers,
    String? whatHelped,
  }) => FlareEpisodeRow(
    id: id ?? this.id,
    packId: packId ?? this.packId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    status: status ?? this.status,
    origin: origin ?? this.origin,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    severity: severity.present ? severity.value : this.severity,
    triggers: triggers ?? this.triggers,
    whatHelped: whatHelped ?? this.whatHelped,
  );
  FlareEpisodeRow copyWithCompanion(FlareEpisodeRowsCompanion data) {
    return FlareEpisodeRow(
      id: data.id.present ? data.id.value : this.id,
      packId: data.packId.present ? data.packId.value : this.packId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      status: data.status.present ? data.status.value : this.status,
      origin: data.origin.present ? data.origin.value : this.origin,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      severity: data.severity.present ? data.severity.value : this.severity,
      triggers: data.triggers.present ? data.triggers.value : this.triggers,
      whatHelped: data.whatHelped.present
          ? data.whatHelped.value
          : this.whatHelped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlareEpisodeRow(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status, ')
          ..write('origin: $origin, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('severity: $severity, ')
          ..write('triggers: $triggers, ')
          ..write('whatHelped: $whatHelped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packId,
    startedAt,
    endedAt,
    status,
    origin,
    notes,
    createdAt,
    updatedAt,
    severity,
    triggers,
    whatHelped,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlareEpisodeRow &&
          other.id == this.id &&
          other.packId == this.packId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.status == this.status &&
          other.origin == this.origin &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.severity == this.severity &&
          other.triggers == this.triggers &&
          other.whatHelped == this.whatHelped);
}

class FlareEpisodeRowsCompanion extends UpdateCompanion<FlareEpisodeRow> {
  final Value<String> id;
  final Value<String> packId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> status;
  final Value<String> origin;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> severity;
  final Value<String> triggers;
  final Value<String> whatHelped;
  final Value<int> rowid;
  const FlareEpisodeRowsCompanion({
    this.id = const Value.absent(),
    this.packId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.origin = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.severity = const Value.absent(),
    this.triggers = const Value.absent(),
    this.whatHelped = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FlareEpisodeRowsCompanion.insert({
    required String id,
    this.packId = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.origin = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.severity = const Value.absent(),
    this.triggers = const Value.absent(),
    this.whatHelped = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FlareEpisodeRow> custom({
    Expression<String>? id,
    Expression<String>? packId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? status,
    Expression<String>? origin,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? severity,
    Expression<String>? triggers,
    Expression<String>? whatHelped,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packId != null) 'pack_id': packId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (status != null) 'status': status,
      if (origin != null) 'origin': origin,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (severity != null) 'severity': severity,
      if (triggers != null) 'triggers': triggers,
      if (whatHelped != null) 'what_helped': whatHelped,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FlareEpisodeRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? packId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? status,
    Value<String>? origin,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? severity,
    Value<String>? triggers,
    Value<String>? whatHelped,
    Value<int>? rowid,
  }) {
    return FlareEpisodeRowsCompanion(
      id: id ?? this.id,
      packId: packId ?? this.packId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      origin: origin ?? this.origin,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      severity: severity ?? this.severity,
      triggers: triggers ?? this.triggers,
      whatHelped: whatHelped ?? this.whatHelped,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<String>(packId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    if (triggers.present) {
      map['triggers'] = Variable<String>(triggers.value);
    }
    if (whatHelped.present) {
      map['what_helped'] = Variable<String>(whatHelped.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlareEpisodeRowsCompanion(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status, ')
          ..write('origin: $origin, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('severity: $severity, ')
          ..write('triggers: $triggers, ')
          ..write('whatHelped: $whatHelped, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodeMedResponseRowsTable extends EpisodeMedResponseRows
    with TableInfo<$EpisodeMedResponseRowsTable, EpisodeMedResponseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodeMedResponseRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _medicationNameMeta = const VerificationMeta(
    'medicationName',
  );
  @override
  late final GeneratedColumn<String> medicationName = GeneratedColumn<String>(
    'medication_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
    'dose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _verdictMeta = const VerificationMeta(
    'verdict',
  );
  @override
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    episodeId,
    medicationName,
    dose,
    verdict,
    notes,
    recordedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episode_med_response_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodeMedResponseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('medication_name')) {
      context.handle(
        _medicationNameMeta,
        medicationName.isAcceptableOrUnknown(
          data['medication_name']!,
          _medicationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationNameMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
        _doseMeta,
        dose.isAcceptableOrUnknown(data['dose']!, _doseMeta),
      );
    }
    if (data.containsKey('verdict')) {
      context.handle(
        _verdictMeta,
        verdict.isAcceptableOrUnknown(data['verdict']!, _verdictMeta),
      );
    } else if (isInserting) {
      context.missing(_verdictMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpisodeMedResponseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodeMedResponseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      medicationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_name'],
      )!,
      dose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose'],
      )!,
      verdict: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EpisodeMedResponseRowsTable createAlias(String alias) {
    return $EpisodeMedResponseRowsTable(attachedDatabase, alias);
  }
}

class EpisodeMedResponseRow extends DataClass
    implements Insertable<EpisodeMedResponseRow> {
  final String id;
  final String? episodeId;
  final String medicationName;
  final String dose;
  final String verdict;
  final String notes;
  final DateTime recordedAt;
  final DateTime createdAt;
  const EpisodeMedResponseRow({
    required this.id,
    this.episodeId,
    required this.medicationName,
    required this.dose,
    required this.verdict,
    required this.notes,
    required this.recordedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || episodeId != null) {
      map['episode_id'] = Variable<String>(episodeId);
    }
    map['medication_name'] = Variable<String>(medicationName);
    map['dose'] = Variable<String>(dose);
    map['verdict'] = Variable<String>(verdict);
    map['notes'] = Variable<String>(notes);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EpisodeMedResponseRowsCompanion toCompanion(bool nullToAbsent) {
    return EpisodeMedResponseRowsCompanion(
      id: Value(id),
      episodeId: episodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeId),
      medicationName: Value(medicationName),
      dose: Value(dose),
      verdict: Value(verdict),
      notes: Value(notes),
      recordedAt: Value(recordedAt),
      createdAt: Value(createdAt),
    );
  }

  factory EpisodeMedResponseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpisodeMedResponseRow(
      id: serializer.fromJson<String>(json['id']),
      episodeId: serializer.fromJson<String?>(json['episodeId']),
      medicationName: serializer.fromJson<String>(json['medicationName']),
      dose: serializer.fromJson<String>(json['dose']),
      verdict: serializer.fromJson<String>(json['verdict']),
      notes: serializer.fromJson<String>(json['notes']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'episodeId': serializer.toJson<String?>(episodeId),
      'medicationName': serializer.toJson<String>(medicationName),
      'dose': serializer.toJson<String>(dose),
      'verdict': serializer.toJson<String>(verdict),
      'notes': serializer.toJson<String>(notes),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EpisodeMedResponseRow copyWith({
    String? id,
    Value<String?> episodeId = const Value.absent(),
    String? medicationName,
    String? dose,
    String? verdict,
    String? notes,
    DateTime? recordedAt,
    DateTime? createdAt,
  }) => EpisodeMedResponseRow(
    id: id ?? this.id,
    episodeId: episodeId.present ? episodeId.value : this.episodeId,
    medicationName: medicationName ?? this.medicationName,
    dose: dose ?? this.dose,
    verdict: verdict ?? this.verdict,
    notes: notes ?? this.notes,
    recordedAt: recordedAt ?? this.recordedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  EpisodeMedResponseRow copyWithCompanion(
    EpisodeMedResponseRowsCompanion data,
  ) {
    return EpisodeMedResponseRow(
      id: data.id.present ? data.id.value : this.id,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      medicationName: data.medicationName.present
          ? data.medicationName.value
          : this.medicationName,
      dose: data.dose.present ? data.dose.value : this.dose,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
      notes: data.notes.present ? data.notes.value : this.notes,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeMedResponseRow(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('medicationName: $medicationName, ')
          ..write('dose: $dose, ')
          ..write('verdict: $verdict, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    episodeId,
    medicationName,
    dose,
    verdict,
    notes,
    recordedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpisodeMedResponseRow &&
          other.id == this.id &&
          other.episodeId == this.episodeId &&
          other.medicationName == this.medicationName &&
          other.dose == this.dose &&
          other.verdict == this.verdict &&
          other.notes == this.notes &&
          other.recordedAt == this.recordedAt &&
          other.createdAt == this.createdAt);
}

class EpisodeMedResponseRowsCompanion
    extends UpdateCompanion<EpisodeMedResponseRow> {
  final Value<String> id;
  final Value<String?> episodeId;
  final Value<String> medicationName;
  final Value<String> dose;
  final Value<String> verdict;
  final Value<String> notes;
  final Value<DateTime> recordedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EpisodeMedResponseRowsCompanion({
    this.id = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.medicationName = const Value.absent(),
    this.dose = const Value.absent(),
    this.verdict = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodeMedResponseRowsCompanion.insert({
    required String id,
    this.episodeId = const Value.absent(),
    required String medicationName,
    this.dose = const Value.absent(),
    required String verdict,
    this.notes = const Value.absent(),
    required DateTime recordedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       medicationName = Value(medicationName),
       verdict = Value(verdict),
       recordedAt = Value(recordedAt),
       createdAt = Value(createdAt);
  static Insertable<EpisodeMedResponseRow> custom({
    Expression<String>? id,
    Expression<String>? episodeId,
    Expression<String>? medicationName,
    Expression<String>? dose,
    Expression<String>? verdict,
    Expression<String>? notes,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (episodeId != null) 'episode_id': episodeId,
      if (medicationName != null) 'medication_name': medicationName,
      if (dose != null) 'dose': dose,
      if (verdict != null) 'verdict': verdict,
      if (notes != null) 'notes': notes,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodeMedResponseRowsCompanion copyWith({
    Value<String>? id,
    Value<String?>? episodeId,
    Value<String>? medicationName,
    Value<String>? dose,
    Value<String>? verdict,
    Value<String>? notes,
    Value<DateTime>? recordedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EpisodeMedResponseRowsCompanion(
      id: id ?? this.id,
      episodeId: episodeId ?? this.episodeId,
      medicationName: medicationName ?? this.medicationName,
      dose: dose ?? this.dose,
      verdict: verdict ?? this.verdict,
      notes: notes ?? this.notes,
      recordedAt: recordedAt ?? this.recordedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (medicationName.present) {
      map['medication_name'] = Variable<String>(medicationName.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(verdict.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeMedResponseRowsCompanion(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('medicationName: $medicationName, ')
          ..write('dose: $dose, ')
          ..write('verdict: $verdict, ')
          ..write('notes: $notes, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodeFlagOverrideRowsTable extends EpisodeFlagOverrideRows
    with TableInfo<$EpisodeFlagOverrideRowsTable, EpisodeFlagOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodeFlagOverrideRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordKindMeta = const VerificationMeta(
    'recordKind',
  );
  @override
  late final GeneratedColumn<String> recordKind = GeneratedColumn<String>(
    'record_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detachedMeta = const VerificationMeta(
    'detached',
  );
  @override
  late final GeneratedColumn<bool> detached = GeneratedColumn<bool>(
    'detached',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("detached" IN (0, 1))',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordKind,
    recordId,
    episodeId,
    detached,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episode_flag_override_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodeFlagOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('record_kind')) {
      context.handle(
        _recordKindMeta,
        recordKind.isAcceptableOrUnknown(data['record_kind']!, _recordKindMeta),
      );
    } else if (isInserting) {
      context.missing(_recordKindMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('detached')) {
      context.handle(
        _detachedMeta,
        detached.isAcceptableOrUnknown(data['detached']!, _detachedMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpisodeFlagOverrideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodeFlagOverrideRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_kind'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      detached: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}detached'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EpisodeFlagOverrideRowsTable createAlias(String alias) {
    return $EpisodeFlagOverrideRowsTable(attachedDatabase, alias);
  }
}

class EpisodeFlagOverrideRow extends DataClass
    implements Insertable<EpisodeFlagOverrideRow> {
  final String id;
  final String recordKind;
  final String recordId;
  final String? episodeId;
  final bool detached;
  final DateTime updatedAt;
  const EpisodeFlagOverrideRow({
    required this.id,
    required this.recordKind,
    required this.recordId,
    this.episodeId,
    required this.detached,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['record_kind'] = Variable<String>(recordKind);
    map['record_id'] = Variable<String>(recordId);
    if (!nullToAbsent || episodeId != null) {
      map['episode_id'] = Variable<String>(episodeId);
    }
    map['detached'] = Variable<bool>(detached);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EpisodeFlagOverrideRowsCompanion toCompanion(bool nullToAbsent) {
    return EpisodeFlagOverrideRowsCompanion(
      id: Value(id),
      recordKind: Value(recordKind),
      recordId: Value(recordId),
      episodeId: episodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeId),
      detached: Value(detached),
      updatedAt: Value(updatedAt),
    );
  }

  factory EpisodeFlagOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpisodeFlagOverrideRow(
      id: serializer.fromJson<String>(json['id']),
      recordKind: serializer.fromJson<String>(json['recordKind']),
      recordId: serializer.fromJson<String>(json['recordId']),
      episodeId: serializer.fromJson<String?>(json['episodeId']),
      detached: serializer.fromJson<bool>(json['detached']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordKind': serializer.toJson<String>(recordKind),
      'recordId': serializer.toJson<String>(recordId),
      'episodeId': serializer.toJson<String?>(episodeId),
      'detached': serializer.toJson<bool>(detached),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EpisodeFlagOverrideRow copyWith({
    String? id,
    String? recordKind,
    String? recordId,
    Value<String?> episodeId = const Value.absent(),
    bool? detached,
    DateTime? updatedAt,
  }) => EpisodeFlagOverrideRow(
    id: id ?? this.id,
    recordKind: recordKind ?? this.recordKind,
    recordId: recordId ?? this.recordId,
    episodeId: episodeId.present ? episodeId.value : this.episodeId,
    detached: detached ?? this.detached,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EpisodeFlagOverrideRow copyWithCompanion(
    EpisodeFlagOverrideRowsCompanion data,
  ) {
    return EpisodeFlagOverrideRow(
      id: data.id.present ? data.id.value : this.id,
      recordKind: data.recordKind.present
          ? data.recordKind.value
          : this.recordKind,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      detached: data.detached.present ? data.detached.value : this.detached,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeFlagOverrideRow(')
          ..write('id: $id, ')
          ..write('recordKind: $recordKind, ')
          ..write('recordId: $recordId, ')
          ..write('episodeId: $episodeId, ')
          ..write('detached: $detached, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, recordKind, recordId, episodeId, detached, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpisodeFlagOverrideRow &&
          other.id == this.id &&
          other.recordKind == this.recordKind &&
          other.recordId == this.recordId &&
          other.episodeId == this.episodeId &&
          other.detached == this.detached &&
          other.updatedAt == this.updatedAt);
}

class EpisodeFlagOverrideRowsCompanion
    extends UpdateCompanion<EpisodeFlagOverrideRow> {
  final Value<String> id;
  final Value<String> recordKind;
  final Value<String> recordId;
  final Value<String?> episodeId;
  final Value<bool> detached;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EpisodeFlagOverrideRowsCompanion({
    this.id = const Value.absent(),
    this.recordKind = const Value.absent(),
    this.recordId = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.detached = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodeFlagOverrideRowsCompanion.insert({
    required String id,
    required String recordKind,
    required String recordId,
    this.episodeId = const Value.absent(),
    this.detached = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordKind = Value(recordKind),
       recordId = Value(recordId),
       updatedAt = Value(updatedAt);
  static Insertable<EpisodeFlagOverrideRow> custom({
    Expression<String>? id,
    Expression<String>? recordKind,
    Expression<String>? recordId,
    Expression<String>? episodeId,
    Expression<bool>? detached,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordKind != null) 'record_kind': recordKind,
      if (recordId != null) 'record_id': recordId,
      if (episodeId != null) 'episode_id': episodeId,
      if (detached != null) 'detached': detached,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodeFlagOverrideRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? recordKind,
    Value<String>? recordId,
    Value<String?>? episodeId,
    Value<bool>? detached,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EpisodeFlagOverrideRowsCompanion(
      id: id ?? this.id,
      recordKind: recordKind ?? this.recordKind,
      recordId: recordId ?? this.recordId,
      episodeId: episodeId ?? this.episodeId,
      detached: detached ?? this.detached,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordKind.present) {
      map['record_kind'] = Variable<String>(recordKind.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (detached.present) {
      map['detached'] = Variable<bool>(detached.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeFlagOverrideRowsCompanion(')
          ..write('id: $id, ')
          ..write('recordKind: $recordKind, ')
          ..write('recordId: $recordId, ')
          ..write('episodeId: $episodeId, ')
          ..write('detached: $detached, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentRecordRowsTable extends DocumentRecordRows
    with TableInfo<$DocumentRecordRowsTable, DocumentRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentRecordRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentDateMeta = const VerificationMeta(
    'documentDate',
  );
  @override
  late final GeneratedColumn<DateTime> documentDate = GeneratedColumn<DateTime>(
    'document_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractedTextMeta = const VerificationMeta(
    'extractedText',
  );
  @override
  late final GeneratedColumn<String> extractedText = GeneratedColumn<String>(
    'extracted_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _heartRateBpmMeta = const VerificationMeta(
    'heartRateBpm',
  );
  @override
  late final GeneratedColumn<int> heartRateBpm = GeneratedColumn<int>(
    'heart_rate_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rhythmMeta = const VerificationMeta('rhythm');
  @override
  late final GeneratedColumn<String> rhythm = GeneratedColumn<String>(
    'rhythm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prIntervalMsMeta = const VerificationMeta(
    'prIntervalMs',
  );
  @override
  late final GeneratedColumn<int> prIntervalMs = GeneratedColumn<int>(
    'pr_interval_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qrsDurationMsMeta = const VerificationMeta(
    'qrsDurationMs',
  );
  @override
  late final GeneratedColumn<int> qrsDurationMs = GeneratedColumn<int>(
    'qrs_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qtcIntervalMsMeta = const VerificationMeta(
    'qtcIntervalMs',
  );
  @override
  late final GeneratedColumn<int> qtcIntervalMs = GeneratedColumn<int>(
    'qtc_interval_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _axisDegreesMeta = const VerificationMeta(
    'axisDegrees',
  );
  @override
  late final GeneratedColumn<int> axisDegrees = GeneratedColumn<int>(
    'axis_degrees',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _interpretationMeta = const VerificationMeta(
    'interpretation',
  );
  @override
  late final GeneratedColumn<String> interpretation = GeneratedColumn<String>(
    'interpretation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    title,
    sourceName,
    fileName,
    byteSize,
    importedAt,
    documentDate,
    extractedText,
    heartRateBpm,
    rhythm,
    prIntervalMs,
    qrsDurationMs,
    qtcIntervalMs,
    axisDegrees,
    interpretation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_record_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('document_date')) {
      context.handle(
        _documentDateMeta,
        documentDate.isAcceptableOrUnknown(
          data['document_date']!,
          _documentDateMeta,
        ),
      );
    }
    if (data.containsKey('extracted_text')) {
      context.handle(
        _extractedTextMeta,
        extractedText.isAcceptableOrUnknown(
          data['extracted_text']!,
          _extractedTextMeta,
        ),
      );
    }
    if (data.containsKey('heart_rate_bpm')) {
      context.handle(
        _heartRateBpmMeta,
        heartRateBpm.isAcceptableOrUnknown(
          data['heart_rate_bpm']!,
          _heartRateBpmMeta,
        ),
      );
    }
    if (data.containsKey('rhythm')) {
      context.handle(
        _rhythmMeta,
        rhythm.isAcceptableOrUnknown(data['rhythm']!, _rhythmMeta),
      );
    }
    if (data.containsKey('pr_interval_ms')) {
      context.handle(
        _prIntervalMsMeta,
        prIntervalMs.isAcceptableOrUnknown(
          data['pr_interval_ms']!,
          _prIntervalMsMeta,
        ),
      );
    }
    if (data.containsKey('qrs_duration_ms')) {
      context.handle(
        _qrsDurationMsMeta,
        qrsDurationMs.isAcceptableOrUnknown(
          data['qrs_duration_ms']!,
          _qrsDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('qtc_interval_ms')) {
      context.handle(
        _qtcIntervalMsMeta,
        qtcIntervalMs.isAcceptableOrUnknown(
          data['qtc_interval_ms']!,
          _qtcIntervalMsMeta,
        ),
      );
    }
    if (data.containsKey('axis_degrees')) {
      context.handle(
        _axisDegreesMeta,
        axisDegrees.isAcceptableOrUnknown(
          data['axis_degrees']!,
          _axisDegreesMeta,
        ),
      );
    }
    if (data.containsKey('interpretation')) {
      context.handle(
        _interpretationMeta,
        interpretation.isAcceptableOrUnknown(
          data['interpretation']!,
          _interpretationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
      documentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}document_date'],
      ),
      extractedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_text'],
      )!,
      heartRateBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate_bpm'],
      ),
      rhythm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rhythm'],
      ),
      prIntervalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pr_interval_ms'],
      ),
      qrsDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qrs_duration_ms'],
      ),
      qtcIntervalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qtc_interval_ms'],
      ),
      axisDegrees: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}axis_degrees'],
      ),
      interpretation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interpretation'],
      ),
    );
  }

  @override
  $DocumentRecordRowsTable createAlias(String alias) {
    return $DocumentRecordRowsTable(attachedDatabase, alias);
  }
}

class DocumentRecordRow extends DataClass
    implements Insertable<DocumentRecordRow> {
  final String id;

  /// 'ekg' or 'report' (DocumentRecord.kindEkg / kindReport).
  final String kind;
  final String title;

  /// The picked file's original name, for provenance.
  final String sourceName;

  /// The stored file's name inside the documents folder.
  final String fileName;
  final int byteSize;
  final DateTime importedAt;

  /// The date printed on the document, when one could be read.
  final DateTime? documentDate;

  /// The full text extracted from the PDF ('' when none was
  /// readable — a scanned image, most likely).
  final String extractedText;
  final int? heartRateBpm;
  final String? rhythm;
  final int? prIntervalMs;
  final int? qrsDurationMs;
  final int? qtcIntervalMs;
  final int? axisDegrees;
  final String? interpretation;
  const DocumentRecordRow({
    required this.id,
    required this.kind,
    required this.title,
    required this.sourceName,
    required this.fileName,
    required this.byteSize,
    required this.importedAt,
    this.documentDate,
    required this.extractedText,
    this.heartRateBpm,
    this.rhythm,
    this.prIntervalMs,
    this.qrsDurationMs,
    this.qtcIntervalMs,
    this.axisDegrees,
    this.interpretation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['source_name'] = Variable<String>(sourceName);
    map['file_name'] = Variable<String>(fileName);
    map['byte_size'] = Variable<int>(byteSize);
    map['imported_at'] = Variable<DateTime>(importedAt);
    if (!nullToAbsent || documentDate != null) {
      map['document_date'] = Variable<DateTime>(documentDate);
    }
    map['extracted_text'] = Variable<String>(extractedText);
    if (!nullToAbsent || heartRateBpm != null) {
      map['heart_rate_bpm'] = Variable<int>(heartRateBpm);
    }
    if (!nullToAbsent || rhythm != null) {
      map['rhythm'] = Variable<String>(rhythm);
    }
    if (!nullToAbsent || prIntervalMs != null) {
      map['pr_interval_ms'] = Variable<int>(prIntervalMs);
    }
    if (!nullToAbsent || qrsDurationMs != null) {
      map['qrs_duration_ms'] = Variable<int>(qrsDurationMs);
    }
    if (!nullToAbsent || qtcIntervalMs != null) {
      map['qtc_interval_ms'] = Variable<int>(qtcIntervalMs);
    }
    if (!nullToAbsent || axisDegrees != null) {
      map['axis_degrees'] = Variable<int>(axisDegrees);
    }
    if (!nullToAbsent || interpretation != null) {
      map['interpretation'] = Variable<String>(interpretation);
    }
    return map;
  }

  DocumentRecordRowsCompanion toCompanion(bool nullToAbsent) {
    return DocumentRecordRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      title: Value(title),
      sourceName: Value(sourceName),
      fileName: Value(fileName),
      byteSize: Value(byteSize),
      importedAt: Value(importedAt),
      documentDate: documentDate == null && nullToAbsent
          ? const Value.absent()
          : Value(documentDate),
      extractedText: Value(extractedText),
      heartRateBpm: heartRateBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRateBpm),
      rhythm: rhythm == null && nullToAbsent
          ? const Value.absent()
          : Value(rhythm),
      prIntervalMs: prIntervalMs == null && nullToAbsent
          ? const Value.absent()
          : Value(prIntervalMs),
      qrsDurationMs: qrsDurationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(qrsDurationMs),
      qtcIntervalMs: qtcIntervalMs == null && nullToAbsent
          ? const Value.absent()
          : Value(qtcIntervalMs),
      axisDegrees: axisDegrees == null && nullToAbsent
          ? const Value.absent()
          : Value(axisDegrees),
      interpretation: interpretation == null && nullToAbsent
          ? const Value.absent()
          : Value(interpretation),
    );
  }

  factory DocumentRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRecordRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      fileName: serializer.fromJson<String>(json['fileName']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      documentDate: serializer.fromJson<DateTime?>(json['documentDate']),
      extractedText: serializer.fromJson<String>(json['extractedText']),
      heartRateBpm: serializer.fromJson<int?>(json['heartRateBpm']),
      rhythm: serializer.fromJson<String?>(json['rhythm']),
      prIntervalMs: serializer.fromJson<int?>(json['prIntervalMs']),
      qrsDurationMs: serializer.fromJson<int?>(json['qrsDurationMs']),
      qtcIntervalMs: serializer.fromJson<int?>(json['qtcIntervalMs']),
      axisDegrees: serializer.fromJson<int?>(json['axisDegrees']),
      interpretation: serializer.fromJson<String?>(json['interpretation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'sourceName': serializer.toJson<String>(sourceName),
      'fileName': serializer.toJson<String>(fileName),
      'byteSize': serializer.toJson<int>(byteSize),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'documentDate': serializer.toJson<DateTime?>(documentDate),
      'extractedText': serializer.toJson<String>(extractedText),
      'heartRateBpm': serializer.toJson<int?>(heartRateBpm),
      'rhythm': serializer.toJson<String?>(rhythm),
      'prIntervalMs': serializer.toJson<int?>(prIntervalMs),
      'qrsDurationMs': serializer.toJson<int?>(qrsDurationMs),
      'qtcIntervalMs': serializer.toJson<int?>(qtcIntervalMs),
      'axisDegrees': serializer.toJson<int?>(axisDegrees),
      'interpretation': serializer.toJson<String?>(interpretation),
    };
  }

  DocumentRecordRow copyWith({
    String? id,
    String? kind,
    String? title,
    String? sourceName,
    String? fileName,
    int? byteSize,
    DateTime? importedAt,
    Value<DateTime?> documentDate = const Value.absent(),
    String? extractedText,
    Value<int?> heartRateBpm = const Value.absent(),
    Value<String?> rhythm = const Value.absent(),
    Value<int?> prIntervalMs = const Value.absent(),
    Value<int?> qrsDurationMs = const Value.absent(),
    Value<int?> qtcIntervalMs = const Value.absent(),
    Value<int?> axisDegrees = const Value.absent(),
    Value<String?> interpretation = const Value.absent(),
  }) => DocumentRecordRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    sourceName: sourceName ?? this.sourceName,
    fileName: fileName ?? this.fileName,
    byteSize: byteSize ?? this.byteSize,
    importedAt: importedAt ?? this.importedAt,
    documentDate: documentDate.present ? documentDate.value : this.documentDate,
    extractedText: extractedText ?? this.extractedText,
    heartRateBpm: heartRateBpm.present ? heartRateBpm.value : this.heartRateBpm,
    rhythm: rhythm.present ? rhythm.value : this.rhythm,
    prIntervalMs: prIntervalMs.present ? prIntervalMs.value : this.prIntervalMs,
    qrsDurationMs: qrsDurationMs.present
        ? qrsDurationMs.value
        : this.qrsDurationMs,
    qtcIntervalMs: qtcIntervalMs.present
        ? qtcIntervalMs.value
        : this.qtcIntervalMs,
    axisDegrees: axisDegrees.present ? axisDegrees.value : this.axisDegrees,
    interpretation: interpretation.present
        ? interpretation.value
        : this.interpretation,
  );
  DocumentRecordRow copyWithCompanion(DocumentRecordRowsCompanion data) {
    return DocumentRecordRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      documentDate: data.documentDate.present
          ? data.documentDate.value
          : this.documentDate,
      extractedText: data.extractedText.present
          ? data.extractedText.value
          : this.extractedText,
      heartRateBpm: data.heartRateBpm.present
          ? data.heartRateBpm.value
          : this.heartRateBpm,
      rhythm: data.rhythm.present ? data.rhythm.value : this.rhythm,
      prIntervalMs: data.prIntervalMs.present
          ? data.prIntervalMs.value
          : this.prIntervalMs,
      qrsDurationMs: data.qrsDurationMs.present
          ? data.qrsDurationMs.value
          : this.qrsDurationMs,
      qtcIntervalMs: data.qtcIntervalMs.present
          ? data.qtcIntervalMs.value
          : this.qtcIntervalMs,
      axisDegrees: data.axisDegrees.present
          ? data.axisDegrees.value
          : this.axisDegrees,
      interpretation: data.interpretation.present
          ? data.interpretation.value
          : this.interpretation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRecordRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('sourceName: $sourceName, ')
          ..write('fileName: $fileName, ')
          ..write('byteSize: $byteSize, ')
          ..write('importedAt: $importedAt, ')
          ..write('documentDate: $documentDate, ')
          ..write('extractedText: $extractedText, ')
          ..write('heartRateBpm: $heartRateBpm, ')
          ..write('rhythm: $rhythm, ')
          ..write('prIntervalMs: $prIntervalMs, ')
          ..write('qrsDurationMs: $qrsDurationMs, ')
          ..write('qtcIntervalMs: $qtcIntervalMs, ')
          ..write('axisDegrees: $axisDegrees, ')
          ..write('interpretation: $interpretation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    sourceName,
    fileName,
    byteSize,
    importedAt,
    documentDate,
    extractedText,
    heartRateBpm,
    rhythm,
    prIntervalMs,
    qrsDurationMs,
    qtcIntervalMs,
    axisDegrees,
    interpretation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRecordRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.sourceName == this.sourceName &&
          other.fileName == this.fileName &&
          other.byteSize == this.byteSize &&
          other.importedAt == this.importedAt &&
          other.documentDate == this.documentDate &&
          other.extractedText == this.extractedText &&
          other.heartRateBpm == this.heartRateBpm &&
          other.rhythm == this.rhythm &&
          other.prIntervalMs == this.prIntervalMs &&
          other.qrsDurationMs == this.qrsDurationMs &&
          other.qtcIntervalMs == this.qtcIntervalMs &&
          other.axisDegrees == this.axisDegrees &&
          other.interpretation == this.interpretation);
}

class DocumentRecordRowsCompanion extends UpdateCompanion<DocumentRecordRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> sourceName;
  final Value<String> fileName;
  final Value<int> byteSize;
  final Value<DateTime> importedAt;
  final Value<DateTime?> documentDate;
  final Value<String> extractedText;
  final Value<int?> heartRateBpm;
  final Value<String?> rhythm;
  final Value<int?> prIntervalMs;
  final Value<int?> qrsDurationMs;
  final Value<int?> qtcIntervalMs;
  final Value<int?> axisDegrees;
  final Value<String?> interpretation;
  final Value<int> rowid;
  const DocumentRecordRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.fileName = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.documentDate = const Value.absent(),
    this.extractedText = const Value.absent(),
    this.heartRateBpm = const Value.absent(),
    this.rhythm = const Value.absent(),
    this.prIntervalMs = const Value.absent(),
    this.qrsDurationMs = const Value.absent(),
    this.qtcIntervalMs = const Value.absent(),
    this.axisDegrees = const Value.absent(),
    this.interpretation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentRecordRowsCompanion.insert({
    required String id,
    required String kind,
    required String title,
    required String sourceName,
    required String fileName,
    required int byteSize,
    required DateTime importedAt,
    this.documentDate = const Value.absent(),
    this.extractedText = const Value.absent(),
    this.heartRateBpm = const Value.absent(),
    this.rhythm = const Value.absent(),
    this.prIntervalMs = const Value.absent(),
    this.qrsDurationMs = const Value.absent(),
    this.qtcIntervalMs = const Value.absent(),
    this.axisDegrees = const Value.absent(),
    this.interpretation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       title = Value(title),
       sourceName = Value(sourceName),
       fileName = Value(fileName),
       byteSize = Value(byteSize),
       importedAt = Value(importedAt);
  static Insertable<DocumentRecordRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? sourceName,
    Expression<String>? fileName,
    Expression<int>? byteSize,
    Expression<DateTime>? importedAt,
    Expression<DateTime>? documentDate,
    Expression<String>? extractedText,
    Expression<int>? heartRateBpm,
    Expression<String>? rhythm,
    Expression<int>? prIntervalMs,
    Expression<int>? qrsDurationMs,
    Expression<int>? qtcIntervalMs,
    Expression<int>? axisDegrees,
    Expression<String>? interpretation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (sourceName != null) 'source_name': sourceName,
      if (fileName != null) 'file_name': fileName,
      if (byteSize != null) 'byte_size': byteSize,
      if (importedAt != null) 'imported_at': importedAt,
      if (documentDate != null) 'document_date': documentDate,
      if (extractedText != null) 'extracted_text': extractedText,
      if (heartRateBpm != null) 'heart_rate_bpm': heartRateBpm,
      if (rhythm != null) 'rhythm': rhythm,
      if (prIntervalMs != null) 'pr_interval_ms': prIntervalMs,
      if (qrsDurationMs != null) 'qrs_duration_ms': qrsDurationMs,
      if (qtcIntervalMs != null) 'qtc_interval_ms': qtcIntervalMs,
      if (axisDegrees != null) 'axis_degrees': axisDegrees,
      if (interpretation != null) 'interpretation': interpretation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentRecordRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? sourceName,
    Value<String>? fileName,
    Value<int>? byteSize,
    Value<DateTime>? importedAt,
    Value<DateTime?>? documentDate,
    Value<String>? extractedText,
    Value<int?>? heartRateBpm,
    Value<String?>? rhythm,
    Value<int?>? prIntervalMs,
    Value<int?>? qrsDurationMs,
    Value<int?>? qtcIntervalMs,
    Value<int?>? axisDegrees,
    Value<String?>? interpretation,
    Value<int>? rowid,
  }) {
    return DocumentRecordRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      sourceName: sourceName ?? this.sourceName,
      fileName: fileName ?? this.fileName,
      byteSize: byteSize ?? this.byteSize,
      importedAt: importedAt ?? this.importedAt,
      documentDate: documentDate ?? this.documentDate,
      extractedText: extractedText ?? this.extractedText,
      heartRateBpm: heartRateBpm ?? this.heartRateBpm,
      rhythm: rhythm ?? this.rhythm,
      prIntervalMs: prIntervalMs ?? this.prIntervalMs,
      qrsDurationMs: qrsDurationMs ?? this.qrsDurationMs,
      qtcIntervalMs: qtcIntervalMs ?? this.qtcIntervalMs,
      axisDegrees: axisDegrees ?? this.axisDegrees,
      interpretation: interpretation ?? this.interpretation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (documentDate.present) {
      map['document_date'] = Variable<DateTime>(documentDate.value);
    }
    if (extractedText.present) {
      map['extracted_text'] = Variable<String>(extractedText.value);
    }
    if (heartRateBpm.present) {
      map['heart_rate_bpm'] = Variable<int>(heartRateBpm.value);
    }
    if (rhythm.present) {
      map['rhythm'] = Variable<String>(rhythm.value);
    }
    if (prIntervalMs.present) {
      map['pr_interval_ms'] = Variable<int>(prIntervalMs.value);
    }
    if (qrsDurationMs.present) {
      map['qrs_duration_ms'] = Variable<int>(qrsDurationMs.value);
    }
    if (qtcIntervalMs.present) {
      map['qtc_interval_ms'] = Variable<int>(qtcIntervalMs.value);
    }
    if (axisDegrees.present) {
      map['axis_degrees'] = Variable<int>(axisDegrees.value);
    }
    if (interpretation.present) {
      map['interpretation'] = Variable<String>(interpretation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRecordRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('sourceName: $sourceName, ')
          ..write('fileName: $fileName, ')
          ..write('byteSize: $byteSize, ')
          ..write('importedAt: $importedAt, ')
          ..write('documentDate: $documentDate, ')
          ..write('extractedText: $extractedText, ')
          ..write('heartRateBpm: $heartRateBpm, ')
          ..write('rhythm: $rhythm, ')
          ..write('prIntervalMs: $prIntervalMs, ')
          ..write('qrsDurationMs: $qrsDurationMs, ')
          ..write('qtcIntervalMs: $qtcIntervalMs, ')
          ..write('axisDegrees: $axisDegrees, ')
          ..write('interpretation: $interpretation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PainLogsTable extends PainLogs with TableInfo<$PainLogsTable, PainLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PainLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, timestamp, level, corrections];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pain_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PainLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PainLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PainLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
    );
  }

  @override
  $PainLogsTable createAlias(String alias) {
    return $PainLogsTable(attachedDatabase, alias);
  }
}

class PainLog extends DataClass implements Insertable<PainLog> {
  final String id;
  final DateTime timestamp;

  /// 1–10 on the chronic pain scale (1 = no pain).
  final int level;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;
  const PainLog({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.corrections,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['level'] = Variable<int>(level);
    map['corrections'] = Variable<String>(corrections);
    return map;
  }

  PainLogsCompanion toCompanion(bool nullToAbsent) {
    return PainLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      level: Value(level),
      corrections: Value(corrections),
    );
  }

  factory PainLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PainLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      level: serializer.fromJson<int>(json['level']),
      corrections: serializer.fromJson<String>(json['corrections']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'level': serializer.toJson<int>(level),
      'corrections': serializer.toJson<String>(corrections),
    };
  }

  PainLog copyWith({
    String? id,
    DateTime? timestamp,
    int? level,
    String? corrections,
  }) => PainLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    level: level ?? this.level,
    corrections: corrections ?? this.corrections,
  );
  PainLog copyWithCompanion(PainLogsCompanion data) {
    return PainLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      level: data.level.present ? data.level.value : this.level,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PainLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('corrections: $corrections')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timestamp, level, corrections);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PainLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.level == this.level &&
          other.corrections == this.corrections);
}

class PainLogsCompanion extends UpdateCompanion<PainLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<int> level;
  final Value<String> corrections;
  final Value<int> rowid;
  const PainLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.level = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PainLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required int level,
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       level = Value(level);
  static Insertable<PainLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<int>? level,
    Expression<String>? corrections,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (level != null) 'level': level,
      if (corrections != null) 'corrections': corrections,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PainLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<int>? level,
    Value<String>? corrections,
    Value<int>? rowid,
  }) {
    return PainLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      level: level ?? this.level,
      corrections: corrections ?? this.corrections,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PainLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('corrections: $corrections, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BristolLogsTable extends BristolLogs
    with TableInfo<$BristolLogsTable, BristolLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BristolLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    type,
    color,
    corrections,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bristol_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BristolLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BristolLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BristolLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
    );
  }

  @override
  $BristolLogsTable createAlias(String alias) {
    return $BristolLogsTable(attachedDatabase, alias);
  }
}

class BristolLog extends DataClass implements Insertable<BristolLog> {
  final String id;
  final DateTime timestamp;

  /// 1–7 on the Bristol Stool Scale.
  final int type;

  /// A kStoolColorKeys key, or null when no color was picked.
  final String? color;

  /// Correction audit trail (schema v15): JSON list of
  /// LogCorrection, oldest first. The row itself always holds
  /// the corrected values; this is the visible what-changed note.
  final String corrections;
  const BristolLog({
    required this.id,
    required this.timestamp,
    required this.type,
    this.color,
    required this.corrections,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['type'] = Variable<int>(type);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['corrections'] = Variable<String>(corrections);
    return map;
  }

  BristolLogsCompanion toCompanion(bool nullToAbsent) {
    return BristolLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      type: Value(type),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      corrections: Value(corrections),
    );
  }

  factory BristolLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BristolLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      type: serializer.fromJson<int>(json['type']),
      color: serializer.fromJson<String?>(json['color']),
      corrections: serializer.fromJson<String>(json['corrections']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'type': serializer.toJson<int>(type),
      'color': serializer.toJson<String?>(color),
      'corrections': serializer.toJson<String>(corrections),
    };
  }

  BristolLog copyWith({
    String? id,
    DateTime? timestamp,
    int? type,
    Value<String?> color = const Value.absent(),
    String? corrections,
  }) => BristolLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    type: type ?? this.type,
    color: color.present ? color.value : this.color,
    corrections: corrections ?? this.corrections,
  );
  BristolLog copyWithCompanion(BristolLogsCompanion data) {
    return BristolLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      type: data.type.present ? data.type.value : this.type,
      color: data.color.present ? data.color.value : this.color,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BristolLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('corrections: $corrections')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timestamp, type, color, corrections);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BristolLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.type == this.type &&
          other.color == this.color &&
          other.corrections == this.corrections);
}

class BristolLogsCompanion extends UpdateCompanion<BristolLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<int> type;
  final Value<String?> color;
  final Value<String> corrections;
  final Value<int> rowid;
  const BristolLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.type = const Value.absent(),
    this.color = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BristolLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required int type,
    this.color = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       type = Value(type);
  static Insertable<BristolLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<int>? type,
    Expression<String>? color,
    Expression<String>? corrections,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (type != null) 'type': type,
      if (color != null) 'color': color,
      if (corrections != null) 'corrections': corrections,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BristolLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<int>? type,
    Value<String?>? color,
    Value<String>? corrections,
    Value<int>? rowid,
  }) {
    return BristolLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      color: color ?? this.color,
      corrections: corrections ?? this.corrections,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BristolLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('type: $type, ')
          ..write('color: $color, ')
          ..write('corrections: $corrections, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppointmentRowsTable extends AppointmentRows
    with TableInfo<$AppointmentRowsTable, AppointmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _providerNameMeta = const VerificationMeta(
    'providerName',
  );
  @override
  late final GeneratedColumn<String> providerName = GeneratedColumn<String>(
    'provider_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    providerName,
    startsAt,
    location,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointment_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppointmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('provider_name')) {
      context.handle(
        _providerNameMeta,
        providerName.isAcceptableOrUnknown(
          data['provider_name']!,
          _providerNameMeta,
        ),
      );
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppointmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppointmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      providerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_name'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AppointmentRowsTable createAlias(String alias) {
    return $AppointmentRowsTable(attachedDatabase, alias);
  }
}

class AppointmentRow extends DataClass implements Insertable<AppointmentRow> {
  final String id;
  final String title;
  final String providerName;
  final DateTime startsAt;
  final String location;
  final String notes;
  final DateTime createdAt;
  const AppointmentRow({
    required this.id,
    required this.title,
    required this.providerName,
    required this.startsAt,
    required this.location,
    required this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['provider_name'] = Variable<String>(providerName);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['location'] = Variable<String>(location);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AppointmentRowsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentRowsCompanion(
      id: Value(id),
      title: Value(title),
      providerName: Value(providerName),
      startsAt: Value(startsAt),
      location: Value(location),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory AppointmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppointmentRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      providerName: serializer.fromJson<String>(json['providerName']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      location: serializer.fromJson<String>(json['location']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'providerName': serializer.toJson<String>(providerName),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'location': serializer.toJson<String>(location),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AppointmentRow copyWith({
    String? id,
    String? title,
    String? providerName,
    DateTime? startsAt,
    String? location,
    String? notes,
    DateTime? createdAt,
  }) => AppointmentRow(
    id: id ?? this.id,
    title: title ?? this.title,
    providerName: providerName ?? this.providerName,
    startsAt: startsAt ?? this.startsAt,
    location: location ?? this.location,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  AppointmentRow copyWithCompanion(AppointmentRowsCompanion data) {
    return AppointmentRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      providerName: data.providerName.present
          ? data.providerName.value
          : this.providerName,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('providerName: $providerName, ')
          ..write('startsAt: $startsAt, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    providerName,
    startsAt,
    location,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppointmentRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.providerName == this.providerName &&
          other.startsAt == this.startsAt &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AppointmentRowsCompanion extends UpdateCompanion<AppointmentRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> providerName;
  final Value<DateTime> startsAt;
  final Value<String> location;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AppointmentRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.providerName = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppointmentRowsCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.providerName = const Value.absent(),
    required DateTime startsAt,
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startsAt = Value(startsAt),
       createdAt = Value(createdAt);
  static Insertable<AppointmentRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? providerName,
    Expression<DateTime>? startsAt,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (providerName != null) 'provider_name': providerName,
      if (startsAt != null) 'starts_at': startsAt,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppointmentRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? providerName,
    Value<DateTime>? startsAt,
    Value<String>? location,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AppointmentRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      providerName: providerName ?? this.providerName,
      startsAt: startsAt ?? this.startsAt,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (providerName.present) {
      map['provider_name'] = Variable<String>(providerName.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('providerName: $providerName, ')
          ..write('startsAt: $startsAt, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepLogsTable extends SleepLogs
    with TableInfo<$SleepLogsTable, SleepLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _correctionsMeta = const VerificationMeta(
    'corrections',
  );
  @override
  late final GeneratedColumn<String> corrections = GeneratedColumn<String>(
    'corrections',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    quality,
    notes,
    corrections,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SleepLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('corrections')) {
      context.handle(
        _correctionsMeta,
        corrections.isAcceptableOrUnknown(
          data['corrections']!,
          _correctionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      corrections: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrections'],
      )!,
    );
  }

  @override
  $SleepLogsTable createAlias(String alias) {
    return $SleepLogsTable(attachedDatabase, alias);
  }
}

class SleepLog extends DataClass implements Insertable<SleepLog> {
  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final int quality;
  final String notes;
  final String corrections;
  const SleepLog({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.quality,
    required this.notes,
    required this.corrections,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    map['quality'] = Variable<int>(quality);
    map['notes'] = Variable<String>(notes);
    map['corrections'] = Variable<String>(corrections);
    return map;
  }

  SleepLogsCompanion toCompanion(bool nullToAbsent) {
    return SleepLogsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      quality: Value(quality),
      notes: Value(notes),
      corrections: Value(corrections),
    );
  }

  factory SleepLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepLog(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      quality: serializer.fromJson<int>(json['quality']),
      notes: serializer.fromJson<String>(json['notes']),
      corrections: serializer.fromJson<String>(json['corrections']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'quality': serializer.toJson<int>(quality),
      'notes': serializer.toJson<String>(notes),
      'corrections': serializer.toJson<String>(corrections),
    };
  }

  SleepLog copyWith({
    String? id,
    DateTime? startedAt,
    DateTime? endedAt,
    int? quality,
    String? notes,
    String? corrections,
  }) => SleepLog(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    quality: quality ?? this.quality,
    notes: notes ?? this.notes,
    corrections: corrections ?? this.corrections,
  );
  SleepLog copyWithCompanion(SleepLogsCompanion data) {
    return SleepLog(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      quality: data.quality.present ? data.quality.value : this.quality,
      notes: data.notes.present ? data.notes.value : this.notes,
      corrections: data.corrections.present
          ? data.corrections.value
          : this.corrections,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepLog(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('quality: $quality, ')
          ..write('notes: $notes, ')
          ..write('corrections: $corrections')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startedAt, endedAt, quality, notes, corrections);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepLog &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.quality == this.quality &&
          other.notes == this.notes &&
          other.corrections == this.corrections);
}

class SleepLogsCompanion extends UpdateCompanion<SleepLog> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<int> quality;
  final Value<String> notes;
  final Value<String> corrections;
  final Value<int> rowid;
  const SleepLogsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.quality = const Value.absent(),
    this.notes = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepLogsCompanion.insert({
    required String id,
    required DateTime startedAt,
    required DateTime endedAt,
    this.quality = const Value.absent(),
    this.notes = const Value.absent(),
    this.corrections = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt);
  static Insertable<SleepLog> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? quality,
    Expression<String>? notes,
    Expression<String>? corrections,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (quality != null) 'quality': quality,
      if (notes != null) 'notes': notes,
      if (corrections != null) 'corrections': corrections,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<int>? quality,
    Value<String>? notes,
    Value<String>? corrections,
    Value<int>? rowid,
  }) {
    return SleepLogsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      quality: quality ?? this.quality,
      notes: notes ?? this.notes,
      corrections: corrections ?? this.corrections,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (corrections.present) {
      map['corrections'] = Variable<String>(corrections.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepLogsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('quality: $quality, ')
          ..write('notes: $notes, ')
          ..write('corrections: $corrections, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomTrackerRowsTable extends CustomTrackerRows
    with TableInfo<$CustomTrackerRowsTable, CustomTrackerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomTrackerRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _maxValueMeta = const VerificationMeta(
    'maxValue',
  );
  @override
  late final GeneratedColumn<double> maxValue = GeneratedColumn<double>(
    'max_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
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
  @override
  List<GeneratedColumn> get $columns => [id, name, unit, maxValue, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_tracker_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomTrackerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('max_value')) {
      context.handle(
        _maxValueMeta,
        maxValue.isAcceptableOrUnknown(data['max_value']!, _maxValueMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomTrackerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomTrackerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      maxValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomTrackerRowsTable createAlias(String alias) {
    return $CustomTrackerRowsTable(attachedDatabase, alias);
  }
}

class CustomTrackerRow extends DataClass
    implements Insertable<CustomTrackerRow> {
  final String id;
  final String name;
  final String unit;
  final double maxValue;
  final DateTime createdAt;
  const CustomTrackerRow({
    required this.id,
    required this.name,
    required this.unit,
    required this.maxValue,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['unit'] = Variable<String>(unit);
    map['max_value'] = Variable<double>(maxValue);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomTrackerRowsCompanion toCompanion(bool nullToAbsent) {
    return CustomTrackerRowsCompanion(
      id: Value(id),
      name: Value(name),
      unit: Value(unit),
      maxValue: Value(maxValue),
      createdAt: Value(createdAt),
    );
  }

  factory CustomTrackerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomTrackerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      unit: serializer.fromJson<String>(json['unit']),
      maxValue: serializer.fromJson<double>(json['maxValue']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'unit': serializer.toJson<String>(unit),
      'maxValue': serializer.toJson<double>(maxValue),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CustomTrackerRow copyWith({
    String? id,
    String? name,
    String? unit,
    double? maxValue,
    DateTime? createdAt,
  }) => CustomTrackerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    maxValue: maxValue ?? this.maxValue,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomTrackerRow copyWithCompanion(CustomTrackerRowsCompanion data) {
    return CustomTrackerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      unit: data.unit.present ? data.unit.value : this.unit,
      maxValue: data.maxValue.present ? data.maxValue.value : this.maxValue,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomTrackerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('maxValue: $maxValue, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, unit, maxValue, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomTrackerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.unit == this.unit &&
          other.maxValue == this.maxValue &&
          other.createdAt == this.createdAt);
}

class CustomTrackerRowsCompanion extends UpdateCompanion<CustomTrackerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> unit;
  final Value<double> maxValue;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CustomTrackerRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.unit = const Value.absent(),
    this.maxValue = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomTrackerRowsCompanion.insert({
    required String id,
    required String name,
    this.unit = const Value.absent(),
    this.maxValue = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<CustomTrackerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? unit,
    Expression<double>? maxValue,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (unit != null) 'unit': unit,
      if (maxValue != null) 'max_value': maxValue,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomTrackerRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? unit,
    Value<double>? maxValue,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomTrackerRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      maxValue: maxValue ?? this.maxValue,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (maxValue.present) {
      map['max_value'] = Variable<double>(maxValue.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomTrackerRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('maxValue: $maxValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomTrackerLogsTable extends CustomTrackerLogs
    with TableInfo<$CustomTrackerLogsTable, CustomTrackerLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomTrackerLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackerIdMeta = const VerificationMeta(
    'trackerId',
  );
  @override
  late final GeneratedColumn<String> trackerId = GeneratedColumn<String>(
    'tracker_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackerNameMeta = const VerificationMeta(
    'trackerName',
  );
  @override
  late final GeneratedColumn<String> trackerName = GeneratedColumn<String>(
    'tracker_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackerId,
    trackerName,
    timestamp,
    value,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_tracker_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomTrackerLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tracker_id')) {
      context.handle(
        _trackerIdMeta,
        trackerId.isAcceptableOrUnknown(data['tracker_id']!, _trackerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackerIdMeta);
    }
    if (data.containsKey('tracker_name')) {
      context.handle(
        _trackerNameMeta,
        trackerName.isAcceptableOrUnknown(
          data['tracker_name']!,
          _trackerNameMeta,
        ),
      );
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomTrackerLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomTrackerLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trackerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracker_id'],
      )!,
      trackerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracker_name'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $CustomTrackerLogsTable createAlias(String alias) {
    return $CustomTrackerLogsTable(attachedDatabase, alias);
  }
}

class CustomTrackerLog extends DataClass
    implements Insertable<CustomTrackerLog> {
  final String id;
  final String trackerId;
  final String trackerName;
  final DateTime timestamp;
  final double value;
  final String notes;
  const CustomTrackerLog({
    required this.id,
    required this.trackerId,
    required this.trackerName,
    required this.timestamp,
    required this.value,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tracker_id'] = Variable<String>(trackerId);
    map['tracker_name'] = Variable<String>(trackerName);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['value'] = Variable<double>(value);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  CustomTrackerLogsCompanion toCompanion(bool nullToAbsent) {
    return CustomTrackerLogsCompanion(
      id: Value(id),
      trackerId: Value(trackerId),
      trackerName: Value(trackerName),
      timestamp: Value(timestamp),
      value: Value(value),
      notes: Value(notes),
    );
  }

  factory CustomTrackerLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomTrackerLog(
      id: serializer.fromJson<String>(json['id']),
      trackerId: serializer.fromJson<String>(json['trackerId']),
      trackerName: serializer.fromJson<String>(json['trackerName']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      value: serializer.fromJson<double>(json['value']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trackerId': serializer.toJson<String>(trackerId),
      'trackerName': serializer.toJson<String>(trackerName),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'value': serializer.toJson<double>(value),
      'notes': serializer.toJson<String>(notes),
    };
  }

  CustomTrackerLog copyWith({
    String? id,
    String? trackerId,
    String? trackerName,
    DateTime? timestamp,
    double? value,
    String? notes,
  }) => CustomTrackerLog(
    id: id ?? this.id,
    trackerId: trackerId ?? this.trackerId,
    trackerName: trackerName ?? this.trackerName,
    timestamp: timestamp ?? this.timestamp,
    value: value ?? this.value,
    notes: notes ?? this.notes,
  );
  CustomTrackerLog copyWithCompanion(CustomTrackerLogsCompanion data) {
    return CustomTrackerLog(
      id: data.id.present ? data.id.value : this.id,
      trackerId: data.trackerId.present ? data.trackerId.value : this.trackerId,
      trackerName: data.trackerName.present
          ? data.trackerName.value
          : this.trackerName,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      value: data.value.present ? data.value.value : this.value,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomTrackerLog(')
          ..write('id: $id, ')
          ..write('trackerId: $trackerId, ')
          ..write('trackerName: $trackerName, ')
          ..write('timestamp: $timestamp, ')
          ..write('value: $value, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, trackerId, trackerName, timestamp, value, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomTrackerLog &&
          other.id == this.id &&
          other.trackerId == this.trackerId &&
          other.trackerName == this.trackerName &&
          other.timestamp == this.timestamp &&
          other.value == this.value &&
          other.notes == this.notes);
}

class CustomTrackerLogsCompanion extends UpdateCompanion<CustomTrackerLog> {
  final Value<String> id;
  final Value<String> trackerId;
  final Value<String> trackerName;
  final Value<DateTime> timestamp;
  final Value<double> value;
  final Value<String> notes;
  final Value<int> rowid;
  const CustomTrackerLogsCompanion({
    this.id = const Value.absent(),
    this.trackerId = const Value.absent(),
    this.trackerName = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.value = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomTrackerLogsCompanion.insert({
    required String id,
    required String trackerId,
    this.trackerName = const Value.absent(),
    required DateTime timestamp,
    required double value,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trackerId = Value(trackerId),
       timestamp = Value(timestamp),
       value = Value(value);
  static Insertable<CustomTrackerLog> custom({
    Expression<String>? id,
    Expression<String>? trackerId,
    Expression<String>? trackerName,
    Expression<DateTime>? timestamp,
    Expression<double>? value,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackerId != null) 'tracker_id': trackerId,
      if (trackerName != null) 'tracker_name': trackerName,
      if (timestamp != null) 'timestamp': timestamp,
      if (value != null) 'value': value,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomTrackerLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? trackerId,
    Value<String>? trackerName,
    Value<DateTime>? timestamp,
    Value<double>? value,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return CustomTrackerLogsCompanion(
      id: id ?? this.id,
      trackerId: trackerId ?? this.trackerId,
      trackerName: trackerName ?? this.trackerName,
      timestamp: timestamp ?? this.timestamp,
      value: value ?? this.value,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trackerId.present) {
      map['tracker_id'] = Variable<String>(trackerId.value);
    }
    if (trackerName.present) {
      map['tracker_name'] = Variable<String>(trackerName.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomTrackerLogsCompanion(')
          ..write('id: $id, ')
          ..write('trackerId: $trackerId, ')
          ..write('trackerName: $trackerName, ')
          ..write('timestamp: $timestamp, ')
          ..write('value: $value, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnergyLogsTable extends EnergyLogs
    with TableInfo<$EnergyLogsTable, EnergyLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnergyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spoonsMeta = const VerificationMeta('spoons');
  @override
  late final GeneratedColumn<double> spoons = GeneratedColumn<double>(
    'spoons',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    activity,
    spoons,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'energy_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnergyLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('spoons')) {
      context.handle(
        _spoonsMeta,
        spoons.isAcceptableOrUnknown(data['spoons']!, _spoonsMeta),
      );
    } else if (isInserting) {
      context.missing(_spoonsMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnergyLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnergyLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      )!,
      spoons: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}spoons'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $EnergyLogsTable createAlias(String alias) {
    return $EnergyLogsTable(attachedDatabase, alias);
  }
}

class EnergyLog extends DataClass implements Insertable<EnergyLog> {
  final String id;
  final DateTime timestamp;
  final String activity;
  final double spoons;
  final String notes;
  const EnergyLog({
    required this.id,
    required this.timestamp,
    required this.activity,
    required this.spoons,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['activity'] = Variable<String>(activity);
    map['spoons'] = Variable<double>(spoons);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  EnergyLogsCompanion toCompanion(bool nullToAbsent) {
    return EnergyLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      activity: Value(activity),
      spoons: Value(spoons),
      notes: Value(notes),
    );
  }

  factory EnergyLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnergyLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      activity: serializer.fromJson<String>(json['activity']),
      spoons: serializer.fromJson<double>(json['spoons']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'activity': serializer.toJson<String>(activity),
      'spoons': serializer.toJson<double>(spoons),
      'notes': serializer.toJson<String>(notes),
    };
  }

  EnergyLog copyWith({
    String? id,
    DateTime? timestamp,
    String? activity,
    double? spoons,
    String? notes,
  }) => EnergyLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    activity: activity ?? this.activity,
    spoons: spoons ?? this.spoons,
    notes: notes ?? this.notes,
  );
  EnergyLog copyWithCompanion(EnergyLogsCompanion data) {
    return EnergyLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      activity: data.activity.present ? data.activity.value : this.activity,
      spoons: data.spoons.present ? data.spoons.value : this.spoons,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnergyLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('activity: $activity, ')
          ..write('spoons: $spoons, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timestamp, activity, spoons, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnergyLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.activity == this.activity &&
          other.spoons == this.spoons &&
          other.notes == this.notes);
}

class EnergyLogsCompanion extends UpdateCompanion<EnergyLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> activity;
  final Value<double> spoons;
  final Value<String> notes;
  final Value<int> rowid;
  const EnergyLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.activity = const Value.absent(),
    this.spoons = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnergyLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String activity,
    required double spoons,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       activity = Value(activity),
       spoons = Value(spoons);
  static Insertable<EnergyLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? activity,
    Expression<double>? spoons,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (activity != null) 'activity': activity,
      if (spoons != null) 'spoons': spoons,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnergyLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? activity,
    Value<double>? spoons,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return EnergyLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      activity: activity ?? this.activity,
      spoons: spoons ?? this.spoons,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (spoons.present) {
      map['spoons'] = Variable<double>(spoons.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnergyLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('activity: $activity, ')
          ..write('spoons: $spoons, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeatherLogsTable extends WeatherLogs
    with TableInfo<$WeatherLogsTable, WeatherLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeatherLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pressureHpaMeta = const VerificationMeta(
    'pressureHpa',
  );
  @override
  late final GeneratedColumn<double> pressureHpa = GeneratedColumn<double>(
    'pressure_hpa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _humidityPctMeta = const VerificationMeta(
    'humidityPct',
  );
  @override
  late final GeneratedColumn<double> humidityPct = GeneratedColumn<double>(
    'humidity_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conditionMeta = const VerificationMeta(
    'condition',
  );
  @override
  late final GeneratedColumn<String> condition = GeneratedColumn<String>(
    'condition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    temperatureC,
    pressureHpa,
    humidityPct,
    condition,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weather_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    }
    if (data.containsKey('pressure_hpa')) {
      context.handle(
        _pressureHpaMeta,
        pressureHpa.isAcceptableOrUnknown(
          data['pressure_hpa']!,
          _pressureHpaMeta,
        ),
      );
    }
    if (data.containsKey('humidity_pct')) {
      context.handle(
        _humidityPctMeta,
        humidityPct.isAcceptableOrUnknown(
          data['humidity_pct']!,
          _humidityPctMeta,
        ),
      );
    }
    if (data.containsKey('condition')) {
      context.handle(
        _conditionMeta,
        condition.isAcceptableOrUnknown(data['condition']!, _conditionMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeatherLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      ),
      pressureHpa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pressure_hpa'],
      ),
      humidityPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}humidity_pct'],
      ),
      condition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $WeatherLogsTable createAlias(String alias) {
    return $WeatherLogsTable(attachedDatabase, alias);
  }
}

class WeatherLog extends DataClass implements Insertable<WeatherLog> {
  final String id;
  final DateTime timestamp;
  final double? temperatureC;
  final double? pressureHpa;
  final double? humidityPct;
  final String condition;
  final String source;
  const WeatherLog({
    required this.id,
    required this.timestamp,
    this.temperatureC,
    this.pressureHpa,
    this.humidityPct,
    required this.condition,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || temperatureC != null) {
      map['temperature_c'] = Variable<double>(temperatureC);
    }
    if (!nullToAbsent || pressureHpa != null) {
      map['pressure_hpa'] = Variable<double>(pressureHpa);
    }
    if (!nullToAbsent || humidityPct != null) {
      map['humidity_pct'] = Variable<double>(humidityPct);
    }
    map['condition'] = Variable<String>(condition);
    map['source'] = Variable<String>(source);
    return map;
  }

  WeatherLogsCompanion toCompanion(bool nullToAbsent) {
    return WeatherLogsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      temperatureC: temperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureC),
      pressureHpa: pressureHpa == null && nullToAbsent
          ? const Value.absent()
          : Value(pressureHpa),
      humidityPct: humidityPct == null && nullToAbsent
          ? const Value.absent()
          : Value(humidityPct),
      condition: Value(condition),
      source: Value(source),
    );
  }

  factory WeatherLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherLog(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      temperatureC: serializer.fromJson<double?>(json['temperatureC']),
      pressureHpa: serializer.fromJson<double?>(json['pressureHpa']),
      humidityPct: serializer.fromJson<double?>(json['humidityPct']),
      condition: serializer.fromJson<String>(json['condition']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'temperatureC': serializer.toJson<double?>(temperatureC),
      'pressureHpa': serializer.toJson<double?>(pressureHpa),
      'humidityPct': serializer.toJson<double?>(humidityPct),
      'condition': serializer.toJson<String>(condition),
      'source': serializer.toJson<String>(source),
    };
  }

  WeatherLog copyWith({
    String? id,
    DateTime? timestamp,
    Value<double?> temperatureC = const Value.absent(),
    Value<double?> pressureHpa = const Value.absent(),
    Value<double?> humidityPct = const Value.absent(),
    String? condition,
    String? source,
  }) => WeatherLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    temperatureC: temperatureC.present ? temperatureC.value : this.temperatureC,
    pressureHpa: pressureHpa.present ? pressureHpa.value : this.pressureHpa,
    humidityPct: humidityPct.present ? humidityPct.value : this.humidityPct,
    condition: condition ?? this.condition,
    source: source ?? this.source,
  );
  WeatherLog copyWithCompanion(WeatherLogsCompanion data) {
    return WeatherLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      pressureHpa: data.pressureHpa.present
          ? data.pressureHpa.value
          : this.pressureHpa,
      humidityPct: data.humidityPct.present
          ? data.humidityPct.value
          : this.humidityPct,
      condition: data.condition.present ? data.condition.value : this.condition,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherLog(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('pressureHpa: $pressureHpa, ')
          ..write('humidityPct: $humidityPct, ')
          ..write('condition: $condition, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    temperatureC,
    pressureHpa,
    humidityPct,
    condition,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.temperatureC == this.temperatureC &&
          other.pressureHpa == this.pressureHpa &&
          other.humidityPct == this.humidityPct &&
          other.condition == this.condition &&
          other.source == this.source);
}

class WeatherLogsCompanion extends UpdateCompanion<WeatherLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<double?> temperatureC;
  final Value<double?> pressureHpa;
  final Value<double?> humidityPct;
  final Value<String> condition;
  final Value<String> source;
  final Value<int> rowid;
  const WeatherLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.pressureHpa = const Value.absent(),
    this.humidityPct = const Value.absent(),
    this.condition = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeatherLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    this.temperatureC = const Value.absent(),
    this.pressureHpa = const Value.absent(),
    this.humidityPct = const Value.absent(),
    this.condition = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp);
  static Insertable<WeatherLog> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<double>? temperatureC,
    Expression<double>? pressureHpa,
    Expression<double>? humidityPct,
    Expression<String>? condition,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (pressureHpa != null) 'pressure_hpa': pressureHpa,
      if (humidityPct != null) 'humidity_pct': humidityPct,
      if (condition != null) 'condition': condition,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeatherLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<double?>? temperatureC,
    Value<double?>? pressureHpa,
    Value<double?>? humidityPct,
    Value<String>? condition,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return WeatherLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      temperatureC: temperatureC ?? this.temperatureC,
      pressureHpa: pressureHpa ?? this.pressureHpa,
      humidityPct: humidityPct ?? this.humidityPct,
      condition: condition ?? this.condition,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (pressureHpa.present) {
      map['pressure_hpa'] = Variable<double>(pressureHpa.value);
    }
    if (humidityPct.present) {
      map['humidity_pct'] = Variable<double>(humidityPct.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(condition.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeatherLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('pressureHpa: $pressureHpa, ')
          ..write('humidityPct: $humidityPct, ')
          ..write('condition: $condition, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SymptomLogsTable symptomLogs = $SymptomLogsTable(this);
  late final $MealLogsTable mealLogs = $MealLogsTable(this);
  late final $MedicationLogsTable medicationLogs = $MedicationLogsTable(this);
  late final $AllergyProfileRowsTable allergyProfileRows =
      $AllergyProfileRowsTable(this);
  late final $ProductCacheRowsTable productCacheRows = $ProductCacheRowsTable(
    this,
  );
  late final $FavoriteRowsTable favoriteRows = $FavoriteRowsTable(this);
  late final $VitalLogsTable vitalLogs = $VitalLogsTable(this);
  late final $WatchedTriggerRowsTable watchedTriggerRows =
      $WatchedTriggerRowsTable(this);
  late final $PantryItemRowsTable pantryItemRows = $PantryItemRowsTable(this);
  late final $AppSettingsRowsTable appSettingsRows = $AppSettingsRowsTable(
    this,
  );
  late final $MedicationScheduleRowsTable medicationScheduleRows =
      $MedicationScheduleRowsTable(this);
  late final $RecipeRowsTable recipeRows = $RecipeRowsTable(this);
  late final $TrustedProductRowsTable trustedProductRows =
      $TrustedProductRowsTable(this);
  late final $CareTeamRowsTable careTeamRows = $CareTeamRowsTable(this);
  late final $PhotoRowsTable photoRows = $PhotoRowsTable(this);
  late final $NetworkCallRowsTable networkCallRows = $NetworkCallRowsTable(
    this,
  );
  late final $FlareEpisodeRowsTable flareEpisodeRows = $FlareEpisodeRowsTable(
    this,
  );
  late final $EpisodeMedResponseRowsTable episodeMedResponseRows =
      $EpisodeMedResponseRowsTable(this);
  late final $EpisodeFlagOverrideRowsTable episodeFlagOverrideRows =
      $EpisodeFlagOverrideRowsTable(this);
  late final $DocumentRecordRowsTable documentRecordRows =
      $DocumentRecordRowsTable(this);
  late final $PainLogsTable painLogs = $PainLogsTable(this);
  late final $BristolLogsTable bristolLogs = $BristolLogsTable(this);
  late final $AppointmentRowsTable appointmentRows = $AppointmentRowsTable(
    this,
  );
  late final $SleepLogsTable sleepLogs = $SleepLogsTable(this);
  late final $CustomTrackerRowsTable customTrackerRows =
      $CustomTrackerRowsTable(this);
  late final $CustomTrackerLogsTable customTrackerLogs =
      $CustomTrackerLogsTable(this);
  late final $EnergyLogsTable energyLogs = $EnergyLogsTable(this);
  late final $WeatherLogsTable weatherLogs = $WeatherLogsTable(this);
  late final Index idxSymptomLogsTimestamp = Index(
    'idx_symptom_logs_timestamp',
    'CREATE INDEX idx_symptom_logs_timestamp ON symptom_logs (timestamp)',
  );
  late final Index idxMealLogsTimestamp = Index(
    'idx_meal_logs_timestamp',
    'CREATE INDEX idx_meal_logs_timestamp ON meal_logs (timestamp)',
  );
  late final Index idxMedicationLogsTimestamp = Index(
    'idx_medication_logs_timestamp',
    'CREATE INDEX idx_medication_logs_timestamp ON medication_logs (timestamp)',
  );
  late final Index idxVitalLogsTimestamp = Index(
    'idx_vital_logs_timestamp',
    'CREATE INDEX idx_vital_logs_timestamp ON vital_logs (timestamp)',
  );
  late final Index idxFlareEpisodesStartedAt = Index(
    'idx_flare_episodes_started_at',
    'CREATE INDEX idx_flare_episodes_started_at ON flare_episode_rows (started_at)',
  );
  late final Index idxEpisodeMedResponsesRecordedAt = Index(
    'idx_episode_med_responses_recorded_at',
    'CREATE INDEX idx_episode_med_responses_recorded_at ON episode_med_response_rows (recorded_at)',
  );
  late final Index idxEpisodeFlagOverridesRecord = Index(
    'idx_episode_flag_overrides_record',
    'CREATE UNIQUE INDEX idx_episode_flag_overrides_record ON episode_flag_override_rows (record_kind, record_id)',
  );
  late final Index idxPainLogsTimestamp = Index(
    'idx_pain_logs_timestamp',
    'CREATE INDEX idx_pain_logs_timestamp ON pain_logs (timestamp)',
  );
  late final Index idxBristolLogsTimestamp = Index(
    'idx_bristol_logs_timestamp',
    'CREATE INDEX idx_bristol_logs_timestamp ON bristol_logs (timestamp)',
  );
  late final Index idxSleepLogsStartedAt = Index(
    'idx_sleep_logs_started_at',
    'CREATE INDEX idx_sleep_logs_started_at ON sleep_logs (started_at)',
  );
  late final Index idxCustomTrackerLogsTimestamp = Index(
    'idx_custom_tracker_logs_timestamp',
    'CREATE INDEX idx_custom_tracker_logs_timestamp ON custom_tracker_logs (timestamp)',
  );
  late final Index idxEnergyLogsTimestamp = Index(
    'idx_energy_logs_timestamp',
    'CREATE INDEX idx_energy_logs_timestamp ON energy_logs (timestamp)',
  );
  late final Index idxWeatherLogsTimestamp = Index(
    'idx_weather_logs_timestamp',
    'CREATE INDEX idx_weather_logs_timestamp ON weather_logs (timestamp)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    symptomLogs,
    mealLogs,
    medicationLogs,
    allergyProfileRows,
    productCacheRows,
    favoriteRows,
    vitalLogs,
    watchedTriggerRows,
    pantryItemRows,
    appSettingsRows,
    medicationScheduleRows,
    recipeRows,
    trustedProductRows,
    careTeamRows,
    photoRows,
    networkCallRows,
    flareEpisodeRows,
    episodeMedResponseRows,
    episodeFlagOverrideRows,
    documentRecordRows,
    painLogs,
    bristolLogs,
    appointmentRows,
    sleepLogs,
    customTrackerRows,
    customTrackerLogs,
    energyLogs,
    weatherLogs,
    idxSymptomLogsTimestamp,
    idxMealLogsTimestamp,
    idxMedicationLogsTimestamp,
    idxVitalLogsTimestamp,
    idxFlareEpisodesStartedAt,
    idxEpisodeMedResponsesRecordedAt,
    idxEpisodeFlagOverridesRecord,
    idxPainLogsTimestamp,
    idxBristolLogsTimestamp,
    idxSleepLogsStartedAt,
    idxCustomTrackerLogsTimestamp,
    idxEnergyLogsTimestamp,
    idxWeatherLogsTimestamp,
  ];
}

typedef $$SymptomLogsTableCreateCompanionBuilder =
    SymptomLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required String symptom,
      required int severity,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<String> bodySite,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });
typedef $$SymptomLogsTableUpdateCompanionBuilder =
    SymptomLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> symptom,
      Value<int> severity,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<String> bodySite,
      Value<DateTime?> startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });

class $$SymptomLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodySite => $composableBuilder(
    column: $table.bodySite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SymptomLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodySite => $composableBuilder(
    column: $table.bodySite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SymptomLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SymptomLogsTable> {
  $$SymptomLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get symptom =>
      $composableBuilder(column: $table.symptom, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodySite =>
      $composableBuilder(column: $table.bodySite, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);
}

class $$SymptomLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SymptomLogsTable,
          SymptomLog,
          $$SymptomLogsTableFilterComposer,
          $$SymptomLogsTableOrderingComposer,
          $$SymptomLogsTableAnnotationComposer,
          $$SymptomLogsTableCreateCompanionBuilder,
          $$SymptomLogsTableUpdateCompanionBuilder,
          (
            SymptomLog,
            BaseReferences<_$AppDatabase, $SymptomLogsTable, SymptomLog>,
          ),
          SymptomLog,
          PrefetchHooks Function()
        > {
  $$SymptomLogsTableTableManager(_$AppDatabase db, $SymptomLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SymptomLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SymptomLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SymptomLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> symptom = const Value.absent(),
                Value<int> severity = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<String> bodySite = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomLogsCompanion(
                id: id,
                timestamp: timestamp,
                symptom: symptom,
                severity: severity,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                bodySite: bodySite,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String symptom,
                required int severity,
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<String> bodySite = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SymptomLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                symptom: symptom,
                severity: severity,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                bodySite: bodySite,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SymptomLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SymptomLogsTable,
      SymptomLog,
      $$SymptomLogsTableFilterComposer,
      $$SymptomLogsTableOrderingComposer,
      $$SymptomLogsTableAnnotationComposer,
      $$SymptomLogsTableCreateCompanionBuilder,
      $$SymptomLogsTableUpdateCompanionBuilder,
      (
        SymptomLog,
        BaseReferences<_$AppDatabase, $SymptomLogsTable, SymptomLog>,
      ),
      SymptomLog,
      PrefetchHooks Function()
    >;
typedef $$MealLogsTableCreateCompanionBuilder =
    MealLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required String mealType,
      required String foods,
      Value<bool> glutenFree,
      Value<bool> ateOut,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<int> rowid,
    });
typedef $$MealLogsTableUpdateCompanionBuilder =
    MealLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> mealType,
      Value<String> foods,
      Value<bool> glutenFree,
      Value<bool> ateOut,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<int> rowid,
    });

class $$MealLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foods => $composableBuilder(
    column: $table.foods,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get glutenFree => $composableBuilder(
    column: $table.glutenFree,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ateOut => $composableBuilder(
    column: $table.ateOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foods => $composableBuilder(
    column: $table.foods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get glutenFree => $composableBuilder(
    column: $table.glutenFree,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ateOut => $composableBuilder(
    column: $table.ateOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get foods =>
      $composableBuilder(column: $table.foods, builder: (column) => column);

  GeneratedColumn<bool> get glutenFree => $composableBuilder(
    column: $table.glutenFree,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ateOut =>
      $composableBuilder(column: $table.ateOut, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );
}

class $$MealLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealLogsTable,
          MealLog,
          $$MealLogsTableFilterComposer,
          $$MealLogsTableOrderingComposer,
          $$MealLogsTableAnnotationComposer,
          $$MealLogsTableCreateCompanionBuilder,
          $$MealLogsTableUpdateCompanionBuilder,
          (MealLog, BaseReferences<_$AppDatabase, $MealLogsTable, MealLog>),
          MealLog,
          PrefetchHooks Function()
        > {
  $$MealLogsTableTableManager(_$AppDatabase db, $MealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String> foods = const Value.absent(),
                Value<bool> glutenFree = const Value.absent(),
                Value<bool> ateOut = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion(
                id: id,
                timestamp: timestamp,
                mealType: mealType,
                foods: foods,
                glutenFree: glutenFree,
                ateOut: ateOut,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String mealType,
                required String foods,
                Value<bool> glutenFree = const Value.absent(),
                Value<bool> ateOut = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                mealType: mealType,
                foods: foods,
                glutenFree: glutenFree,
                ateOut: ateOut,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealLogsTable,
      MealLog,
      $$MealLogsTableFilterComposer,
      $$MealLogsTableOrderingComposer,
      $$MealLogsTableAnnotationComposer,
      $$MealLogsTableCreateCompanionBuilder,
      $$MealLogsTableUpdateCompanionBuilder,
      (MealLog, BaseReferences<_$AppDatabase, $MealLogsTable, MealLog>),
      MealLog,
      PrefetchHooks Function()
    >;
typedef $$MedicationLogsTableCreateCompanionBuilder =
    MedicationLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required String name,
      required String dose,
      Value<String> notes,
      Value<String> status,
      Value<String?> photoId,
      Value<String> corrections,
      Value<DateTime?> scheduledFor,
      Value<int> rowid,
    });
typedef $$MedicationLogsTableUpdateCompanionBuilder =
    MedicationLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> name,
      Value<String> dose,
      Value<String> notes,
      Value<String> status,
      Value<String?> photoId,
      Value<String> corrections,
      Value<DateTime?> scheduledFor,
      Value<int> rowid,
    });

class $$MedicationLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicationLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationLogsTable> {
  $$MedicationLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => column,
  );
}

class $$MedicationLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationLogsTable,
          MedicationLog,
          $$MedicationLogsTableFilterComposer,
          $$MedicationLogsTableOrderingComposer,
          $$MedicationLogsTableAnnotationComposer,
          $$MedicationLogsTableCreateCompanionBuilder,
          $$MedicationLogsTableUpdateCompanionBuilder,
          (
            MedicationLog,
            BaseReferences<_$AppDatabase, $MedicationLogsTable, MedicationLog>,
          ),
          MedicationLog,
          PrefetchHooks Function()
        > {
  $$MedicationLogsTableTableManager(
    _$AppDatabase db,
    $MedicationLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<DateTime?> scheduledFor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationLogsCompanion(
                id: id,
                timestamp: timestamp,
                name: name,
                dose: dose,
                notes: notes,
                status: status,
                photoId: photoId,
                corrections: corrections,
                scheduledFor: scheduledFor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String name,
                required String dose,
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<DateTime?> scheduledFor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                name: name,
                dose: dose,
                notes: notes,
                status: status,
                photoId: photoId,
                corrections: corrections,
                scheduledFor: scheduledFor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicationLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationLogsTable,
      MedicationLog,
      $$MedicationLogsTableFilterComposer,
      $$MedicationLogsTableOrderingComposer,
      $$MedicationLogsTableAnnotationComposer,
      $$MedicationLogsTableCreateCompanionBuilder,
      $$MedicationLogsTableUpdateCompanionBuilder,
      (
        MedicationLog,
        BaseReferences<_$AppDatabase, $MedicationLogsTable, MedicationLog>,
      ),
      MedicationLog,
      PrefetchHooks Function()
    >;
typedef $$AllergyProfileRowsTableCreateCompanionBuilder =
    AllergyProfileRowsCompanion Function({
      Value<int> id,
      Value<String> packId,
      Value<String> allergens,
      Value<String> customAllergens,
      Value<DateTime?> updatedAt,
    });
typedef $$AllergyProfileRowsTableUpdateCompanionBuilder =
    AllergyProfileRowsCompanion Function({
      Value<int> id,
      Value<String> packId,
      Value<String> allergens,
      Value<String> customAllergens,
      Value<DateTime?> updatedAt,
    });

class $$AllergyProfileRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AllergyProfileRowsTable> {
  $$AllergyProfileRowsTableFilterComposer({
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

  ColumnFilters<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergens => $composableBuilder(
    column: $table.allergens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customAllergens => $composableBuilder(
    column: $table.customAllergens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllergyProfileRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AllergyProfileRowsTable> {
  $$AllergyProfileRowsTableOrderingComposer({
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

  ColumnOrderings<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergens => $composableBuilder(
    column: $table.allergens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customAllergens => $composableBuilder(
    column: $table.customAllergens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllergyProfileRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllergyProfileRowsTable> {
  $$AllergyProfileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packId =>
      $composableBuilder(column: $table.packId, builder: (column) => column);

  GeneratedColumn<String> get allergens =>
      $composableBuilder(column: $table.allergens, builder: (column) => column);

  GeneratedColumn<String> get customAllergens => $composableBuilder(
    column: $table.customAllergens,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AllergyProfileRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllergyProfileRowsTable,
          AllergyProfileRow,
          $$AllergyProfileRowsTableFilterComposer,
          $$AllergyProfileRowsTableOrderingComposer,
          $$AllergyProfileRowsTableAnnotationComposer,
          $$AllergyProfileRowsTableCreateCompanionBuilder,
          $$AllergyProfileRowsTableUpdateCompanionBuilder,
          (
            AllergyProfileRow,
            BaseReferences<
              _$AppDatabase,
              $AllergyProfileRowsTable,
              AllergyProfileRow
            >,
          ),
          AllergyProfileRow,
          PrefetchHooks Function()
        > {
  $$AllergyProfileRowsTableTableManager(
    _$AppDatabase db,
    $AllergyProfileRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllergyProfileRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllergyProfileRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllergyProfileRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> packId = const Value.absent(),
                Value<String> allergens = const Value.absent(),
                Value<String> customAllergens = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => AllergyProfileRowsCompanion(
                id: id,
                packId: packId,
                allergens: allergens,
                customAllergens: customAllergens,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> packId = const Value.absent(),
                Value<String> allergens = const Value.absent(),
                Value<String> customAllergens = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => AllergyProfileRowsCompanion.insert(
                id: id,
                packId: packId,
                allergens: allergens,
                customAllergens: customAllergens,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllergyProfileRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllergyProfileRowsTable,
      AllergyProfileRow,
      $$AllergyProfileRowsTableFilterComposer,
      $$AllergyProfileRowsTableOrderingComposer,
      $$AllergyProfileRowsTableAnnotationComposer,
      $$AllergyProfileRowsTableCreateCompanionBuilder,
      $$AllergyProfileRowsTableUpdateCompanionBuilder,
      (
        AllergyProfileRow,
        BaseReferences<
          _$AppDatabase,
          $AllergyProfileRowsTable,
          AllergyProfileRow
        >,
      ),
      AllergyProfileRow,
      PrefetchHooks Function()
    >;
typedef $$ProductCacheRowsTableCreateCompanionBuilder =
    ProductCacheRowsCompanion Function({
      required String barcode,
      Value<String> name,
      Value<String> brands,
      Value<String> ingredientsText,
      Value<String> allergenKeys,
      Value<String> traceKeys,
      Value<bool> hasAllergenData,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$ProductCacheRowsTableUpdateCompanionBuilder =
    ProductCacheRowsCompanion Function({
      Value<String> barcode,
      Value<String> name,
      Value<String> brands,
      Value<String> ingredientsText,
      Value<String> allergenKeys,
      Value<String> traceKeys,
      Value<bool> hasAllergenData,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$ProductCacheRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductCacheRowsTable> {
  $$ProductCacheRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brands => $composableBuilder(
    column: $table.brands,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredientsText => $composableBuilder(
    column: $table.ingredientsText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergenKeys => $composableBuilder(
    column: $table.allergenKeys,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get traceKeys => $composableBuilder(
    column: $table.traceKeys,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasAllergenData => $composableBuilder(
    column: $table.hasAllergenData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductCacheRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductCacheRowsTable> {
  $$ProductCacheRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brands => $composableBuilder(
    column: $table.brands,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredientsText => $composableBuilder(
    column: $table.ingredientsText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergenKeys => $composableBuilder(
    column: $table.allergenKeys,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get traceKeys => $composableBuilder(
    column: $table.traceKeys,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasAllergenData => $composableBuilder(
    column: $table.hasAllergenData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductCacheRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductCacheRowsTable> {
  $$ProductCacheRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brands =>
      $composableBuilder(column: $table.brands, builder: (column) => column);

  GeneratedColumn<String> get ingredientsText => $composableBuilder(
    column: $table.ingredientsText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allergenKeys => $composableBuilder(
    column: $table.allergenKeys,
    builder: (column) => column,
  );

  GeneratedColumn<String> get traceKeys =>
      $composableBuilder(column: $table.traceKeys, builder: (column) => column);

  GeneratedColumn<bool> get hasAllergenData => $composableBuilder(
    column: $table.hasAllergenData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ProductCacheRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductCacheRowsTable,
          ProductCacheRow,
          $$ProductCacheRowsTableFilterComposer,
          $$ProductCacheRowsTableOrderingComposer,
          $$ProductCacheRowsTableAnnotationComposer,
          $$ProductCacheRowsTableCreateCompanionBuilder,
          $$ProductCacheRowsTableUpdateCompanionBuilder,
          (
            ProductCacheRow,
            BaseReferences<
              _$AppDatabase,
              $ProductCacheRowsTable,
              ProductCacheRow
            >,
          ),
          ProductCacheRow,
          PrefetchHooks Function()
        > {
  $$ProductCacheRowsTableTableManager(
    _$AppDatabase db,
    $ProductCacheRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductCacheRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductCacheRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductCacheRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> brands = const Value.absent(),
                Value<String> ingredientsText = const Value.absent(),
                Value<String> allergenKeys = const Value.absent(),
                Value<String> traceKeys = const Value.absent(),
                Value<bool> hasAllergenData = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductCacheRowsCompanion(
                barcode: barcode,
                name: name,
                brands: brands,
                ingredientsText: ingredientsText,
                allergenKeys: allergenKeys,
                traceKeys: traceKeys,
                hasAllergenData: hasAllergenData,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                Value<String> name = const Value.absent(),
                Value<String> brands = const Value.absent(),
                Value<String> ingredientsText = const Value.absent(),
                Value<String> allergenKeys = const Value.absent(),
                Value<String> traceKeys = const Value.absent(),
                Value<bool> hasAllergenData = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductCacheRowsCompanion.insert(
                barcode: barcode,
                name: name,
                brands: brands,
                ingredientsText: ingredientsText,
                allergenKeys: allergenKeys,
                traceKeys: traceKeys,
                hasAllergenData: hasAllergenData,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductCacheRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductCacheRowsTable,
      ProductCacheRow,
      $$ProductCacheRowsTableFilterComposer,
      $$ProductCacheRowsTableOrderingComposer,
      $$ProductCacheRowsTableAnnotationComposer,
      $$ProductCacheRowsTableCreateCompanionBuilder,
      $$ProductCacheRowsTableUpdateCompanionBuilder,
      (
        ProductCacheRow,
        BaseReferences<_$AppDatabase, $ProductCacheRowsTable, ProductCacheRow>,
      ),
      ProductCacheRow,
      PrefetchHooks Function()
    >;
typedef $$FavoriteRowsTableCreateCompanionBuilder =
    FavoriteRowsCompanion Function({
      required String id,
      required String kind,
      required String label,
      required String payload,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$FavoriteRowsTableUpdateCompanionBuilder =
    FavoriteRowsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> label,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$FavoriteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteRowsTable> {
  $$FavoriteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoriteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteRowsTable,
          FavoriteRow,
          $$FavoriteRowsTableFilterComposer,
          $$FavoriteRowsTableOrderingComposer,
          $$FavoriteRowsTableAnnotationComposer,
          $$FavoriteRowsTableCreateCompanionBuilder,
          $$FavoriteRowsTableUpdateCompanionBuilder,
          (
            FavoriteRow,
            BaseReferences<_$AppDatabase, $FavoriteRowsTable, FavoriteRow>,
          ),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoriteRowsTableTableManager(_$AppDatabase db, $FavoriteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRowsCompanion(
                id: id,
                kind: kind,
                label: label,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String label,
                required String payload,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FavoriteRowsCompanion.insert(
                id: id,
                kind: kind,
                label: label,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteRowsTable,
      FavoriteRow,
      $$FavoriteRowsTableFilterComposer,
      $$FavoriteRowsTableOrderingComposer,
      $$FavoriteRowsTableAnnotationComposer,
      $$FavoriteRowsTableCreateCompanionBuilder,
      $$FavoriteRowsTableUpdateCompanionBuilder,
      (
        FavoriteRow,
        BaseReferences<_$AppDatabase, $FavoriteRowsTable, FavoriteRow>,
      ),
      FavoriteRow,
      PrefetchHooks Function()
    >;
typedef $$VitalLogsTableCreateCompanionBuilder =
    VitalLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      Value<String> position,
      Value<int?> heartRate,
      Value<int?> systolic,
      Value<int?> diastolic,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<int> rowid,
    });
typedef $$VitalLogsTableUpdateCompanionBuilder =
    VitalLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> position,
      Value<int?> heartRate,
      Value<int?> systolic,
      Value<int?> diastolic,
      Value<String> notes,
      Value<String?> photoId,
      Value<String> corrections,
      Value<int> rowid,
    });

class $$VitalLogsTableFilterComposer
    extends Composer<_$AppDatabase, $VitalLogsTable> {
  $$VitalLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systolic => $composableBuilder(
    column: $table.systolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diastolic => $composableBuilder(
    column: $table.diastolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VitalLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $VitalLogsTable> {
  $$VitalLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systolic => $composableBuilder(
    column: $table.systolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diastolic => $composableBuilder(
    column: $table.diastolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VitalLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VitalLogsTable> {
  $$VitalLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  GeneratedColumn<int> get systolic =>
      $composableBuilder(column: $table.systolic, builder: (column) => column);

  GeneratedColumn<int> get diastolic =>
      $composableBuilder(column: $table.diastolic, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );
}

class $$VitalLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VitalLogsTable,
          VitalLog,
          $$VitalLogsTableFilterComposer,
          $$VitalLogsTableOrderingComposer,
          $$VitalLogsTableAnnotationComposer,
          $$VitalLogsTableCreateCompanionBuilder,
          $$VitalLogsTableUpdateCompanionBuilder,
          (VitalLog, BaseReferences<_$AppDatabase, $VitalLogsTable, VitalLog>),
          VitalLog,
          PrefetchHooks Function()
        > {
  $$VitalLogsTableTableManager(_$AppDatabase db, $VitalLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VitalLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VitalLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VitalLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> position = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> systolic = const Value.absent(),
                Value<int?> diastolic = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VitalLogsCompanion(
                id: id,
                timestamp: timestamp,
                position: position,
                heartRate: heartRate,
                systolic: systolic,
                diastolic: diastolic,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                Value<String> position = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
                Value<int?> systolic = const Value.absent(),
                Value<int?> diastolic = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VitalLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                position: position,
                heartRate: heartRate,
                systolic: systolic,
                diastolic: diastolic,
                notes: notes,
                photoId: photoId,
                corrections: corrections,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VitalLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VitalLogsTable,
      VitalLog,
      $$VitalLogsTableFilterComposer,
      $$VitalLogsTableOrderingComposer,
      $$VitalLogsTableAnnotationComposer,
      $$VitalLogsTableCreateCompanionBuilder,
      $$VitalLogsTableUpdateCompanionBuilder,
      (VitalLog, BaseReferences<_$AppDatabase, $VitalLogsTable, VitalLog>),
      VitalLog,
      PrefetchHooks Function()
    >;
typedef $$WatchedTriggerRowsTableCreateCompanionBuilder =
    WatchedTriggerRowsCompanion Function({
      required String name,
      Value<String> category,
      required DateTime watchedAt,
      Value<int> rowid,
    });
typedef $$WatchedTriggerRowsTableUpdateCompanionBuilder =
    WatchedTriggerRowsCompanion Function({
      Value<String> name,
      Value<String> category,
      Value<DateTime> watchedAt,
      Value<int> rowid,
    });

class $$WatchedTriggerRowsTableFilterComposer
    extends Composer<_$AppDatabase, $WatchedTriggerRowsTable> {
  $$WatchedTriggerRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchedTriggerRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchedTriggerRowsTable> {
  $$WatchedTriggerRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchedTriggerRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchedTriggerRowsTable> {
  $$WatchedTriggerRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get watchedAt =>
      $composableBuilder(column: $table.watchedAt, builder: (column) => column);
}

class $$WatchedTriggerRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchedTriggerRowsTable,
          WatchedTriggerRow,
          $$WatchedTriggerRowsTableFilterComposer,
          $$WatchedTriggerRowsTableOrderingComposer,
          $$WatchedTriggerRowsTableAnnotationComposer,
          $$WatchedTriggerRowsTableCreateCompanionBuilder,
          $$WatchedTriggerRowsTableUpdateCompanionBuilder,
          (
            WatchedTriggerRow,
            BaseReferences<
              _$AppDatabase,
              $WatchedTriggerRowsTable,
              WatchedTriggerRow
            >,
          ),
          WatchedTriggerRow,
          PrefetchHooks Function()
        > {
  $$WatchedTriggerRowsTableTableManager(
    _$AppDatabase db,
    $WatchedTriggerRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchedTriggerRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchedTriggerRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchedTriggerRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> watchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchedTriggerRowsCompanion(
                name: name,
                category: category,
                watchedAt: watchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                Value<String> category = const Value.absent(),
                required DateTime watchedAt,
                Value<int> rowid = const Value.absent(),
              }) => WatchedTriggerRowsCompanion.insert(
                name: name,
                category: category,
                watchedAt: watchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchedTriggerRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchedTriggerRowsTable,
      WatchedTriggerRow,
      $$WatchedTriggerRowsTableFilterComposer,
      $$WatchedTriggerRowsTableOrderingComposer,
      $$WatchedTriggerRowsTableAnnotationComposer,
      $$WatchedTriggerRowsTableCreateCompanionBuilder,
      $$WatchedTriggerRowsTableUpdateCompanionBuilder,
      (
        WatchedTriggerRow,
        BaseReferences<
          _$AppDatabase,
          $WatchedTriggerRowsTable,
          WatchedTriggerRow
        >,
      ),
      WatchedTriggerRow,
      PrefetchHooks Function()
    >;
typedef $$PantryItemRowsTableCreateCompanionBuilder =
    PantryItemRowsCompanion Function({
      required String id,
      required String name,
      Value<String?> barcode,
      Value<double> quantity,
      Value<DateTime?> expiryDate,
      required DateTime addedAt,
      Value<String> category,
      Value<int> rowid,
    });
typedef $$PantryItemRowsTableUpdateCompanionBuilder =
    PantryItemRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> barcode,
      Value<double> quantity,
      Value<DateTime?> expiryDate,
      Value<DateTime> addedAt,
      Value<String> category,
      Value<int> rowid,
    });

class $$PantryItemRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PantryItemRowsTable> {
  $$PantryItemRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PantryItemRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PantryItemRowsTable> {
  $$PantryItemRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PantryItemRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PantryItemRowsTable> {
  $$PantryItemRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);
}

class $$PantryItemRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PantryItemRowsTable,
          PantryItemRow,
          $$PantryItemRowsTableFilterComposer,
          $$PantryItemRowsTableOrderingComposer,
          $$PantryItemRowsTableAnnotationComposer,
          $$PantryItemRowsTableCreateCompanionBuilder,
          $$PantryItemRowsTableUpdateCompanionBuilder,
          (
            PantryItemRow,
            BaseReferences<_$AppDatabase, $PantryItemRowsTable, PantryItemRow>,
          ),
          PantryItemRow,
          PrefetchHooks Function()
        > {
  $$PantryItemRowsTableTableManager(
    _$AppDatabase db,
    $PantryItemRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PantryItemRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PantryItemRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PantryItemRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PantryItemRowsCompanion(
                id: id,
                name: name,
                barcode: barcode,
                quantity: quantity,
                expiryDate: expiryDate,
                addedAt: addedAt,
                category: category,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> barcode = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                required DateTime addedAt,
                Value<String> category = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PantryItemRowsCompanion.insert(
                id: id,
                name: name,
                barcode: barcode,
                quantity: quantity,
                expiryDate: expiryDate,
                addedAt: addedAt,
                category: category,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PantryItemRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PantryItemRowsTable,
      PantryItemRow,
      $$PantryItemRowsTableFilterComposer,
      $$PantryItemRowsTableOrderingComposer,
      $$PantryItemRowsTableAnnotationComposer,
      $$PantryItemRowsTableCreateCompanionBuilder,
      $$PantryItemRowsTableUpdateCompanionBuilder,
      (
        PantryItemRow,
        BaseReferences<_$AppDatabase, $PantryItemRowsTable, PantryItemRow>,
      ),
      PantryItemRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsRowsTableCreateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      required String key,
      Value<String> value,
      Value<int> rowid,
    });
typedef $$AppSettingsRowsTableUpdateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableFilterComposer({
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

class $$AppSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableOrderingComposer({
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

class $$AppSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableAnnotationComposer({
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

class $$AppSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsRowsTable,
          AppSettingsRow,
          $$AppSettingsRowsTableFilterComposer,
          $$AppSettingsRowsTableOrderingComposer,
          $$AppSettingsRowsTableAnnotationComposer,
          $$AppSettingsRowsTableCreateCompanionBuilder,
          $$AppSettingsRowsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsRowsTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsRowsTableTableManager(
    _$AppDatabase db,
    $AppSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsRowsCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsRowsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsRowsTable,
      AppSettingsRow,
      $$AppSettingsRowsTableFilterComposer,
      $$AppSettingsRowsTableOrderingComposer,
      $$AppSettingsRowsTableAnnotationComposer,
      $$AppSettingsRowsTableCreateCompanionBuilder,
      $$AppSettingsRowsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsRowsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$MedicationScheduleRowsTableCreateCompanionBuilder =
    MedicationScheduleRowsCompanion Function({
      required String id,
      required String name,
      Value<String> dose,
      Value<String> times,
      Value<String> glutenStatus,
      Value<bool> active,
      required DateTime createdAt,
      Value<String?> photoId,
      Value<int> rowid,
    });
typedef $$MedicationScheduleRowsTableUpdateCompanionBuilder =
    MedicationScheduleRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> dose,
      Value<String> times,
      Value<String> glutenStatus,
      Value<bool> active,
      Value<DateTime> createdAt,
      Value<String?> photoId,
      Value<int> rowid,
    });

class $$MedicationScheduleRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationScheduleRowsTable> {
  $$MedicationScheduleRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glutenStatus => $composableBuilder(
    column: $table.glutenStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicationScheduleRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationScheduleRowsTable> {
  $$MedicationScheduleRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glutenStatus => $composableBuilder(
    column: $table.glutenStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationScheduleRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationScheduleRowsTable> {
  $$MedicationScheduleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get glutenStatus => $composableBuilder(
    column: $table.glutenStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);
}

class $$MedicationScheduleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationScheduleRowsTable,
          MedicationScheduleRow,
          $$MedicationScheduleRowsTableFilterComposer,
          $$MedicationScheduleRowsTableOrderingComposer,
          $$MedicationScheduleRowsTableAnnotationComposer,
          $$MedicationScheduleRowsTableCreateCompanionBuilder,
          $$MedicationScheduleRowsTableUpdateCompanionBuilder,
          (
            MedicationScheduleRow,
            BaseReferences<
              _$AppDatabase,
              $MedicationScheduleRowsTable,
              MedicationScheduleRow
            >,
          ),
          MedicationScheduleRow,
          PrefetchHooks Function()
        > {
  $$MedicationScheduleRowsTableTableManager(
    _$AppDatabase db,
    $MedicationScheduleRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationScheduleRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MedicationScheduleRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MedicationScheduleRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> glutenStatus = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationScheduleRowsCompanion(
                id: id,
                name: name,
                dose: dose,
                times: times,
                glutenStatus: glutenStatus,
                active: active,
                createdAt: createdAt,
                photoId: photoId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> dose = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> glutenStatus = const Value.absent(),
                Value<bool> active = const Value.absent(),
                required DateTime createdAt,
                Value<String?> photoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationScheduleRowsCompanion.insert(
                id: id,
                name: name,
                dose: dose,
                times: times,
                glutenStatus: glutenStatus,
                active: active,
                createdAt: createdAt,
                photoId: photoId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicationScheduleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationScheduleRowsTable,
      MedicationScheduleRow,
      $$MedicationScheduleRowsTableFilterComposer,
      $$MedicationScheduleRowsTableOrderingComposer,
      $$MedicationScheduleRowsTableAnnotationComposer,
      $$MedicationScheduleRowsTableCreateCompanionBuilder,
      $$MedicationScheduleRowsTableUpdateCompanionBuilder,
      (
        MedicationScheduleRow,
        BaseReferences<
          _$AppDatabase,
          $MedicationScheduleRowsTable,
          MedicationScheduleRow
        >,
      ),
      MedicationScheduleRow,
      PrefetchHooks Function()
    >;
typedef $$RecipeRowsTableCreateCompanionBuilder =
    RecipeRowsCompanion Function({
      required String id,
      required String title,
      Value<String> source,
      Value<String> ingredients,
      Value<String> steps,
      Value<String> notes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$RecipeRowsTableUpdateCompanionBuilder =
    RecipeRowsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> source,
      Value<String> ingredients,
      Value<String> steps,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$RecipeRowsTableFilterComposer
    extends Composer<_$AppDatabase, $RecipeRowsTable> {
  $$RecipeRowsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipeRowsTable> {
  $$RecipeRowsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipeRowsTable> {
  $$RecipeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => column,
  );

  GeneratedColumn<String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecipeRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipeRowsTable,
          RecipeRow,
          $$RecipeRowsTableFilterComposer,
          $$RecipeRowsTableOrderingComposer,
          $$RecipeRowsTableAnnotationComposer,
          $$RecipeRowsTableCreateCompanionBuilder,
          $$RecipeRowsTableUpdateCompanionBuilder,
          (
            RecipeRow,
            BaseReferences<_$AppDatabase, $RecipeRowsTable, RecipeRow>,
          ),
          RecipeRow,
          PrefetchHooks Function()
        > {
  $$RecipeRowsTableTableManager(_$AppDatabase db, $RecipeRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> ingredients = const Value.absent(),
                Value<String> steps = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeRowsCompanion(
                id: id,
                title: title,
                source: source,
                ingredients: ingredients,
                steps: steps,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> source = const Value.absent(),
                Value<String> ingredients = const Value.absent(),
                Value<String> steps = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RecipeRowsCompanion.insert(
                id: id,
                title: title,
                source: source,
                ingredients: ingredients,
                steps: steps,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipeRowsTable,
      RecipeRow,
      $$RecipeRowsTableFilterComposer,
      $$RecipeRowsTableOrderingComposer,
      $$RecipeRowsTableAnnotationComposer,
      $$RecipeRowsTableCreateCompanionBuilder,
      $$RecipeRowsTableUpdateCompanionBuilder,
      (RecipeRow, BaseReferences<_$AppDatabase, $RecipeRowsTable, RecipeRow>),
      RecipeRow,
      PrefetchHooks Function()
    >;
typedef $$TrustedProductRowsTableCreateCompanionBuilder =
    TrustedProductRowsCompanion Function({
      required String barcode,
      Value<String> name,
      required DateTime markedAt,
      Value<String> verdictLevel,
      Value<String> fingerprint,
      Value<int> rowid,
    });
typedef $$TrustedProductRowsTableUpdateCompanionBuilder =
    TrustedProductRowsCompanion Function({
      Value<String> barcode,
      Value<String> name,
      Value<DateTime> markedAt,
      Value<String> verdictLevel,
      Value<String> fingerprint,
      Value<int> rowid,
    });

class $$TrustedProductRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TrustedProductRowsTable> {
  $$TrustedProductRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get markedAt => $composableBuilder(
    column: $table.markedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verdictLevel => $composableBuilder(
    column: $table.verdictLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrustedProductRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrustedProductRowsTable> {
  $$TrustedProductRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get markedAt => $composableBuilder(
    column: $table.markedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdictLevel => $composableBuilder(
    column: $table.verdictLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrustedProductRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrustedProductRowsTable> {
  $$TrustedProductRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get markedAt =>
      $composableBuilder(column: $table.markedAt, builder: (column) => column);

  GeneratedColumn<String> get verdictLevel => $composableBuilder(
    column: $table.verdictLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );
}

class $$TrustedProductRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrustedProductRowsTable,
          TrustedProductRow,
          $$TrustedProductRowsTableFilterComposer,
          $$TrustedProductRowsTableOrderingComposer,
          $$TrustedProductRowsTableAnnotationComposer,
          $$TrustedProductRowsTableCreateCompanionBuilder,
          $$TrustedProductRowsTableUpdateCompanionBuilder,
          (
            TrustedProductRow,
            BaseReferences<
              _$AppDatabase,
              $TrustedProductRowsTable,
              TrustedProductRow
            >,
          ),
          TrustedProductRow,
          PrefetchHooks Function()
        > {
  $$TrustedProductRowsTableTableManager(
    _$AppDatabase db,
    $TrustedProductRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrustedProductRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrustedProductRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrustedProductRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> markedAt = const Value.absent(),
                Value<String> verdictLevel = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedProductRowsCompanion(
                barcode: barcode,
                name: name,
                markedAt: markedAt,
                verdictLevel: verdictLevel,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                Value<String> name = const Value.absent(),
                required DateTime markedAt,
                Value<String> verdictLevel = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedProductRowsCompanion.insert(
                barcode: barcode,
                name: name,
                markedAt: markedAt,
                verdictLevel: verdictLevel,
                fingerprint: fingerprint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrustedProductRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrustedProductRowsTable,
      TrustedProductRow,
      $$TrustedProductRowsTableFilterComposer,
      $$TrustedProductRowsTableOrderingComposer,
      $$TrustedProductRowsTableAnnotationComposer,
      $$TrustedProductRowsTableCreateCompanionBuilder,
      $$TrustedProductRowsTableUpdateCompanionBuilder,
      (
        TrustedProductRow,
        BaseReferences<
          _$AppDatabase,
          $TrustedProductRowsTable,
          TrustedProductRow
        >,
      ),
      TrustedProductRow,
      PrefetchHooks Function()
    >;
typedef $$CareTeamRowsTableCreateCompanionBuilder =
    CareTeamRowsCompanion Function({
      required String id,
      required String name,
      Value<String> role,
      Value<String> contact,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CareTeamRowsTableUpdateCompanionBuilder =
    CareTeamRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> role,
      Value<String> contact,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CareTeamRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CareTeamRowsTable> {
  $$CareTeamRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CareTeamRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CareTeamRowsTable> {
  $$CareTeamRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CareTeamRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareTeamRowsTable> {
  $$CareTeamRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get contact =>
      $composableBuilder(column: $table.contact, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CareTeamRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareTeamRowsTable,
          CareTeamRow,
          $$CareTeamRowsTableFilterComposer,
          $$CareTeamRowsTableOrderingComposer,
          $$CareTeamRowsTableAnnotationComposer,
          $$CareTeamRowsTableCreateCompanionBuilder,
          $$CareTeamRowsTableUpdateCompanionBuilder,
          (
            CareTeamRow,
            BaseReferences<_$AppDatabase, $CareTeamRowsTable, CareTeamRow>,
          ),
          CareTeamRow,
          PrefetchHooks Function()
        > {
  $$CareTeamRowsTableTableManager(_$AppDatabase db, $CareTeamRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareTeamRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareTeamRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareTeamRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> contact = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareTeamRowsCompanion(
                id: id,
                name: name,
                role: role,
                contact: contact,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> role = const Value.absent(),
                Value<String> contact = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CareTeamRowsCompanion.insert(
                id: id,
                name: name,
                role: role,
                contact: contact,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CareTeamRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareTeamRowsTable,
      CareTeamRow,
      $$CareTeamRowsTableFilterComposer,
      $$CareTeamRowsTableOrderingComposer,
      $$CareTeamRowsTableAnnotationComposer,
      $$CareTeamRowsTableCreateCompanionBuilder,
      $$CareTeamRowsTableUpdateCompanionBuilder,
      (
        CareTeamRow,
        BaseReferences<_$AppDatabase, $CareTeamRowsTable, CareTeamRow>,
      ),
      CareTeamRow,
      PrefetchHooks Function()
    >;
typedef $$PhotoRowsTableCreateCompanionBuilder =
    PhotoRowsCompanion Function({
      required String id,
      required String fileName,
      required int byteSize,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PhotoRowsTableUpdateCompanionBuilder =
    PhotoRowsCompanion Function({
      Value<String> id,
      Value<String> fileName,
      Value<int> byteSize,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PhotoRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhotoRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhotoRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotoRowsTable> {
  $$PhotoRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PhotoRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotoRowsTable,
          PhotoRow,
          $$PhotoRowsTableFilterComposer,
          $$PhotoRowsTableOrderingComposer,
          $$PhotoRowsTableAnnotationComposer,
          $$PhotoRowsTableCreateCompanionBuilder,
          $$PhotoRowsTableUpdateCompanionBuilder,
          (PhotoRow, BaseReferences<_$AppDatabase, $PhotoRowsTable, PhotoRow>),
          PhotoRow,
          PrefetchHooks Function()
        > {
  $$PhotoRowsTableTableManager(_$AppDatabase db, $PhotoRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoRowsCompanion(
                id: id,
                fileName: fileName,
                byteSize: byteSize,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fileName,
                required int byteSize,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PhotoRowsCompanion.insert(
                id: id,
                fileName: fileName,
                byteSize: byteSize,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhotoRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotoRowsTable,
      PhotoRow,
      $$PhotoRowsTableFilterComposer,
      $$PhotoRowsTableOrderingComposer,
      $$PhotoRowsTableAnnotationComposer,
      $$PhotoRowsTableCreateCompanionBuilder,
      $$PhotoRowsTableUpdateCompanionBuilder,
      (PhotoRow, BaseReferences<_$AppDatabase, $PhotoRowsTable, PhotoRow>),
      PhotoRow,
      PrefetchHooks Function()
    >;
typedef $$NetworkCallRowsTableCreateCompanionBuilder =
    NetworkCallRowsCompanion Function({
      required String id,
      required DateTime at,
      required String endpointClass,
      Value<String> detail,
      Value<String> outcome,
      Value<int?> responseBytes,
      Value<int> rowid,
    });
typedef $$NetworkCallRowsTableUpdateCompanionBuilder =
    NetworkCallRowsCompanion Function({
      Value<String> id,
      Value<DateTime> at,
      Value<String> endpointClass,
      Value<String> detail,
      Value<String> outcome,
      Value<int?> responseBytes,
      Value<int> rowid,
    });

class $$NetworkCallRowsTableFilterComposer
    extends Composer<_$AppDatabase, $NetworkCallRowsTable> {
  $$NetworkCallRowsTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endpointClass => $composableBuilder(
    column: $table.endpointClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseBytes => $composableBuilder(
    column: $table.responseBytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NetworkCallRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $NetworkCallRowsTable> {
  $$NetworkCallRowsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endpointClass => $composableBuilder(
    column: $table.endpointClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseBytes => $composableBuilder(
    column: $table.responseBytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NetworkCallRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NetworkCallRowsTable> {
  $$NetworkCallRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get endpointClass => $composableBuilder(
    column: $table.endpointClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get responseBytes => $composableBuilder(
    column: $table.responseBytes,
    builder: (column) => column,
  );
}

class $$NetworkCallRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NetworkCallRowsTable,
          NetworkCallRow,
          $$NetworkCallRowsTableFilterComposer,
          $$NetworkCallRowsTableOrderingComposer,
          $$NetworkCallRowsTableAnnotationComposer,
          $$NetworkCallRowsTableCreateCompanionBuilder,
          $$NetworkCallRowsTableUpdateCompanionBuilder,
          (
            NetworkCallRow,
            BaseReferences<
              _$AppDatabase,
              $NetworkCallRowsTable,
              NetworkCallRow
            >,
          ),
          NetworkCallRow,
          PrefetchHooks Function()
        > {
  $$NetworkCallRowsTableTableManager(
    _$AppDatabase db,
    $NetworkCallRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetworkCallRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NetworkCallRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NetworkCallRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> endpointClass = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int?> responseBytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NetworkCallRowsCompanion(
                id: id,
                at: at,
                endpointClass: endpointClass,
                detail: detail,
                outcome: outcome,
                responseBytes: responseBytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime at,
                required String endpointClass,
                Value<String> detail = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int?> responseBytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NetworkCallRowsCompanion.insert(
                id: id,
                at: at,
                endpointClass: endpointClass,
                detail: detail,
                outcome: outcome,
                responseBytes: responseBytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NetworkCallRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NetworkCallRowsTable,
      NetworkCallRow,
      $$NetworkCallRowsTableFilterComposer,
      $$NetworkCallRowsTableOrderingComposer,
      $$NetworkCallRowsTableAnnotationComposer,
      $$NetworkCallRowsTableCreateCompanionBuilder,
      $$NetworkCallRowsTableUpdateCompanionBuilder,
      (
        NetworkCallRow,
        BaseReferences<_$AppDatabase, $NetworkCallRowsTable, NetworkCallRow>,
      ),
      NetworkCallRow,
      PrefetchHooks Function()
    >;
typedef $$FlareEpisodeRowsTableCreateCompanionBuilder =
    FlareEpisodeRowsCompanion Function({
      required String id,
      Value<String> packId,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<String> status,
      Value<String> origin,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int?> severity,
      Value<String> triggers,
      Value<String> whatHelped,
      Value<int> rowid,
    });
typedef $$FlareEpisodeRowsTableUpdateCompanionBuilder =
    FlareEpisodeRowsCompanion Function({
      Value<String> id,
      Value<String> packId,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> status,
      Value<String> origin,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> severity,
      Value<String> triggers,
      Value<String> whatHelped,
      Value<int> rowid,
    });

class $$FlareEpisodeRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FlareEpisodeRowsTable> {
  $$FlareEpisodeRowsTableFilterComposer({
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

  ColumnFilters<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggers => $composableBuilder(
    column: $table.triggers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatHelped => $composableBuilder(
    column: $table.whatHelped,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FlareEpisodeRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlareEpisodeRowsTable> {
  $$FlareEpisodeRowsTableOrderingComposer({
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

  ColumnOrderings<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggers => $composableBuilder(
    column: $table.triggers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatHelped => $composableBuilder(
    column: $table.whatHelped,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FlareEpisodeRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlareEpisodeRowsTable> {
  $$FlareEpisodeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packId =>
      $composableBuilder(column: $table.packId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get triggers =>
      $composableBuilder(column: $table.triggers, builder: (column) => column);

  GeneratedColumn<String> get whatHelped => $composableBuilder(
    column: $table.whatHelped,
    builder: (column) => column,
  );
}

class $$FlareEpisodeRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlareEpisodeRowsTable,
          FlareEpisodeRow,
          $$FlareEpisodeRowsTableFilterComposer,
          $$FlareEpisodeRowsTableOrderingComposer,
          $$FlareEpisodeRowsTableAnnotationComposer,
          $$FlareEpisodeRowsTableCreateCompanionBuilder,
          $$FlareEpisodeRowsTableUpdateCompanionBuilder,
          (
            FlareEpisodeRow,
            BaseReferences<
              _$AppDatabase,
              $FlareEpisodeRowsTable,
              FlareEpisodeRow
            >,
          ),
          FlareEpisodeRow,
          PrefetchHooks Function()
        > {
  $$FlareEpisodeRowsTableTableManager(
    _$AppDatabase db,
    $FlareEpisodeRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlareEpisodeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlareEpisodeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlareEpisodeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> packId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> severity = const Value.absent(),
                Value<String> triggers = const Value.absent(),
                Value<String> whatHelped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlareEpisodeRowsCompanion(
                id: id,
                packId: packId,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                origin: origin,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                severity: severity,
                triggers: triggers,
                whatHelped: whatHelped,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> packId = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> severity = const Value.absent(),
                Value<String> triggers = const Value.absent(),
                Value<String> whatHelped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlareEpisodeRowsCompanion.insert(
                id: id,
                packId: packId,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                origin: origin,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                severity: severity,
                triggers: triggers,
                whatHelped: whatHelped,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FlareEpisodeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlareEpisodeRowsTable,
      FlareEpisodeRow,
      $$FlareEpisodeRowsTableFilterComposer,
      $$FlareEpisodeRowsTableOrderingComposer,
      $$FlareEpisodeRowsTableAnnotationComposer,
      $$FlareEpisodeRowsTableCreateCompanionBuilder,
      $$FlareEpisodeRowsTableUpdateCompanionBuilder,
      (
        FlareEpisodeRow,
        BaseReferences<_$AppDatabase, $FlareEpisodeRowsTable, FlareEpisodeRow>,
      ),
      FlareEpisodeRow,
      PrefetchHooks Function()
    >;
typedef $$EpisodeMedResponseRowsTableCreateCompanionBuilder =
    EpisodeMedResponseRowsCompanion Function({
      required String id,
      Value<String?> episodeId,
      required String medicationName,
      Value<String> dose,
      required String verdict,
      Value<String> notes,
      required DateTime recordedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$EpisodeMedResponseRowsTableUpdateCompanionBuilder =
    EpisodeMedResponseRowsCompanion Function({
      Value<String> id,
      Value<String?> episodeId,
      Value<String> medicationName,
      Value<String> dose,
      Value<String> verdict,
      Value<String> notes,
      Value<DateTime> recordedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$EpisodeMedResponseRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodeMedResponseRowsTable> {
  $$EpisodeMedResponseRowsTableFilterComposer({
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

  ColumnFilters<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicationName => $composableBuilder(
    column: $table.medicationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EpisodeMedResponseRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodeMedResponseRowsTable> {
  $$EpisodeMedResponseRowsTableOrderingComposer({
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

  ColumnOrderings<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicationName => $composableBuilder(
    column: $table.medicationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dose => $composableBuilder(
    column: $table.dose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EpisodeMedResponseRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodeMedResponseRowsTable> {
  $$EpisodeMedResponseRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get episodeId =>
      $composableBuilder(column: $table.episodeId, builder: (column) => column);

  GeneratedColumn<String> get medicationName => $composableBuilder(
    column: $table.medicationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EpisodeMedResponseRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodeMedResponseRowsTable,
          EpisodeMedResponseRow,
          $$EpisodeMedResponseRowsTableFilterComposer,
          $$EpisodeMedResponseRowsTableOrderingComposer,
          $$EpisodeMedResponseRowsTableAnnotationComposer,
          $$EpisodeMedResponseRowsTableCreateCompanionBuilder,
          $$EpisodeMedResponseRowsTableUpdateCompanionBuilder,
          (
            EpisodeMedResponseRow,
            BaseReferences<
              _$AppDatabase,
              $EpisodeMedResponseRowsTable,
              EpisodeMedResponseRow
            >,
          ),
          EpisodeMedResponseRow,
          PrefetchHooks Function()
        > {
  $$EpisodeMedResponseRowsTableTableManager(
    _$AppDatabase db,
    $EpisodeMedResponseRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodeMedResponseRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EpisodeMedResponseRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EpisodeMedResponseRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String> medicationName = const Value.absent(),
                Value<String> dose = const Value.absent(),
                Value<String> verdict = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeMedResponseRowsCompanion(
                id: id,
                episodeId: episodeId,
                medicationName: medicationName,
                dose: dose,
                verdict: verdict,
                notes: notes,
                recordedAt: recordedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> episodeId = const Value.absent(),
                required String medicationName,
                Value<String> dose = const Value.absent(),
                required String verdict,
                Value<String> notes = const Value.absent(),
                required DateTime recordedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => EpisodeMedResponseRowsCompanion.insert(
                id: id,
                episodeId: episodeId,
                medicationName: medicationName,
                dose: dose,
                verdict: verdict,
                notes: notes,
                recordedAt: recordedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EpisodeMedResponseRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodeMedResponseRowsTable,
      EpisodeMedResponseRow,
      $$EpisodeMedResponseRowsTableFilterComposer,
      $$EpisodeMedResponseRowsTableOrderingComposer,
      $$EpisodeMedResponseRowsTableAnnotationComposer,
      $$EpisodeMedResponseRowsTableCreateCompanionBuilder,
      $$EpisodeMedResponseRowsTableUpdateCompanionBuilder,
      (
        EpisodeMedResponseRow,
        BaseReferences<
          _$AppDatabase,
          $EpisodeMedResponseRowsTable,
          EpisodeMedResponseRow
        >,
      ),
      EpisodeMedResponseRow,
      PrefetchHooks Function()
    >;
typedef $$EpisodeFlagOverrideRowsTableCreateCompanionBuilder =
    EpisodeFlagOverrideRowsCompanion Function({
      required String id,
      required String recordKind,
      required String recordId,
      Value<String?> episodeId,
      Value<bool> detached,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$EpisodeFlagOverrideRowsTableUpdateCompanionBuilder =
    EpisodeFlagOverrideRowsCompanion Function({
      Value<String> id,
      Value<String> recordKind,
      Value<String> recordId,
      Value<String?> episodeId,
      Value<bool> detached,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$EpisodeFlagOverrideRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodeFlagOverrideRowsTable> {
  $$EpisodeFlagOverrideRowsTableFilterComposer({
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

  ColumnFilters<String> get recordKind => $composableBuilder(
    column: $table.recordKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get detached => $composableBuilder(
    column: $table.detached,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EpisodeFlagOverrideRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodeFlagOverrideRowsTable> {
  $$EpisodeFlagOverrideRowsTableOrderingComposer({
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

  ColumnOrderings<String> get recordKind => $composableBuilder(
    column: $table.recordKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get detached => $composableBuilder(
    column: $table.detached,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EpisodeFlagOverrideRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodeFlagOverrideRowsTable> {
  $$EpisodeFlagOverrideRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recordKind => $composableBuilder(
    column: $table.recordKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get episodeId =>
      $composableBuilder(column: $table.episodeId, builder: (column) => column);

  GeneratedColumn<bool> get detached =>
      $composableBuilder(column: $table.detached, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EpisodeFlagOverrideRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodeFlagOverrideRowsTable,
          EpisodeFlagOverrideRow,
          $$EpisodeFlagOverrideRowsTableFilterComposer,
          $$EpisodeFlagOverrideRowsTableOrderingComposer,
          $$EpisodeFlagOverrideRowsTableAnnotationComposer,
          $$EpisodeFlagOverrideRowsTableCreateCompanionBuilder,
          $$EpisodeFlagOverrideRowsTableUpdateCompanionBuilder,
          (
            EpisodeFlagOverrideRow,
            BaseReferences<
              _$AppDatabase,
              $EpisodeFlagOverrideRowsTable,
              EpisodeFlagOverrideRow
            >,
          ),
          EpisodeFlagOverrideRow,
          PrefetchHooks Function()
        > {
  $$EpisodeFlagOverrideRowsTableTableManager(
    _$AppDatabase db,
    $EpisodeFlagOverrideRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodeFlagOverrideRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EpisodeFlagOverrideRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EpisodeFlagOverrideRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recordKind = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<bool> detached = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeFlagOverrideRowsCompanion(
                id: id,
                recordKind: recordKind,
                recordId: recordId,
                episodeId: episodeId,
                detached: detached,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recordKind,
                required String recordId,
                Value<String?> episodeId = const Value.absent(),
                Value<bool> detached = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EpisodeFlagOverrideRowsCompanion.insert(
                id: id,
                recordKind: recordKind,
                recordId: recordId,
                episodeId: episodeId,
                detached: detached,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EpisodeFlagOverrideRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodeFlagOverrideRowsTable,
      EpisodeFlagOverrideRow,
      $$EpisodeFlagOverrideRowsTableFilterComposer,
      $$EpisodeFlagOverrideRowsTableOrderingComposer,
      $$EpisodeFlagOverrideRowsTableAnnotationComposer,
      $$EpisodeFlagOverrideRowsTableCreateCompanionBuilder,
      $$EpisodeFlagOverrideRowsTableUpdateCompanionBuilder,
      (
        EpisodeFlagOverrideRow,
        BaseReferences<
          _$AppDatabase,
          $EpisodeFlagOverrideRowsTable,
          EpisodeFlagOverrideRow
        >,
      ),
      EpisodeFlagOverrideRow,
      PrefetchHooks Function()
    >;
typedef $$DocumentRecordRowsTableCreateCompanionBuilder =
    DocumentRecordRowsCompanion Function({
      required String id,
      required String kind,
      required String title,
      required String sourceName,
      required String fileName,
      required int byteSize,
      required DateTime importedAt,
      Value<DateTime?> documentDate,
      Value<String> extractedText,
      Value<int?> heartRateBpm,
      Value<String?> rhythm,
      Value<int?> prIntervalMs,
      Value<int?> qrsDurationMs,
      Value<int?> qtcIntervalMs,
      Value<int?> axisDegrees,
      Value<String?> interpretation,
      Value<int> rowid,
    });
typedef $$DocumentRecordRowsTableUpdateCompanionBuilder =
    DocumentRecordRowsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> title,
      Value<String> sourceName,
      Value<String> fileName,
      Value<int> byteSize,
      Value<DateTime> importedAt,
      Value<DateTime?> documentDate,
      Value<String> extractedText,
      Value<int?> heartRateBpm,
      Value<String?> rhythm,
      Value<int?> prIntervalMs,
      Value<int?> qrsDurationMs,
      Value<int?> qtcIntervalMs,
      Value<int?> axisDegrees,
      Value<String?> interpretation,
      Value<int> rowid,
    });

class $$DocumentRecordRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentRecordRowsTable> {
  $$DocumentRecordRowsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rhythm => $composableBuilder(
    column: $table.rhythm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prIntervalMs => $composableBuilder(
    column: $table.prIntervalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qrsDurationMs => $composableBuilder(
    column: $table.qrsDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtcIntervalMs => $composableBuilder(
    column: $table.qtcIntervalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get axisDegrees => $composableBuilder(
    column: $table.axisDegrees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interpretation => $composableBuilder(
    column: $table.interpretation,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DocumentRecordRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentRecordRowsTable> {
  $$DocumentRecordRowsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rhythm => $composableBuilder(
    column: $table.rhythm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prIntervalMs => $composableBuilder(
    column: $table.prIntervalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qrsDurationMs => $composableBuilder(
    column: $table.qrsDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtcIntervalMs => $composableBuilder(
    column: $table.qtcIntervalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get axisDegrees => $composableBuilder(
    column: $table.axisDegrees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interpretation => $composableBuilder(
    column: $table.interpretation,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentRecordRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentRecordRowsTable> {
  $$DocumentRecordRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get documentDate => $composableBuilder(
    column: $table.documentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rhythm =>
      $composableBuilder(column: $table.rhythm, builder: (column) => column);

  GeneratedColumn<int> get prIntervalMs => $composableBuilder(
    column: $table.prIntervalMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get qrsDurationMs => $composableBuilder(
    column: $table.qrsDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get qtcIntervalMs => $composableBuilder(
    column: $table.qtcIntervalMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get axisDegrees => $composableBuilder(
    column: $table.axisDegrees,
    builder: (column) => column,
  );

  GeneratedColumn<String> get interpretation => $composableBuilder(
    column: $table.interpretation,
    builder: (column) => column,
  );
}

class $$DocumentRecordRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentRecordRowsTable,
          DocumentRecordRow,
          $$DocumentRecordRowsTableFilterComposer,
          $$DocumentRecordRowsTableOrderingComposer,
          $$DocumentRecordRowsTableAnnotationComposer,
          $$DocumentRecordRowsTableCreateCompanionBuilder,
          $$DocumentRecordRowsTableUpdateCompanionBuilder,
          (
            DocumentRecordRow,
            BaseReferences<
              _$AppDatabase,
              $DocumentRecordRowsTable,
              DocumentRecordRow
            >,
          ),
          DocumentRecordRow,
          PrefetchHooks Function()
        > {
  $$DocumentRecordRowsTableTableManager(
    _$AppDatabase db,
    $DocumentRecordRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentRecordRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentRecordRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentRecordRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<DateTime?> documentDate = const Value.absent(),
                Value<String> extractedText = const Value.absent(),
                Value<int?> heartRateBpm = const Value.absent(),
                Value<String?> rhythm = const Value.absent(),
                Value<int?> prIntervalMs = const Value.absent(),
                Value<int?> qrsDurationMs = const Value.absent(),
                Value<int?> qtcIntervalMs = const Value.absent(),
                Value<int?> axisDegrees = const Value.absent(),
                Value<String?> interpretation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentRecordRowsCompanion(
                id: id,
                kind: kind,
                title: title,
                sourceName: sourceName,
                fileName: fileName,
                byteSize: byteSize,
                importedAt: importedAt,
                documentDate: documentDate,
                extractedText: extractedText,
                heartRateBpm: heartRateBpm,
                rhythm: rhythm,
                prIntervalMs: prIntervalMs,
                qrsDurationMs: qrsDurationMs,
                qtcIntervalMs: qtcIntervalMs,
                axisDegrees: axisDegrees,
                interpretation: interpretation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String title,
                required String sourceName,
                required String fileName,
                required int byteSize,
                required DateTime importedAt,
                Value<DateTime?> documentDate = const Value.absent(),
                Value<String> extractedText = const Value.absent(),
                Value<int?> heartRateBpm = const Value.absent(),
                Value<String?> rhythm = const Value.absent(),
                Value<int?> prIntervalMs = const Value.absent(),
                Value<int?> qrsDurationMs = const Value.absent(),
                Value<int?> qtcIntervalMs = const Value.absent(),
                Value<int?> axisDegrees = const Value.absent(),
                Value<String?> interpretation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentRecordRowsCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                sourceName: sourceName,
                fileName: fileName,
                byteSize: byteSize,
                importedAt: importedAt,
                documentDate: documentDate,
                extractedText: extractedText,
                heartRateBpm: heartRateBpm,
                rhythm: rhythm,
                prIntervalMs: prIntervalMs,
                qrsDurationMs: qrsDurationMs,
                qtcIntervalMs: qtcIntervalMs,
                axisDegrees: axisDegrees,
                interpretation: interpretation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DocumentRecordRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentRecordRowsTable,
      DocumentRecordRow,
      $$DocumentRecordRowsTableFilterComposer,
      $$DocumentRecordRowsTableOrderingComposer,
      $$DocumentRecordRowsTableAnnotationComposer,
      $$DocumentRecordRowsTableCreateCompanionBuilder,
      $$DocumentRecordRowsTableUpdateCompanionBuilder,
      (
        DocumentRecordRow,
        BaseReferences<
          _$AppDatabase,
          $DocumentRecordRowsTable,
          DocumentRecordRow
        >,
      ),
      DocumentRecordRow,
      PrefetchHooks Function()
    >;
typedef $$PainLogsTableCreateCompanionBuilder =
    PainLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required int level,
      Value<String> corrections,
      Value<int> rowid,
    });
typedef $$PainLogsTableUpdateCompanionBuilder =
    PainLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<int> level,
      Value<String> corrections,
      Value<int> rowid,
    });

class $$PainLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PainLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PainLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PainLogsTable> {
  $$PainLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );
}

class $$PainLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PainLogsTable,
          PainLog,
          $$PainLogsTableFilterComposer,
          $$PainLogsTableOrderingComposer,
          $$PainLogsTableAnnotationComposer,
          $$PainLogsTableCreateCompanionBuilder,
          $$PainLogsTableUpdateCompanionBuilder,
          (PainLog, BaseReferences<_$AppDatabase, $PainLogsTable, PainLog>),
          PainLog,
          PrefetchHooks Function()
        > {
  $$PainLogsTableTableManager(_$AppDatabase db, $PainLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PainLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PainLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PainLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PainLogsCompanion(
                id: id,
                timestamp: timestamp,
                level: level,
                corrections: corrections,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required int level,
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PainLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                level: level,
                corrections: corrections,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PainLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PainLogsTable,
      PainLog,
      $$PainLogsTableFilterComposer,
      $$PainLogsTableOrderingComposer,
      $$PainLogsTableAnnotationComposer,
      $$PainLogsTableCreateCompanionBuilder,
      $$PainLogsTableUpdateCompanionBuilder,
      (PainLog, BaseReferences<_$AppDatabase, $PainLogsTable, PainLog>),
      PainLog,
      PrefetchHooks Function()
    >;
typedef $$BristolLogsTableCreateCompanionBuilder =
    BristolLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required int type,
      Value<String?> color,
      Value<String> corrections,
      Value<int> rowid,
    });
typedef $$BristolLogsTableUpdateCompanionBuilder =
    BristolLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<int> type,
      Value<String?> color,
      Value<String> corrections,
      Value<int> rowid,
    });

class $$BristolLogsTableFilterComposer
    extends Composer<_$AppDatabase, $BristolLogsTable> {
  $$BristolLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BristolLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $BristolLogsTable> {
  $$BristolLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BristolLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BristolLogsTable> {
  $$BristolLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );
}

class $$BristolLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BristolLogsTable,
          BristolLog,
          $$BristolLogsTableFilterComposer,
          $$BristolLogsTableOrderingComposer,
          $$BristolLogsTableAnnotationComposer,
          $$BristolLogsTableCreateCompanionBuilder,
          $$BristolLogsTableUpdateCompanionBuilder,
          (
            BristolLog,
            BaseReferences<_$AppDatabase, $BristolLogsTable, BristolLog>,
          ),
          BristolLog,
          PrefetchHooks Function()
        > {
  $$BristolLogsTableTableManager(_$AppDatabase db, $BristolLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BristolLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BristolLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BristolLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BristolLogsCompanion(
                id: id,
                timestamp: timestamp,
                type: type,
                color: color,
                corrections: corrections,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required int type,
                Value<String?> color = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BristolLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                type: type,
                color: color,
                corrections: corrections,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BristolLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BristolLogsTable,
      BristolLog,
      $$BristolLogsTableFilterComposer,
      $$BristolLogsTableOrderingComposer,
      $$BristolLogsTableAnnotationComposer,
      $$BristolLogsTableCreateCompanionBuilder,
      $$BristolLogsTableUpdateCompanionBuilder,
      (
        BristolLog,
        BaseReferences<_$AppDatabase, $BristolLogsTable, BristolLog>,
      ),
      BristolLog,
      PrefetchHooks Function()
    >;
typedef $$AppointmentRowsTableCreateCompanionBuilder =
    AppointmentRowsCompanion Function({
      required String id,
      Value<String> title,
      Value<String> providerName,
      required DateTime startsAt,
      Value<String> location,
      Value<String> notes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AppointmentRowsTableUpdateCompanionBuilder =
    AppointmentRowsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> providerName,
      Value<DateTime> startsAt,
      Value<String> location,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AppointmentRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppointmentRowsTable> {
  $$AppointmentRowsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppointmentRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppointmentRowsTable> {
  $$AppointmentRowsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppointmentRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppointmentRowsTable> {
  $$AppointmentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AppointmentRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppointmentRowsTable,
          AppointmentRow,
          $$AppointmentRowsTableFilterComposer,
          $$AppointmentRowsTableOrderingComposer,
          $$AppointmentRowsTableAnnotationComposer,
          $$AppointmentRowsTableCreateCompanionBuilder,
          $$AppointmentRowsTableUpdateCompanionBuilder,
          (
            AppointmentRow,
            BaseReferences<
              _$AppDatabase,
              $AppointmentRowsTable,
              AppointmentRow
            >,
          ),
          AppointmentRow,
          PrefetchHooks Function()
        > {
  $$AppointmentRowsTableTableManager(
    _$AppDatabase db,
    $AppointmentRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> providerName = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentRowsCompanion(
                id: id,
                title: title,
                providerName: providerName,
                startsAt: startsAt,
                location: location,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> title = const Value.absent(),
                Value<String> providerName = const Value.absent(),
                required DateTime startsAt,
                Value<String> location = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AppointmentRowsCompanion.insert(
                id: id,
                title: title,
                providerName: providerName,
                startsAt: startsAt,
                location: location,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppointmentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppointmentRowsTable,
      AppointmentRow,
      $$AppointmentRowsTableFilterComposer,
      $$AppointmentRowsTableOrderingComposer,
      $$AppointmentRowsTableAnnotationComposer,
      $$AppointmentRowsTableCreateCompanionBuilder,
      $$AppointmentRowsTableUpdateCompanionBuilder,
      (
        AppointmentRow,
        BaseReferences<_$AppDatabase, $AppointmentRowsTable, AppointmentRow>,
      ),
      AppointmentRow,
      PrefetchHooks Function()
    >;
typedef $$SleepLogsTableCreateCompanionBuilder =
    SleepLogsCompanion Function({
      required String id,
      required DateTime startedAt,
      required DateTime endedAt,
      Value<int> quality,
      Value<String> notes,
      Value<String> corrections,
      Value<int> rowid,
    });
typedef $$SleepLogsTableUpdateCompanionBuilder =
    SleepLogsCompanion Function({
      Value<String> id,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<int> quality,
      Value<String> notes,
      Value<String> corrections,
      Value<int> rowid,
    });

class $$SleepLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SleepLogsTable> {
  $$SleepLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SleepLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepLogsTable> {
  $$SleepLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SleepLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepLogsTable> {
  $$SleepLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get corrections => $composableBuilder(
    column: $table.corrections,
    builder: (column) => column,
  );
}

class $$SleepLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepLogsTable,
          SleepLog,
          $$SleepLogsTableFilterComposer,
          $$SleepLogsTableOrderingComposer,
          $$SleepLogsTableAnnotationComposer,
          $$SleepLogsTableCreateCompanionBuilder,
          $$SleepLogsTableUpdateCompanionBuilder,
          (SleepLog, BaseReferences<_$AppDatabase, $SleepLogsTable, SleepLog>),
          SleepLog,
          PrefetchHooks Function()
        > {
  $$SleepLogsTableTableManager(_$AppDatabase db, $SleepLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<int> quality = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepLogsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                quality: quality,
                notes: notes,
                corrections: corrections,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                required DateTime endedAt,
                Value<int> quality = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> corrections = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepLogsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                quality: quality,
                notes: notes,
                corrections: corrections,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SleepLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepLogsTable,
      SleepLog,
      $$SleepLogsTableFilterComposer,
      $$SleepLogsTableOrderingComposer,
      $$SleepLogsTableAnnotationComposer,
      $$SleepLogsTableCreateCompanionBuilder,
      $$SleepLogsTableUpdateCompanionBuilder,
      (SleepLog, BaseReferences<_$AppDatabase, $SleepLogsTable, SleepLog>),
      SleepLog,
      PrefetchHooks Function()
    >;
typedef $$CustomTrackerRowsTableCreateCompanionBuilder =
    CustomTrackerRowsCompanion Function({
      required String id,
      required String name,
      Value<String> unit,
      Value<double> maxValue,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CustomTrackerRowsTableUpdateCompanionBuilder =
    CustomTrackerRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> unit,
      Value<double> maxValue,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CustomTrackerRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomTrackerRowsTable> {
  $$CustomTrackerRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomTrackerRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomTrackerRowsTable> {
  $$CustomTrackerRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomTrackerRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomTrackerRowsTable> {
  $$CustomTrackerRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get maxValue =>
      $composableBuilder(column: $table.maxValue, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomTrackerRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomTrackerRowsTable,
          CustomTrackerRow,
          $$CustomTrackerRowsTableFilterComposer,
          $$CustomTrackerRowsTableOrderingComposer,
          $$CustomTrackerRowsTableAnnotationComposer,
          $$CustomTrackerRowsTableCreateCompanionBuilder,
          $$CustomTrackerRowsTableUpdateCompanionBuilder,
          (
            CustomTrackerRow,
            BaseReferences<
              _$AppDatabase,
              $CustomTrackerRowsTable,
              CustomTrackerRow
            >,
          ),
          CustomTrackerRow,
          PrefetchHooks Function()
        > {
  $$CustomTrackerRowsTableTableManager(
    _$AppDatabase db,
    $CustomTrackerRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomTrackerRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomTrackerRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomTrackerRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> maxValue = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomTrackerRowsCompanion(
                id: id,
                name: name,
                unit: unit,
                maxValue: maxValue,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> unit = const Value.absent(),
                Value<double> maxValue = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomTrackerRowsCompanion.insert(
                id: id,
                name: name,
                unit: unit,
                maxValue: maxValue,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomTrackerRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomTrackerRowsTable,
      CustomTrackerRow,
      $$CustomTrackerRowsTableFilterComposer,
      $$CustomTrackerRowsTableOrderingComposer,
      $$CustomTrackerRowsTableAnnotationComposer,
      $$CustomTrackerRowsTableCreateCompanionBuilder,
      $$CustomTrackerRowsTableUpdateCompanionBuilder,
      (
        CustomTrackerRow,
        BaseReferences<
          _$AppDatabase,
          $CustomTrackerRowsTable,
          CustomTrackerRow
        >,
      ),
      CustomTrackerRow,
      PrefetchHooks Function()
    >;
typedef $$CustomTrackerLogsTableCreateCompanionBuilder =
    CustomTrackerLogsCompanion Function({
      required String id,
      required String trackerId,
      Value<String> trackerName,
      required DateTime timestamp,
      required double value,
      Value<String> notes,
      Value<int> rowid,
    });
typedef $$CustomTrackerLogsTableUpdateCompanionBuilder =
    CustomTrackerLogsCompanion Function({
      Value<String> id,
      Value<String> trackerId,
      Value<String> trackerName,
      Value<DateTime> timestamp,
      Value<double> value,
      Value<String> notes,
      Value<int> rowid,
    });

class $$CustomTrackerLogsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomTrackerLogsTable> {
  $$CustomTrackerLogsTableFilterComposer({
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

  ColumnFilters<String> get trackerId => $composableBuilder(
    column: $table.trackerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackerName => $composableBuilder(
    column: $table.trackerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomTrackerLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomTrackerLogsTable> {
  $$CustomTrackerLogsTableOrderingComposer({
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

  ColumnOrderings<String> get trackerId => $composableBuilder(
    column: $table.trackerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackerName => $composableBuilder(
    column: $table.trackerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomTrackerLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomTrackerLogsTable> {
  $$CustomTrackerLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackerId =>
      $composableBuilder(column: $table.trackerId, builder: (column) => column);

  GeneratedColumn<String> get trackerName => $composableBuilder(
    column: $table.trackerName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CustomTrackerLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomTrackerLogsTable,
          CustomTrackerLog,
          $$CustomTrackerLogsTableFilterComposer,
          $$CustomTrackerLogsTableOrderingComposer,
          $$CustomTrackerLogsTableAnnotationComposer,
          $$CustomTrackerLogsTableCreateCompanionBuilder,
          $$CustomTrackerLogsTableUpdateCompanionBuilder,
          (
            CustomTrackerLog,
            BaseReferences<
              _$AppDatabase,
              $CustomTrackerLogsTable,
              CustomTrackerLog
            >,
          ),
          CustomTrackerLog,
          PrefetchHooks Function()
        > {
  $$CustomTrackerLogsTableTableManager(
    _$AppDatabase db,
    $CustomTrackerLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomTrackerLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomTrackerLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomTrackerLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trackerId = const Value.absent(),
                Value<String> trackerName = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomTrackerLogsCompanion(
                id: id,
                trackerId: trackerId,
                trackerName: trackerName,
                timestamp: timestamp,
                value: value,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trackerId,
                Value<String> trackerName = const Value.absent(),
                required DateTime timestamp,
                required double value,
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomTrackerLogsCompanion.insert(
                id: id,
                trackerId: trackerId,
                trackerName: trackerName,
                timestamp: timestamp,
                value: value,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomTrackerLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomTrackerLogsTable,
      CustomTrackerLog,
      $$CustomTrackerLogsTableFilterComposer,
      $$CustomTrackerLogsTableOrderingComposer,
      $$CustomTrackerLogsTableAnnotationComposer,
      $$CustomTrackerLogsTableCreateCompanionBuilder,
      $$CustomTrackerLogsTableUpdateCompanionBuilder,
      (
        CustomTrackerLog,
        BaseReferences<
          _$AppDatabase,
          $CustomTrackerLogsTable,
          CustomTrackerLog
        >,
      ),
      CustomTrackerLog,
      PrefetchHooks Function()
    >;
typedef $$EnergyLogsTableCreateCompanionBuilder =
    EnergyLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      required String activity,
      required double spoons,
      Value<String> notes,
      Value<int> rowid,
    });
typedef $$EnergyLogsTableUpdateCompanionBuilder =
    EnergyLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> activity,
      Value<double> spoons,
      Value<String> notes,
      Value<int> rowid,
    });

class $$EnergyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $EnergyLogsTable> {
  $$EnergyLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get spoons => $composableBuilder(
    column: $table.spoons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EnergyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $EnergyLogsTable> {
  $$EnergyLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get spoons => $composableBuilder(
    column: $table.spoons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EnergyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EnergyLogsTable> {
  $$EnergyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<double> get spoons =>
      $composableBuilder(column: $table.spoons, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$EnergyLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnergyLogsTable,
          EnergyLog,
          $$EnergyLogsTableFilterComposer,
          $$EnergyLogsTableOrderingComposer,
          $$EnergyLogsTableAnnotationComposer,
          $$EnergyLogsTableCreateCompanionBuilder,
          $$EnergyLogsTableUpdateCompanionBuilder,
          (
            EnergyLog,
            BaseReferences<_$AppDatabase, $EnergyLogsTable, EnergyLog>,
          ),
          EnergyLog,
          PrefetchHooks Function()
        > {
  $$EnergyLogsTableTableManager(_$AppDatabase db, $EnergyLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnergyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnergyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnergyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> activity = const Value.absent(),
                Value<double> spoons = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnergyLogsCompanion(
                id: id,
                timestamp: timestamp,
                activity: activity,
                spoons: spoons,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String activity,
                required double spoons,
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnergyLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                activity: activity,
                spoons: spoons,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EnergyLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnergyLogsTable,
      EnergyLog,
      $$EnergyLogsTableFilterComposer,
      $$EnergyLogsTableOrderingComposer,
      $$EnergyLogsTableAnnotationComposer,
      $$EnergyLogsTableCreateCompanionBuilder,
      $$EnergyLogsTableUpdateCompanionBuilder,
      (EnergyLog, BaseReferences<_$AppDatabase, $EnergyLogsTable, EnergyLog>),
      EnergyLog,
      PrefetchHooks Function()
    >;
typedef $$WeatherLogsTableCreateCompanionBuilder =
    WeatherLogsCompanion Function({
      required String id,
      required DateTime timestamp,
      Value<double?> temperatureC,
      Value<double?> pressureHpa,
      Value<double?> humidityPct,
      Value<String> condition,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$WeatherLogsTableUpdateCompanionBuilder =
    WeatherLogsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<double?> temperatureC,
      Value<double?> pressureHpa,
      Value<double?> humidityPct,
      Value<String> condition,
      Value<String> source,
      Value<int> rowid,
    });

class $$WeatherLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WeatherLogsTable> {
  $$WeatherLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get humidityPct => $composableBuilder(
    column: $table.humidityPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeatherLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeatherLogsTable> {
  $$WeatherLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get humidityPct => $composableBuilder(
    column: $table.humidityPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeatherLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeatherLogsTable> {
  $$WeatherLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get humidityPct => $composableBuilder(
    column: $table.humidityPct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$WeatherLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeatherLogsTable,
          WeatherLog,
          $$WeatherLogsTableFilterComposer,
          $$WeatherLogsTableOrderingComposer,
          $$WeatherLogsTableAnnotationComposer,
          $$WeatherLogsTableCreateCompanionBuilder,
          $$WeatherLogsTableUpdateCompanionBuilder,
          (
            WeatherLog,
            BaseReferences<_$AppDatabase, $WeatherLogsTable, WeatherLog>,
          ),
          WeatherLog,
          PrefetchHooks Function()
        > {
  $$WeatherLogsTableTableManager(_$AppDatabase db, $WeatherLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeatherLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeatherLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeatherLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<double?> pressureHpa = const Value.absent(),
                Value<double?> humidityPct = const Value.absent(),
                Value<String> condition = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeatherLogsCompanion(
                id: id,
                timestamp: timestamp,
                temperatureC: temperatureC,
                pressureHpa: pressureHpa,
                humidityPct: humidityPct,
                condition: condition,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                Value<double?> temperatureC = const Value.absent(),
                Value<double?> pressureHpa = const Value.absent(),
                Value<double?> humidityPct = const Value.absent(),
                Value<String> condition = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeatherLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                temperatureC: temperatureC,
                pressureHpa: pressureHpa,
                humidityPct: humidityPct,
                condition: condition,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeatherLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeatherLogsTable,
      WeatherLog,
      $$WeatherLogsTableFilterComposer,
      $$WeatherLogsTableOrderingComposer,
      $$WeatherLogsTableAnnotationComposer,
      $$WeatherLogsTableCreateCompanionBuilder,
      $$WeatherLogsTableUpdateCompanionBuilder,
      (
        WeatherLog,
        BaseReferences<_$AppDatabase, $WeatherLogsTable, WeatherLog>,
      ),
      WeatherLog,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SymptomLogsTableTableManager get symptomLogs =>
      $$SymptomLogsTableTableManager(_db, _db.symptomLogs);
  $$MealLogsTableTableManager get mealLogs =>
      $$MealLogsTableTableManager(_db, _db.mealLogs);
  $$MedicationLogsTableTableManager get medicationLogs =>
      $$MedicationLogsTableTableManager(_db, _db.medicationLogs);
  $$AllergyProfileRowsTableTableManager get allergyProfileRows =>
      $$AllergyProfileRowsTableTableManager(_db, _db.allergyProfileRows);
  $$ProductCacheRowsTableTableManager get productCacheRows =>
      $$ProductCacheRowsTableTableManager(_db, _db.productCacheRows);
  $$FavoriteRowsTableTableManager get favoriteRows =>
      $$FavoriteRowsTableTableManager(_db, _db.favoriteRows);
  $$VitalLogsTableTableManager get vitalLogs =>
      $$VitalLogsTableTableManager(_db, _db.vitalLogs);
  $$WatchedTriggerRowsTableTableManager get watchedTriggerRows =>
      $$WatchedTriggerRowsTableTableManager(_db, _db.watchedTriggerRows);
  $$PantryItemRowsTableTableManager get pantryItemRows =>
      $$PantryItemRowsTableTableManager(_db, _db.pantryItemRows);
  $$AppSettingsRowsTableTableManager get appSettingsRows =>
      $$AppSettingsRowsTableTableManager(_db, _db.appSettingsRows);
  $$MedicationScheduleRowsTableTableManager get medicationScheduleRows =>
      $$MedicationScheduleRowsTableTableManager(
        _db,
        _db.medicationScheduleRows,
      );
  $$RecipeRowsTableTableManager get recipeRows =>
      $$RecipeRowsTableTableManager(_db, _db.recipeRows);
  $$TrustedProductRowsTableTableManager get trustedProductRows =>
      $$TrustedProductRowsTableTableManager(_db, _db.trustedProductRows);
  $$CareTeamRowsTableTableManager get careTeamRows =>
      $$CareTeamRowsTableTableManager(_db, _db.careTeamRows);
  $$PhotoRowsTableTableManager get photoRows =>
      $$PhotoRowsTableTableManager(_db, _db.photoRows);
  $$NetworkCallRowsTableTableManager get networkCallRows =>
      $$NetworkCallRowsTableTableManager(_db, _db.networkCallRows);
  $$FlareEpisodeRowsTableTableManager get flareEpisodeRows =>
      $$FlareEpisodeRowsTableTableManager(_db, _db.flareEpisodeRows);
  $$EpisodeMedResponseRowsTableTableManager get episodeMedResponseRows =>
      $$EpisodeMedResponseRowsTableTableManager(
        _db,
        _db.episodeMedResponseRows,
      );
  $$EpisodeFlagOverrideRowsTableTableManager get episodeFlagOverrideRows =>
      $$EpisodeFlagOverrideRowsTableTableManager(
        _db,
        _db.episodeFlagOverrideRows,
      );
  $$DocumentRecordRowsTableTableManager get documentRecordRows =>
      $$DocumentRecordRowsTableTableManager(_db, _db.documentRecordRows);
  $$PainLogsTableTableManager get painLogs =>
      $$PainLogsTableTableManager(_db, _db.painLogs);
  $$BristolLogsTableTableManager get bristolLogs =>
      $$BristolLogsTableTableManager(_db, _db.bristolLogs);
  $$AppointmentRowsTableTableManager get appointmentRows =>
      $$AppointmentRowsTableTableManager(_db, _db.appointmentRows);
  $$SleepLogsTableTableManager get sleepLogs =>
      $$SleepLogsTableTableManager(_db, _db.sleepLogs);
  $$CustomTrackerRowsTableTableManager get customTrackerRows =>
      $$CustomTrackerRowsTableTableManager(_db, _db.customTrackerRows);
  $$CustomTrackerLogsTableTableManager get customTrackerLogs =>
      $$CustomTrackerLogsTableTableManager(_db, _db.customTrackerLogs);
  $$EnergyLogsTableTableManager get energyLogs =>
      $$EnergyLogsTableTableManager(_db, _db.energyLogs);
  $$WeatherLogsTableTableManager get weatherLogs =>
      $$WeatherLogsTableTableManager(_db, _db.weatherLogs);
}
