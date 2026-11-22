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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    symptom,
    severity,
    notes,
    photoId,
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
  const SymptomLog({
    required this.id,
    required this.timestamp,
    required this.symptom,
    required this.severity,
    required this.notes,
    this.photoId,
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
    };
  }

  SymptomLog copyWith({
    String? id,
    DateTime? timestamp,
    String? symptom,
    int? severity,
    String? notes,
    Value<String?> photoId = const Value.absent(),
  }) => SymptomLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    symptom: symptom ?? this.symptom,
    severity: severity ?? this.severity,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
  );
  SymptomLog copyWithCompanion(SymptomLogsCompanion data) {
    return SymptomLog(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      symptom: data.symptom.present ? data.symptom.value : this.symptom,
      severity: data.severity.present ? data.severity.value : this.severity,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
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
          ..write('photoId: $photoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestamp, symptom, severity, notes, photoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SymptomLog &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.symptom == this.symptom &&
          other.severity == this.severity &&
          other.notes == this.notes &&
          other.photoId == this.photoId);
}

class SymptomLogsCompanion extends UpdateCompanion<SymptomLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> symptom;
  final Value<int> severity;
  final Value<String> notes;
  final Value<String?> photoId;
  final Value<int> rowid;
  const SymptomLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.symptom = const Value.absent(),
    this.severity = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SymptomLogsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String symptom,
    required int severity,
    this.notes = const Value.absent(),
    this.photoId = const Value.absent(),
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
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (symptom != null) 'symptom': symptom,
      if (severity != null) 'severity': severity,
      if (notes != null) 'notes': notes,
      if (photoId != null) 'photo_id': photoId,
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
    Value<int>? rowid,
  }) {
    return SymptomLogsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      symptom: symptom ?? this.symptom,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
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
  const MealLog({
    required this.id,
    required this.timestamp,
    required this.mealType,
    required this.foods,
    required this.glutenFree,
    required this.ateOut,
    required this.notes,
    this.photoId,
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
  }) => MealLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    mealType: mealType ?? this.mealType,
    foods: foods ?? this.foods,
    glutenFree: glutenFree ?? this.glutenFree,
    ateOut: ateOut ?? this.ateOut,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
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
          ..write('photoId: $photoId')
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
          other.photoId == this.photoId);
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    name,
    dose,
    notes,
    status,
    photoId,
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
  const MedicationLog({
    required this.id,
    required this.timestamp,
    required this.name,
    required this.dose,
    required this.notes,
    required this.status,
    this.photoId,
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
  }) => MedicationLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    name: name ?? this.name,
    dose: dose ?? this.dose,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    photoId: photoId.present ? photoId.value : this.photoId,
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
          ..write('photoId: $photoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestamp, name, dose, notes, status, photoId);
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
          other.photoId == this.photoId);
}

class MedicationLogsCompanion extends UpdateCompanion<MedicationLog> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> name;
  final Value<String> dose;
  final Value<String> notes;
  final Value<String> status;
  final Value<String?> photoId;
  final Value<int> rowid;
  const MedicationLogsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.name = const Value.absent(),
    this.dose = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.photoId = const Value.absent(),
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
  const VitalLog({
    required this.id,
    required this.timestamp,
    required this.position,
    this.heartRate,
    this.systolic,
    this.diastolic,
    required this.notes,
    this.photoId,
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
  }) => VitalLog(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    position: position ?? this.position,
    heartRate: heartRate.present ? heartRate.value : this.heartRate,
    systolic: systolic.present ? systolic.value : this.systolic,
    diastolic: diastolic.present ? diastolic.value : this.diastolic,
    notes: notes ?? this.notes,
    photoId: photoId.present ? photoId.value : this.photoId,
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
          ..write('photoId: $photoId')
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
          other.photoId == this.photoId);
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

  /// Call kind: 'barcode_lookup' (the Open Food Facts product call).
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
    idxSymptomLogsTimestamp,
    idxMealLogsTimestamp,
    idxMedicationLogsTimestamp,
    idxVitalLogsTimestamp,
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
                Value<int> rowid = const Value.absent(),
              }) => SymptomLogsCompanion(
                id: id,
                timestamp: timestamp,
                symptom: symptom,
                severity: severity,
                notes: notes,
                photoId: photoId,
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
                Value<int> rowid = const Value.absent(),
              }) => SymptomLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                symptom: symptom,
                severity: severity,
                notes: notes,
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
                Value<int> rowid = const Value.absent(),
              }) => MedicationLogsCompanion(
                id: id,
                timestamp: timestamp,
                name: name,
                dose: dose,
                notes: notes,
                status: status,
                photoId: photoId,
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
                Value<int> rowid = const Value.absent(),
              }) => MedicationLogsCompanion.insert(
                id: id,
                timestamp: timestamp,
                name: name,
                dose: dose,
                notes: notes,
                status: status,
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
}
