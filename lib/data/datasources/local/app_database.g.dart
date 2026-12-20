// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkoutRowsTable extends WorkoutRows
    with TableInfo<$WorkoutRowsTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinutesMeta = const VerificationMeta(
    'startMinutes',
  );
  @override
  late final GeneratedColumn<int> startMinutes = GeneratedColumn<int>(
    'start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WorkoutType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WorkoutType>($WorkoutRowsTable.$convertertype);
  static const VerificationMeta _favouriteMeta = const VerificationMeta(
    'favourite',
  );
  @override
  late final GeneratedColumn<bool> favourite = GeneratedColumn<bool>(
    'favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  late final GeneratedColumnWithTypeConverter<List<WorkoutExercise>, String>
  exercises = GeneratedColumn<String>(
    'exercises',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<WorkoutExercise>>($WorkoutRowsTable.$converterexercises);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    date,
    startMinutes,
    minutes,
    type,
    favourite,
    createdAt,
    exercises,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('start_minutes')) {
      context.handle(
        _startMinutesMeta,
        startMinutes.isAcceptableOrUnknown(
          data['start_minutes']!,
          _startMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinutesMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('favourite')) {
      context.handle(
        _favouriteMeta,
        favourite.isAcceptableOrUnknown(data['favourite']!, _favouriteMeta),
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
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      startMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minutes'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      type: $WorkoutRowsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      favourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favourite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      exercises: $WorkoutRowsTable.$converterexercises.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercises'],
        )!,
      ),
    );
  }

  @override
  $WorkoutRowsTable createAlias(String alias) {
    return $WorkoutRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WorkoutType, String, String> $convertertype =
      const EnumNameConverter<WorkoutType>(WorkoutType.values);
  static TypeConverter<List<WorkoutExercise>, String> $converterexercises =
      const ExercisesConverter();
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final String id;
  final String title;

  /// The calendar day of the workout (local midnight).
  final DateTime date;
  final int startMinutes;
  final int minutes;
  final WorkoutType type;
  final bool favourite;

  /// Lists are ordered by this, newest first.
  final DateTime createdAt;

  /// Exercises and their sets, stored as JSON text in one column.
  final List<WorkoutExercise> exercises;
  const WorkoutRow({
    required this.id,
    required this.title,
    required this.date,
    required this.startMinutes,
    required this.minutes,
    required this.type,
    required this.favourite,
    required this.createdAt,
    required this.exercises,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    map['start_minutes'] = Variable<int>(startMinutes);
    map['minutes'] = Variable<int>(minutes);
    {
      map['type'] = Variable<String>(
        $WorkoutRowsTable.$convertertype.toSql(type),
      );
    }
    map['favourite'] = Variable<bool>(favourite);
    map['created_at'] = Variable<DateTime>(createdAt);
    {
      map['exercises'] = Variable<String>(
        $WorkoutRowsTable.$converterexercises.toSql(exercises),
      );
    }
    return map;
  }

  WorkoutRowsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutRowsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      startMinutes: Value(startMinutes),
      minutes: Value(minutes),
      type: Value(type),
      favourite: Value(favourite),
      createdAt: Value(createdAt),
      exercises: Value(exercises),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      startMinutes: serializer.fromJson<int>(json['startMinutes']),
      minutes: serializer.fromJson<int>(json['minutes']),
      type: $WorkoutRowsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      favourite: serializer.fromJson<bool>(json['favourite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      exercises: serializer.fromJson<List<WorkoutExercise>>(json['exercises']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'startMinutes': serializer.toJson<int>(startMinutes),
      'minutes': serializer.toJson<int>(minutes),
      'type': serializer.toJson<String>(
        $WorkoutRowsTable.$convertertype.toJson(type),
      ),
      'favourite': serializer.toJson<bool>(favourite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'exercises': serializer.toJson<List<WorkoutExercise>>(exercises),
    };
  }

  WorkoutRow copyWith({
    String? id,
    String? title,
    DateTime? date,
    int? startMinutes,
    int? minutes,
    WorkoutType? type,
    bool? favourite,
    DateTime? createdAt,
    List<WorkoutExercise>? exercises,
  }) => WorkoutRow(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    startMinutes: startMinutes ?? this.startMinutes,
    minutes: minutes ?? this.minutes,
    type: type ?? this.type,
    favourite: favourite ?? this.favourite,
    createdAt: createdAt ?? this.createdAt,
    exercises: exercises ?? this.exercises,
  );
  WorkoutRow copyWithCompanion(WorkoutRowsCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      startMinutes: data.startMinutes.present
          ? data.startMinutes.value
          : this.startMinutes,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      type: data.type.present ? data.type.value : this.type,
      favourite: data.favourite.present ? data.favourite.value : this.favourite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      exercises: data.exercises.present ? data.exercises.value : this.exercises,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('minutes: $minutes, ')
          ..write('type: $type, ')
          ..write('favourite: $favourite, ')
          ..write('createdAt: $createdAt, ')
          ..write('exercises: $exercises')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    startMinutes,
    minutes,
    type,
    favourite,
    createdAt,
    exercises,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.startMinutes == this.startMinutes &&
          other.minutes == this.minutes &&
          other.type == this.type &&
          other.favourite == this.favourite &&
          other.createdAt == this.createdAt &&
          other.exercises == this.exercises);
}

class WorkoutRowsCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<int> startMinutes;
  final Value<int> minutes;
  final Value<WorkoutType> type;
  final Value<bool> favourite;
  final Value<DateTime> createdAt;
  final Value<List<WorkoutExercise>> exercises;
  final Value<int> rowid;
  const WorkoutRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.startMinutes = const Value.absent(),
    this.minutes = const Value.absent(),
    this.type = const Value.absent(),
    this.favourite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.exercises = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutRowsCompanion.insert({
    required String id,
    required String title,
    required DateTime date,
    required int startMinutes,
    required int minutes,
    required WorkoutType type,
    this.favourite = const Value.absent(),
    required DateTime createdAt,
    required List<WorkoutExercise> exercises,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       date = Value(date),
       startMinutes = Value(startMinutes),
       minutes = Value(minutes),
       type = Value(type),
       createdAt = Value(createdAt),
       exercises = Value(exercises);
  static Insertable<WorkoutRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<int>? startMinutes,
    Expression<int>? minutes,
    Expression<String>? type,
    Expression<bool>? favourite,
    Expression<DateTime>? createdAt,
    Expression<String>? exercises,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (startMinutes != null) 'start_minutes': startMinutes,
      if (minutes != null) 'minutes': minutes,
      if (type != null) 'type': type,
      if (favourite != null) 'favourite': favourite,
      if (createdAt != null) 'created_at': createdAt,
      if (exercises != null) 'exercises': exercises,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? date,
    Value<int>? startMinutes,
    Value<int>? minutes,
    Value<WorkoutType>? type,
    Value<bool>? favourite,
    Value<DateTime>? createdAt,
    Value<List<WorkoutExercise>>? exercises,
    Value<int>? rowid,
  }) {
    return WorkoutRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      startMinutes: startMinutes ?? this.startMinutes,
      minutes: minutes ?? this.minutes,
      type: type ?? this.type,
      favourite: favourite ?? this.favourite,
      createdAt: createdAt ?? this.createdAt,
      exercises: exercises ?? this.exercises,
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
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (startMinutes.present) {
      map['start_minutes'] = Variable<int>(startMinutes.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $WorkoutRowsTable.$convertertype.toSql(type.value),
      );
    }
    if (favourite.present) {
      map['favourite'] = Variable<bool>(favourite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (exercises.present) {
      map['exercises'] = Variable<String>(
        $WorkoutRowsTable.$converterexercises.toSql(exercises.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('minutes: $minutes, ')
          ..write('type: $type, ')
          ..write('favourite: $favourite, ')
          ..write('createdAt: $createdAt, ')
          ..write('exercises: $exercises, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitRowsTable extends HabitRows
    with TableInfo<$HabitRowsTable, HabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitRowsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Set<int>, String> weekdays =
      GeneratedColumn<String>(
        'weekdays',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<int>>($HabitRowsTable.$converterweekdays);
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<DateTime> since = GeneratedColumn<DateTime>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    weekdays,
    since,
    archived,
    reminderMinutes,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitRow> instance, {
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
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weekdays: $HabitRowsTable.$converterweekdays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}weekdays'],
        )!,
      ),
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}since'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $HabitRowsTable createAlias(String alias) {
    return $HabitRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<int>, String> $converterweekdays =
      const WeekdaysConverter();
}

class HabitRow extends DataClass implements Insertable<HabitRow> {
  final String id;
  final String name;

  /// Weekdays as text, for example "1,3,5" (1 = Monday).
  final Set<int> weekdays;
  final DateTime since;
  final bool archived;
  final int? reminderMinutes;

  /// List order, smallest first. A new habit gets the smallest number.
  /// Added in schema version 2.
  final int position;
  const HabitRow({
    required this.id,
    required this.name,
    required this.weekdays,
    required this.since,
    required this.archived,
    this.reminderMinutes,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['weekdays'] = Variable<String>(
        $HabitRowsTable.$converterweekdays.toSql(weekdays),
      );
    }
    map['since'] = Variable<DateTime>(since);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  HabitRowsCompanion toCompanion(bool nullToAbsent) {
    return HabitRowsCompanion(
      id: Value(id),
      name: Value(name),
      weekdays: Value(weekdays),
      since: Value(since),
      archived: Value(archived),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      position: Value(position),
    );
  }

  factory HabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      weekdays: serializer.fromJson<Set<int>>(json['weekdays']),
      since: serializer.fromJson<DateTime>(json['since']),
      archived: serializer.fromJson<bool>(json['archived']),
      reminderMinutes: serializer.fromJson<int?>(json['reminderMinutes']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'weekdays': serializer.toJson<Set<int>>(weekdays),
      'since': serializer.toJson<DateTime>(since),
      'archived': serializer.toJson<bool>(archived),
      'reminderMinutes': serializer.toJson<int?>(reminderMinutes),
      'position': serializer.toJson<int>(position),
    };
  }

  HabitRow copyWith({
    String? id,
    String? name,
    Set<int>? weekdays,
    DateTime? since,
    bool? archived,
    Value<int?> reminderMinutes = const Value.absent(),
    int? position,
  }) => HabitRow(
    id: id ?? this.id,
    name: name ?? this.name,
    weekdays: weekdays ?? this.weekdays,
    since: since ?? this.since,
    archived: archived ?? this.archived,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
    position: position ?? this.position,
  );
  HabitRow copyWithCompanion(HabitRowsCompanion data) {
    return HabitRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      since: data.since.present ? data.since.value : this.since,
      archived: data.archived.present ? data.archived.value : this.archived,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weekdays: $weekdays, ')
          ..write('since: $since, ')
          ..write('archived: $archived, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    weekdays,
    since,
    archived,
    reminderMinutes,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.weekdays == this.weekdays &&
          other.since == this.since &&
          other.archived == this.archived &&
          other.reminderMinutes == this.reminderMinutes &&
          other.position == this.position);
}

class HabitRowsCompanion extends UpdateCompanion<HabitRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<Set<int>> weekdays;
  final Value<DateTime> since;
  final Value<bool> archived;
  final Value<int?> reminderMinutes;
  final Value<int> position;
  final Value<int> rowid;
  const HabitRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.since = const Value.absent(),
    this.archived = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitRowsCompanion.insert({
    required String id,
    required String name,
    required Set<int> weekdays,
    required DateTime since,
    this.archived = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       weekdays = Value(weekdays),
       since = Value(since);
  static Insertable<HabitRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? weekdays,
    Expression<DateTime>? since,
    Expression<bool>? archived,
    Expression<int>? reminderMinutes,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (weekdays != null) 'weekdays': weekdays,
      if (since != null) 'since': since,
      if (archived != null) 'archived': archived,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<Set<int>>? weekdays,
    Value<DateTime>? since,
    Value<bool>? archived,
    Value<int?>? reminderMinutes,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return HabitRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      weekdays: weekdays ?? this.weekdays,
      since: since ?? this.since,
      archived: archived ?? this.archived,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      position: position ?? this.position,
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
    if (weekdays.present) {
      map['weekdays'] = Variable<String>(
        $HabitRowsTable.$converterweekdays.toSql(weekdays.value),
      );
    }
    if (since.present) {
      map['since'] = Variable<DateTime>(since.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weekdays: $weekdays, ')
          ..write('since: $since, ')
          ..write('archived: $archived, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitCompletionRowsTable extends HabitCompletionRows
    with TableInfo<$HabitCompletionRowsTable, HabitCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitCompletionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_completion_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, day};
  @override
  HabitCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitCompletionRow(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $HabitCompletionRowsTable createAlias(String alias) {
    return $HabitCompletionRowsTable(attachedDatabase, alias);
  }
}

class HabitCompletionRow extends DataClass
    implements Insertable<HabitCompletionRow> {
  final String habitId;
  final DateTime day;
  const HabitCompletionRow({required this.habitId, required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<String>(habitId);
    map['day'] = Variable<DateTime>(day);
    return map;
  }

  HabitCompletionRowsCompanion toCompanion(bool nullToAbsent) {
    return HabitCompletionRowsCompanion(
      habitId: Value(habitId),
      day: Value(day),
    );
  }

  factory HabitCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitCompletionRow(
      habitId: serializer.fromJson<String>(json['habitId']),
      day: serializer.fromJson<DateTime>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<String>(habitId),
      'day': serializer.toJson<DateTime>(day),
    };
  }

  HabitCompletionRow copyWith({String? habitId, DateTime? day}) =>
      HabitCompletionRow(
        habitId: habitId ?? this.habitId,
        day: day ?? this.day,
      );
  HabitCompletionRow copyWithCompanion(HabitCompletionRowsCompanion data) {
    return HabitCompletionRow(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletionRow(')
          ..write('habitId: $habitId, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitCompletionRow &&
          other.habitId == this.habitId &&
          other.day == this.day);
}

class HabitCompletionRowsCompanion extends UpdateCompanion<HabitCompletionRow> {
  final Value<String> habitId;
  final Value<DateTime> day;
  final Value<int> rowid;
  const HabitCompletionRowsCompanion({
    this.habitId = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitCompletionRowsCompanion.insert({
    required String habitId,
    required DateTime day,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       day = Value(day);
  static Insertable<HabitCompletionRow> custom({
    Expression<String>? habitId,
    Expression<DateTime>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitCompletionRowsCompanion copyWith({
    Value<String>? habitId,
    Value<DateTime>? day,
    Value<int>? rowid,
  }) {
    return HabitCompletionRowsCompanion(
      habitId: habitId ?? this.habitId,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletionRowsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsRowsTable extends SettingsRows
    with TableInfo<$SettingsRowsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepGoalMeta = const VerificationMeta(
    'stepGoal',
  );
  @override
  late final GeneratedColumn<int> stepGoal = GeneratedColumn<int>(
    'step_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeklyWorkoutTargetMeta =
      const VerificationMeta('weeklyWorkoutTarget');
  @override
  late final GeneratedColumn<int> weeklyWorkoutTarget = GeneratedColumn<int>(
    'weekly_workout_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyReminderMeta = const VerificationMeta(
    'dailyReminder',
  );
  @override
  late final GeneratedColumn<bool> dailyReminder = GeneratedColumn<bool>(
    'daily_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("daily_reminder" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackingMeta = const VerificationMeta(
    'tracking',
  );
  @override
  late final GeneratedColumn<bool> tracking = GeneratedColumn<bool>(
    'tracking',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tracking" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeMode, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThemeMode>($SettingsRowsTable.$convertertheme);
  static const VerificationMeta _hasSampleStepsMeta = const VerificationMeta(
    'hasSampleSteps',
  );
  @override
  late final GeneratedColumn<bool> hasSampleSteps = GeneratedColumn<bool>(
    'has_sample_steps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_sample_steps" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    email,
    stepGoal,
    weeklyWorkoutTarget,
    dailyReminder,
    reminderMinutes,
    tracking,
    theme,
    hasSampleSteps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('step_goal')) {
      context.handle(
        _stepGoalMeta,
        stepGoal.isAcceptableOrUnknown(data['step_goal']!, _stepGoalMeta),
      );
    } else if (isInserting) {
      context.missing(_stepGoalMeta);
    }
    if (data.containsKey('weekly_workout_target')) {
      context.handle(
        _weeklyWorkoutTargetMeta,
        weeklyWorkoutTarget.isAcceptableOrUnknown(
          data['weekly_workout_target']!,
          _weeklyWorkoutTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyWorkoutTargetMeta);
    }
    if (data.containsKey('daily_reminder')) {
      context.handle(
        _dailyReminderMeta,
        dailyReminder.isAcceptableOrUnknown(
          data['daily_reminder']!,
          _dailyReminderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyReminderMeta);
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderMinutesMeta);
    }
    if (data.containsKey('tracking')) {
      context.handle(
        _trackingMeta,
        tracking.isAcceptableOrUnknown(data['tracking']!, _trackingMeta),
      );
    } else if (isInserting) {
      context.missing(_trackingMeta);
    }
    if (data.containsKey('has_sample_steps')) {
      context.handle(
        _hasSampleStepsMeta,
        hasSampleSteps.isAcceptableOrUnknown(
          data['has_sample_steps']!,
          _hasSampleStepsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hasSampleStepsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      stepGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_goal'],
      )!,
      weeklyWorkoutTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_workout_target'],
      )!,
      dailyReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}daily_reminder'],
      )!,
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      )!,
      tracking: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tracking'],
      )!,
      theme: $SettingsRowsTable.$convertertheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        )!,
      ),
      hasSampleSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_sample_steps'],
      )!,
    );
  }

  @override
  $SettingsRowsTable createAlias(String alias) {
    return $SettingsRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThemeMode, String, String> $convertertheme =
      const EnumNameConverter<ThemeMode>(ThemeMode.values);
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final String name;
  final String email;
  final int stepGoal;
  final int weeklyWorkoutTarget;
  final bool dailyReminder;
  final int reminderMinutes;
  final bool tracking;
  final ThemeMode theme;
  final bool hasSampleSteps;
  const SettingsRow({
    required this.id,
    required this.name,
    required this.email,
    required this.stepGoal,
    required this.weeklyWorkoutTarget,
    required this.dailyReminder,
    required this.reminderMinutes,
    required this.tracking,
    required this.theme,
    required this.hasSampleSteps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['step_goal'] = Variable<int>(stepGoal);
    map['weekly_workout_target'] = Variable<int>(weeklyWorkoutTarget);
    map['daily_reminder'] = Variable<bool>(dailyReminder);
    map['reminder_minutes'] = Variable<int>(reminderMinutes);
    map['tracking'] = Variable<bool>(tracking);
    {
      map['theme'] = Variable<String>(
        $SettingsRowsTable.$convertertheme.toSql(theme),
      );
    }
    map['has_sample_steps'] = Variable<bool>(hasSampleSteps);
    return map;
  }

  SettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingsRowsCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      stepGoal: Value(stepGoal),
      weeklyWorkoutTarget: Value(weeklyWorkoutTarget),
      dailyReminder: Value(dailyReminder),
      reminderMinutes: Value(reminderMinutes),
      tracking: Value(tracking),
      theme: Value(theme),
      hasSampleSteps: Value(hasSampleSteps),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      stepGoal: serializer.fromJson<int>(json['stepGoal']),
      weeklyWorkoutTarget: serializer.fromJson<int>(
        json['weeklyWorkoutTarget'],
      ),
      dailyReminder: serializer.fromJson<bool>(json['dailyReminder']),
      reminderMinutes: serializer.fromJson<int>(json['reminderMinutes']),
      tracking: serializer.fromJson<bool>(json['tracking']),
      theme: $SettingsRowsTable.$convertertheme.fromJson(
        serializer.fromJson<String>(json['theme']),
      ),
      hasSampleSteps: serializer.fromJson<bool>(json['hasSampleSteps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'stepGoal': serializer.toJson<int>(stepGoal),
      'weeklyWorkoutTarget': serializer.toJson<int>(weeklyWorkoutTarget),
      'dailyReminder': serializer.toJson<bool>(dailyReminder),
      'reminderMinutes': serializer.toJson<int>(reminderMinutes),
      'tracking': serializer.toJson<bool>(tracking),
      'theme': serializer.toJson<String>(
        $SettingsRowsTable.$convertertheme.toJson(theme),
      ),
      'hasSampleSteps': serializer.toJson<bool>(hasSampleSteps),
    };
  }

  SettingsRow copyWith({
    int? id,
    String? name,
    String? email,
    int? stepGoal,
    int? weeklyWorkoutTarget,
    bool? dailyReminder,
    int? reminderMinutes,
    bool? tracking,
    ThemeMode? theme,
    bool? hasSampleSteps,
  }) => SettingsRow(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    stepGoal: stepGoal ?? this.stepGoal,
    weeklyWorkoutTarget: weeklyWorkoutTarget ?? this.weeklyWorkoutTarget,
    dailyReminder: dailyReminder ?? this.dailyReminder,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    tracking: tracking ?? this.tracking,
    theme: theme ?? this.theme,
    hasSampleSteps: hasSampleSteps ?? this.hasSampleSteps,
  );
  SettingsRow copyWithCompanion(SettingsRowsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      stepGoal: data.stepGoal.present ? data.stepGoal.value : this.stepGoal,
      weeklyWorkoutTarget: data.weeklyWorkoutTarget.present
          ? data.weeklyWorkoutTarget.value
          : this.weeklyWorkoutTarget,
      dailyReminder: data.dailyReminder.present
          ? data.dailyReminder.value
          : this.dailyReminder,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      tracking: data.tracking.present ? data.tracking.value : this.tracking,
      theme: data.theme.present ? data.theme.value : this.theme,
      hasSampleSteps: data.hasSampleSteps.present
          ? data.hasSampleSteps.value
          : this.hasSampleSteps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('weeklyWorkoutTarget: $weeklyWorkoutTarget, ')
          ..write('dailyReminder: $dailyReminder, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('tracking: $tracking, ')
          ..write('theme: $theme, ')
          ..write('hasSampleSteps: $hasSampleSteps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    stepGoal,
    weeklyWorkoutTarget,
    dailyReminder,
    reminderMinutes,
    tracking,
    theme,
    hasSampleSteps,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.stepGoal == this.stepGoal &&
          other.weeklyWorkoutTarget == this.weeklyWorkoutTarget &&
          other.dailyReminder == this.dailyReminder &&
          other.reminderMinutes == this.reminderMinutes &&
          other.tracking == this.tracking &&
          other.theme == this.theme &&
          other.hasSampleSteps == this.hasSampleSteps);
}

class SettingsRowsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> email;
  final Value<int> stepGoal;
  final Value<int> weeklyWorkoutTarget;
  final Value<bool> dailyReminder;
  final Value<int> reminderMinutes;
  final Value<bool> tracking;
  final Value<ThemeMode> theme;
  final Value<bool> hasSampleSteps;
  const SettingsRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.weeklyWorkoutTarget = const Value.absent(),
    this.dailyReminder = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.tracking = const Value.absent(),
    this.theme = const Value.absent(),
    this.hasSampleSteps = const Value.absent(),
  });
  SettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String email,
    required int stepGoal,
    required int weeklyWorkoutTarget,
    required bool dailyReminder,
    required int reminderMinutes,
    required bool tracking,
    required ThemeMode theme,
    required bool hasSampleSteps,
  }) : name = Value(name),
       email = Value(email),
       stepGoal = Value(stepGoal),
       weeklyWorkoutTarget = Value(weeklyWorkoutTarget),
       dailyReminder = Value(dailyReminder),
       reminderMinutes = Value(reminderMinutes),
       tracking = Value(tracking),
       theme = Value(theme),
       hasSampleSteps = Value(hasSampleSteps);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<int>? stepGoal,
    Expression<int>? weeklyWorkoutTarget,
    Expression<bool>? dailyReminder,
    Expression<int>? reminderMinutes,
    Expression<bool>? tracking,
    Expression<String>? theme,
    Expression<bool>? hasSampleSteps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (stepGoal != null) 'step_goal': stepGoal,
      if (weeklyWorkoutTarget != null)
        'weekly_workout_target': weeklyWorkoutTarget,
      if (dailyReminder != null) 'daily_reminder': dailyReminder,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (tracking != null) 'tracking': tracking,
      if (theme != null) 'theme': theme,
      if (hasSampleSteps != null) 'has_sample_steps': hasSampleSteps,
    });
  }

  SettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? email,
    Value<int>? stepGoal,
    Value<int>? weeklyWorkoutTarget,
    Value<bool>? dailyReminder,
    Value<int>? reminderMinutes,
    Value<bool>? tracking,
    Value<ThemeMode>? theme,
    Value<bool>? hasSampleSteps,
  }) {
    return SettingsRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      stepGoal: stepGoal ?? this.stepGoal,
      weeklyWorkoutTarget: weeklyWorkoutTarget ?? this.weeklyWorkoutTarget,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      tracking: tracking ?? this.tracking,
      theme: theme ?? this.theme,
      hasSampleSteps: hasSampleSteps ?? this.hasSampleSteps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (stepGoal.present) {
      map['step_goal'] = Variable<int>(stepGoal.value);
    }
    if (weeklyWorkoutTarget.present) {
      map['weekly_workout_target'] = Variable<int>(weeklyWorkoutTarget.value);
    }
    if (dailyReminder.present) {
      map['daily_reminder'] = Variable<bool>(dailyReminder.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (tracking.present) {
      map['tracking'] = Variable<bool>(tracking.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $SettingsRowsTable.$convertertheme.toSql(theme.value),
      );
    }
    if (hasSampleSteps.present) {
      map['has_sample_steps'] = Variable<bool>(hasSampleSteps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('weeklyWorkoutTarget: $weeklyWorkoutTarget, ')
          ..write('dailyReminder: $dailyReminder, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('tracking: $tracking, ')
          ..write('theme: $theme, ')
          ..write('hasSampleSteps: $hasSampleSteps')
          ..write(')'))
        .toString();
  }
}

class $CachedExerciseRowsTable extends CachedExerciseRows
    with TableInfo<$CachedExerciseRowsTable, CachedExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedExerciseRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, json, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_exercise_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $CachedExerciseRowsTable createAlias(String alias) {
    return $CachedExerciseRowsTable(attachedDatabase, alias);
  }
}

class CachedExerciseRow extends DataClass
    implements Insertable<CachedExerciseRow> {
  final String id;

  /// The record as the Freezed model wrote it (WgerExerciseInfo.toJson).
  final String json;
  final DateTime savedAt;
  const CachedExerciseRow({
    required this.id,
    required this.json,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  CachedExerciseRowsCompanion toCompanion(bool nullToAbsent) {
    return CachedExerciseRowsCompanion(
      id: Value(id),
      json: Value(json),
      savedAt: Value(savedAt),
    );
  }

  factory CachedExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  CachedExerciseRow copyWith({String? id, String? json, DateTime? savedAt}) =>
      CachedExerciseRow(
        id: id ?? this.id,
        json: json ?? this.json,
        savedAt: savedAt ?? this.savedAt,
      );
  CachedExerciseRow copyWithCompanion(CachedExerciseRowsCompanion data) {
    return CachedExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedExerciseRow(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedExerciseRow &&
          other.id == this.id &&
          other.json == this.json &&
          other.savedAt == this.savedAt);
}

class CachedExerciseRowsCompanion extends UpdateCompanion<CachedExerciseRow> {
  final Value<String> id;
  final Value<String> json;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const CachedExerciseRowsCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedExerciseRowsCompanion.insert({
    required String id,
    required String json,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       json = Value(json),
       savedAt = Value(savedAt);
  static Insertable<CachedExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? json,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedExerciseRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? json,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return CachedExerciseRowsCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedExerciseRowsCompanion(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityRowsTable extends ActivityRows
    with TableInfo<$ActivityRowsTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ActivityType>($ActivityRowsTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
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
  static const VerificationMeta _movingSecondsMeta = const VerificationMeta(
    'movingSeconds',
  );
  @override
  late final GeneratedColumn<int> movingSeconds = GeneratedColumn<int>(
    'moving_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<TrackPoint>, String> route =
      GeneratedColumn<String>(
        'route',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<TrackPoint>>($ActivityRowsTable.$converterroute);
  static const VerificationMeta _averageHeartRateMeta = const VerificationMeta(
    'averageHeartRate',
  );
  @override
  late final GeneratedColumn<int> averageHeartRate = GeneratedColumn<int>(
    'average_heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxHeartRateMeta = const VerificationMeta(
    'maxHeartRate',
  );
  @override
  late final GeneratedColumn<int> maxHeartRate = GeneratedColumn<int>(
    'max_heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    type,
    title,
    startedAt,
    movingSeconds,
    distanceMeters,
    route,
    averageHeartRate,
    maxHeartRate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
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
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('moving_seconds')) {
      context.handle(
        _movingSecondsMeta,
        movingSeconds.isAcceptableOrUnknown(
          data['moving_seconds']!,
          _movingSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movingSecondsMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('average_heart_rate')) {
      context.handle(
        _averageHeartRateMeta,
        averageHeartRate.isAcceptableOrUnknown(
          data['average_heart_rate']!,
          _averageHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('max_heart_rate')) {
      context.handle(
        _maxHeartRateMeta,
        maxHeartRate.isAcceptableOrUnknown(
          data['max_heart_rate']!,
          _maxHeartRateMeta,
        ),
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
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $ActivityRowsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      movingSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_seconds'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      route: $ActivityRowsTable.$converterroute.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}route'],
        )!,
      ),
      averageHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_heart_rate'],
      ),
      maxHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_heart_rate'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivityRowsTable createAlias(String alias) {
    return $ActivityRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ActivityType, String, String> $convertertype =
      const EnumNameConverter<ActivityType>(ActivityType.values);
  static TypeConverter<List<TrackPoint>, String> $converterroute =
      const RouteConverter();
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final String id;
  final ActivityType type;
  final String title;
  final DateTime startedAt;
  final int movingSeconds;
  final double distanceMeters;

  /// The route as JSON: [[lat, lng, epoch milliseconds, accuracy], ...].
  final List<TrackPoint> route;
  final int? averageHeartRate;
  final int? maxHeartRate;
  final DateTime createdAt;
  const ActivityRow({
    required this.id,
    required this.type,
    required this.title,
    required this.startedAt,
    required this.movingSeconds,
    required this.distanceMeters,
    required this.route,
    this.averageHeartRate,
    this.maxHeartRate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['type'] = Variable<String>(
        $ActivityRowsTable.$convertertype.toSql(type),
      );
    }
    map['title'] = Variable<String>(title);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['moving_seconds'] = Variable<int>(movingSeconds);
    map['distance_meters'] = Variable<double>(distanceMeters);
    {
      map['route'] = Variable<String>(
        $ActivityRowsTable.$converterroute.toSql(route),
      );
    }
    if (!nullToAbsent || averageHeartRate != null) {
      map['average_heart_rate'] = Variable<int>(averageHeartRate);
    }
    if (!nullToAbsent || maxHeartRate != null) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ActivityRowsCompanion toCompanion(bool nullToAbsent) {
    return ActivityRowsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      startedAt: Value(startedAt),
      movingSeconds: Value(movingSeconds),
      distanceMeters: Value(distanceMeters),
      route: Value(route),
      averageHeartRate: averageHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(averageHeartRate),
      maxHeartRate: maxHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(maxHeartRate),
      createdAt: Value(createdAt),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<String>(json['id']),
      type: $ActivityRowsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String>(json['title']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      movingSeconds: serializer.fromJson<int>(json['movingSeconds']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      route: serializer.fromJson<List<TrackPoint>>(json['route']),
      averageHeartRate: serializer.fromJson<int?>(json['averageHeartRate']),
      maxHeartRate: serializer.fromJson<int?>(json['maxHeartRate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(
        $ActivityRowsTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String>(title),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'movingSeconds': serializer.toJson<int>(movingSeconds),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'route': serializer.toJson<List<TrackPoint>>(route),
      'averageHeartRate': serializer.toJson<int?>(averageHeartRate),
      'maxHeartRate': serializer.toJson<int?>(maxHeartRate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ActivityRow copyWith({
    String? id,
    ActivityType? type,
    String? title,
    DateTime? startedAt,
    int? movingSeconds,
    double? distanceMeters,
    List<TrackPoint>? route,
    Value<int?> averageHeartRate = const Value.absent(),
    Value<int?> maxHeartRate = const Value.absent(),
    DateTime? createdAt,
  }) => ActivityRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    startedAt: startedAt ?? this.startedAt,
    movingSeconds: movingSeconds ?? this.movingSeconds,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    route: route ?? this.route,
    averageHeartRate: averageHeartRate.present
        ? averageHeartRate.value
        : this.averageHeartRate,
    maxHeartRate: maxHeartRate.present ? maxHeartRate.value : this.maxHeartRate,
    createdAt: createdAt ?? this.createdAt,
  );
  ActivityRow copyWithCompanion(ActivityRowsCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      movingSeconds: data.movingSeconds.present
          ? data.movingSeconds.value
          : this.movingSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      route: data.route.present ? data.route.value : this.route,
      averageHeartRate: data.averageHeartRate.present
          ? data.averageHeartRate.value
          : this.averageHeartRate,
      maxHeartRate: data.maxHeartRate.present
          ? data.maxHeartRate.value
          : this.maxHeartRate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('movingSeconds: $movingSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('route: $route, ')
          ..write('averageHeartRate: $averageHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    startedAt,
    movingSeconds,
    distanceMeters,
    route,
    averageHeartRate,
    maxHeartRate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.movingSeconds == this.movingSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.route == this.route &&
          other.averageHeartRate == this.averageHeartRate &&
          other.maxHeartRate == this.maxHeartRate &&
          other.createdAt == this.createdAt);
}

class ActivityRowsCompanion extends UpdateCompanion<ActivityRow> {
  final Value<String> id;
  final Value<ActivityType> type;
  final Value<String> title;
  final Value<DateTime> startedAt;
  final Value<int> movingSeconds;
  final Value<double> distanceMeters;
  final Value<List<TrackPoint>> route;
  final Value<int?> averageHeartRate;
  final Value<int?> maxHeartRate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ActivityRowsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.movingSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.route = const Value.absent(),
    this.averageHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityRowsCompanion.insert({
    required String id,
    required ActivityType type,
    required String title,
    required DateTime startedAt,
    required int movingSeconds,
    required double distanceMeters,
    required List<TrackPoint> route,
    this.averageHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       startedAt = Value(startedAt),
       movingSeconds = Value(movingSeconds),
       distanceMeters = Value(distanceMeters),
       route = Value(route),
       createdAt = Value(createdAt);
  static Insertable<ActivityRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<DateTime>? startedAt,
    Expression<int>? movingSeconds,
    Expression<double>? distanceMeters,
    Expression<String>? route,
    Expression<int>? averageHeartRate,
    Expression<int>? maxHeartRate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (movingSeconds != null) 'moving_seconds': movingSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (route != null) 'route': route,
      if (averageHeartRate != null) 'average_heart_rate': averageHeartRate,
      if (maxHeartRate != null) 'max_heart_rate': maxHeartRate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityRowsCompanion copyWith({
    Value<String>? id,
    Value<ActivityType>? type,
    Value<String>? title,
    Value<DateTime>? startedAt,
    Value<int>? movingSeconds,
    Value<double>? distanceMeters,
    Value<List<TrackPoint>>? route,
    Value<int?>? averageHeartRate,
    Value<int?>? maxHeartRate,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ActivityRowsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      movingSeconds: movingSeconds ?? this.movingSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      route: route ?? this.route,
      averageHeartRate: averageHeartRate ?? this.averageHeartRate,
      maxHeartRate: maxHeartRate ?? this.maxHeartRate,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $ActivityRowsTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (movingSeconds.present) {
      map['moving_seconds'] = Variable<int>(movingSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(
        $ActivityRowsTable.$converterroute.toSql(route.value),
      );
    }
    if (averageHeartRate.present) {
      map['average_heart_rate'] = Variable<int>(averageHeartRate.value);
    }
    if (maxHeartRate.present) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate.value);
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
    return (StringBuffer('ActivityRowsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('movingSeconds: $movingSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('route: $route, ')
          ..write('averageHeartRate: $averageHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VitalRowsTable extends VitalRows
    with TableInfo<$VitalRowsTable, VitalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VitalRowsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<VitalKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VitalKind>($VitalRowsTable.$converterkind);
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<DateTime> measuredAt = GeneratedColumn<DateTime>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<VitalSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('watch'),
      ).withConverter<VitalSource>($VitalRowsTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    measuredAt,
    value,
    diastolic,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vital_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<VitalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('diastolic')) {
      context.handle(
        _diastolicMeta,
        diastolic.isAcceptableOrUnknown(data['diastolic']!, _diastolicMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VitalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VitalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $VitalRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}measured_at'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      diastolic: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diastolic'],
      ),
      source: $VitalRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
    );
  }

  @override
  $VitalRowsTable createAlias(String alias) {
    return $VitalRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<VitalKind, String, String> $converterkind =
      const EnumNameConverter<VitalKind>(VitalKind.values);
  static JsonTypeConverter2<VitalSource, String, String> $convertersource =
      const EnumNameConverter<VitalSource>(VitalSource.values);
}

class VitalRow extends DataClass implements Insertable<VitalRow> {
  final int id;
  final VitalKind kind;
  final DateTime measuredAt;

  /// Beats per minute, or the systolic (upper) pressure.
  final int value;
  final int? diastolic;

  /// The watch or the phone camera. Added in schema version 6.
  final VitalSource source;
  const VitalRow({
    required this.id,
    required this.kind,
    required this.measuredAt,
    required this.value,
    this.diastolic,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $VitalRowsTable.$converterkind.toSql(kind),
      );
    }
    map['measured_at'] = Variable<DateTime>(measuredAt);
    map['value'] = Variable<int>(value);
    if (!nullToAbsent || diastolic != null) {
      map['diastolic'] = Variable<int>(diastolic);
    }
    {
      map['source'] = Variable<String>(
        $VitalRowsTable.$convertersource.toSql(source),
      );
    }
    return map;
  }

  VitalRowsCompanion toCompanion(bool nullToAbsent) {
    return VitalRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      measuredAt: Value(measuredAt),
      value: Value(value),
      diastolic: diastolic == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolic),
      source: Value(source),
    );
  }

  factory VitalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VitalRow(
      id: serializer.fromJson<int>(json['id']),
      kind: $VitalRowsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      measuredAt: serializer.fromJson<DateTime>(json['measuredAt']),
      value: serializer.fromJson<int>(json['value']),
      diastolic: serializer.fromJson<int?>(json['diastolic']),
      source: $VitalRowsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $VitalRowsTable.$converterkind.toJson(kind),
      ),
      'measuredAt': serializer.toJson<DateTime>(measuredAt),
      'value': serializer.toJson<int>(value),
      'diastolic': serializer.toJson<int?>(diastolic),
      'source': serializer.toJson<String>(
        $VitalRowsTable.$convertersource.toJson(source),
      ),
    };
  }

  VitalRow copyWith({
    int? id,
    VitalKind? kind,
    DateTime? measuredAt,
    int? value,
    Value<int?> diastolic = const Value.absent(),
    VitalSource? source,
  }) => VitalRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    measuredAt: measuredAt ?? this.measuredAt,
    value: value ?? this.value,
    diastolic: diastolic.present ? diastolic.value : this.diastolic,
    source: source ?? this.source,
  );
  VitalRow copyWithCompanion(VitalRowsCompanion data) {
    return VitalRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      value: data.value.present ? data.value.value : this.value,
      diastolic: data.diastolic.present ? data.diastolic.value : this.diastolic,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VitalRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('value: $value, ')
          ..write('diastolic: $diastolic, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, measuredAt, value, diastolic, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VitalRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.measuredAt == this.measuredAt &&
          other.value == this.value &&
          other.diastolic == this.diastolic &&
          other.source == this.source);
}

class VitalRowsCompanion extends UpdateCompanion<VitalRow> {
  final Value<int> id;
  final Value<VitalKind> kind;
  final Value<DateTime> measuredAt;
  final Value<int> value;
  final Value<int?> diastolic;
  final Value<VitalSource> source;
  const VitalRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.value = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.source = const Value.absent(),
  });
  VitalRowsCompanion.insert({
    this.id = const Value.absent(),
    required VitalKind kind,
    required DateTime measuredAt,
    required int value,
    this.diastolic = const Value.absent(),
    this.source = const Value.absent(),
  }) : kind = Value(kind),
       measuredAt = Value(measuredAt),
       value = Value(value);
  static Insertable<VitalRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<DateTime>? measuredAt,
    Expression<int>? value,
    Expression<int>? diastolic,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (value != null) 'value': value,
      if (diastolic != null) 'diastolic': diastolic,
      if (source != null) 'source': source,
    });
  }

  VitalRowsCompanion copyWith({
    Value<int>? id,
    Value<VitalKind>? kind,
    Value<DateTime>? measuredAt,
    Value<int>? value,
    Value<int?>? diastolic,
    Value<VitalSource>? source,
  }) {
    return VitalRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      measuredAt: measuredAt ?? this.measuredAt,
      value: value ?? this.value,
      diastolic: diastolic ?? this.diastolic,
      source: source ?? this.source,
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
        $VitalRowsTable.$converterkind.toSql(kind.value),
      );
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<DateTime>(measuredAt.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (diastolic.present) {
      map['diastolic'] = Variable<int>(diastolic.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $VitalRowsTable.$convertersource.toSql(source.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VitalRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('value: $value, ')
          ..write('diastolic: $diastolic, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $StepDayRowsTable extends StepDayRows
    with TableInfo<$StepDayRowsTable, StepDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepDayRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastTotalMeta = const VerificationMeta(
    'lastTotal',
  );
  @override
  late final GeneratedColumn<int> lastTotal = GeneratedColumn<int>(
    'last_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, steps, lastTotal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_day_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('last_total')) {
      context.handle(
        _lastTotalMeta,
        lastTotal.isAcceptableOrUnknown(data['last_total']!, _lastTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_lastTotalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  StepDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      lastTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_total'],
      )!,
    );
  }

  @override
  $StepDayRowsTable createAlias(String alias) {
    return $StepDayRowsTable(attachedDatabase, alias);
  }
}

class StepDayRow extends DataClass implements Insertable<StepDayRow> {
  /// Local midnight.
  final DateTime day;
  final int steps;

  /// The sensor's running total at the last reading on this day.
  final int lastTotal;
  const StepDayRow({
    required this.day,
    required this.steps,
    required this.lastTotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<DateTime>(day);
    map['steps'] = Variable<int>(steps);
    map['last_total'] = Variable<int>(lastTotal);
    return map;
  }

  StepDayRowsCompanion toCompanion(bool nullToAbsent) {
    return StepDayRowsCompanion(
      day: Value(day),
      steps: Value(steps),
      lastTotal: Value(lastTotal),
    );
  }

  factory StepDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepDayRow(
      day: serializer.fromJson<DateTime>(json['day']),
      steps: serializer.fromJson<int>(json['steps']),
      lastTotal: serializer.fromJson<int>(json['lastTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<DateTime>(day),
      'steps': serializer.toJson<int>(steps),
      'lastTotal': serializer.toJson<int>(lastTotal),
    };
  }

  StepDayRow copyWith({DateTime? day, int? steps, int? lastTotal}) =>
      StepDayRow(
        day: day ?? this.day,
        steps: steps ?? this.steps,
        lastTotal: lastTotal ?? this.lastTotal,
      );
  StepDayRow copyWithCompanion(StepDayRowsCompanion data) {
    return StepDayRow(
      day: data.day.present ? data.day.value : this.day,
      steps: data.steps.present ? data.steps.value : this.steps,
      lastTotal: data.lastTotal.present ? data.lastTotal.value : this.lastTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepDayRow(')
          ..write('day: $day, ')
          ..write('steps: $steps, ')
          ..write('lastTotal: $lastTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, steps, lastTotal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepDayRow &&
          other.day == this.day &&
          other.steps == this.steps &&
          other.lastTotal == this.lastTotal);
}

class StepDayRowsCompanion extends UpdateCompanion<StepDayRow> {
  final Value<DateTime> day;
  final Value<int> steps;
  final Value<int> lastTotal;
  final Value<int> rowid;
  const StepDayRowsCompanion({
    this.day = const Value.absent(),
    this.steps = const Value.absent(),
    this.lastTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StepDayRowsCompanion.insert({
    required DateTime day,
    required int steps,
    required int lastTotal,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       steps = Value(steps),
       lastTotal = Value(lastTotal);
  static Insertable<StepDayRow> custom({
    Expression<DateTime>? day,
    Expression<int>? steps,
    Expression<int>? lastTotal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (steps != null) 'steps': steps,
      if (lastTotal != null) 'last_total': lastTotal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StepDayRowsCompanion copyWith({
    Value<DateTime>? day,
    Value<int>? steps,
    Value<int>? lastTotal,
    Value<int>? rowid,
  }) {
    return StepDayRowsCompanion(
      day: day ?? this.day,
      steps: steps ?? this.steps,
      lastTotal: lastTotal ?? this.lastTotal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (lastTotal.present) {
      map['last_total'] = Variable<int>(lastTotal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepDayRowsCompanion(')
          ..write('day: $day, ')
          ..write('steps: $steps, ')
          ..write('lastTotal: $lastTotal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkoutRowsTable workoutRows = $WorkoutRowsTable(this);
  late final $HabitRowsTable habitRows = $HabitRowsTable(this);
  late final $HabitCompletionRowsTable habitCompletionRows =
      $HabitCompletionRowsTable(this);
  late final $SettingsRowsTable settingsRows = $SettingsRowsTable(this);
  late final $CachedExerciseRowsTable cachedExerciseRows =
      $CachedExerciseRowsTable(this);
  late final $ActivityRowsTable activityRows = $ActivityRowsTable(this);
  late final $VitalRowsTable vitalRows = $VitalRowsTable(this);
  late final $StepDayRowsTable stepDayRows = $StepDayRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workoutRows,
    habitRows,
    habitCompletionRows,
    settingsRows,
    cachedExerciseRows,
    activityRows,
    vitalRows,
    stepDayRows,
  ];
}

typedef $$WorkoutRowsTableCreateCompanionBuilder =
    WorkoutRowsCompanion Function({
      required String id,
      required String title,
      required DateTime date,
      required int startMinutes,
      required int minutes,
      required WorkoutType type,
      Value<bool> favourite,
      required DateTime createdAt,
      required List<WorkoutExercise> exercises,
      Value<int> rowid,
    });
typedef $$WorkoutRowsTableUpdateCompanionBuilder =
    WorkoutRowsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> date,
      Value<int> startMinutes,
      Value<int> minutes,
      Value<WorkoutType> type,
      Value<bool> favourite,
      Value<DateTime> createdAt,
      Value<List<WorkoutExercise>> exercises,
      Value<int> rowid,
    });

class $$WorkoutRowsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WorkoutType, WorkoutType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<WorkoutExercise>,
    List<WorkoutExercise>,
    String
  >
  get exercises => $composableBuilder(
    column: $table.exercises,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$WorkoutRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercises => $composableBuilder(
    column: $table.exercises,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WorkoutType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get favourite =>
      $composableBuilder(column: $table.favourite, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<WorkoutExercise>, String>
  get exercises =>
      $composableBuilder(column: $table.exercises, builder: (column) => column);
}

class $$WorkoutRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutRowsTable,
          WorkoutRow,
          $$WorkoutRowsTableFilterComposer,
          $$WorkoutRowsTableOrderingComposer,
          $$WorkoutRowsTableAnnotationComposer,
          $$WorkoutRowsTableCreateCompanionBuilder,
          $$WorkoutRowsTableUpdateCompanionBuilder,
          (
            WorkoutRow,
            BaseReferences<_$AppDatabase, $WorkoutRowsTable, WorkoutRow>,
          ),
          WorkoutRow,
          PrefetchHooks Function()
        > {
  $$WorkoutRowsTableTableManager(_$AppDatabase db, $WorkoutRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> startMinutes = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<WorkoutType> type = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<List<WorkoutExercise>> exercises = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRowsCompanion(
                id: id,
                title: title,
                date: date,
                startMinutes: startMinutes,
                minutes: minutes,
                type: type,
                favourite: favourite,
                createdAt: createdAt,
                exercises: exercises,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime date,
                required int startMinutes,
                required int minutes,
                required WorkoutType type,
                Value<bool> favourite = const Value.absent(),
                required DateTime createdAt,
                required List<WorkoutExercise> exercises,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRowsCompanion.insert(
                id: id,
                title: title,
                date: date,
                startMinutes: startMinutes,
                minutes: minutes,
                type: type,
                favourite: favourite,
                createdAt: createdAt,
                exercises: exercises,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutRowsTable, WorkoutRow>(table),
                  BaseReferences<_$AppDatabase, $WorkoutRowsTable, WorkoutRow>(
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

typedef $$WorkoutRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutRowsTable,
      WorkoutRow,
      $$WorkoutRowsTableFilterComposer,
      $$WorkoutRowsTableOrderingComposer,
      $$WorkoutRowsTableAnnotationComposer,
      $$WorkoutRowsTableCreateCompanionBuilder,
      $$WorkoutRowsTableUpdateCompanionBuilder,
      (
        WorkoutRow,
        BaseReferences<_$AppDatabase, $WorkoutRowsTable, WorkoutRow>,
      ),
      WorkoutRow,
      PrefetchHooks Function()
    >;
typedef $$HabitRowsTableCreateCompanionBuilder =
    HabitRowsCompanion Function({
      required String id,
      required String name,
      required Set<int> weekdays,
      required DateTime since,
      Value<bool> archived,
      Value<int?> reminderMinutes,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$HabitRowsTableUpdateCompanionBuilder =
    HabitRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<Set<int>> weekdays,
      Value<DateTime> since,
      Value<bool> archived,
      Value<int?> reminderMinutes,
      Value<int> position,
      Value<int> rowid,
    });

class $$HabitRowsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Set<int>, Set<int>, String> get weekdays =>
      $composableBuilder(
        column: $table.weekdays,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableOrderingComposer({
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

  ColumnOrderings<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<Set<int>, String> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<DateTime> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$HabitRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitRowsTable,
          HabitRow,
          $$HabitRowsTableFilterComposer,
          $$HabitRowsTableOrderingComposer,
          $$HabitRowsTableAnnotationComposer,
          $$HabitRowsTableCreateCompanionBuilder,
          $$HabitRowsTableUpdateCompanionBuilder,
          (HabitRow, BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>),
          HabitRow,
          PrefetchHooks Function()
        > {
  $$HabitRowsTableTableManager(_$AppDatabase db, $HabitRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Set<int>> weekdays = const Value.absent(),
                Value<DateTime> since = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion(
                id: id,
                name: name,
                weekdays: weekdays,
                since: since,
                archived: archived,
                reminderMinutes: reminderMinutes,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required Set<int> weekdays,
                required DateTime since,
                Value<bool> archived = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion.insert(
                id: id,
                name: name,
                weekdays: weekdays,
                since: since,
                archived: archived,
                reminderMinutes: reminderMinutes,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitRowsTable, HabitRow>(table),
                  BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>(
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

typedef $$HabitRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitRowsTable,
      HabitRow,
      $$HabitRowsTableFilterComposer,
      $$HabitRowsTableOrderingComposer,
      $$HabitRowsTableAnnotationComposer,
      $$HabitRowsTableCreateCompanionBuilder,
      $$HabitRowsTableUpdateCompanionBuilder,
      (HabitRow, BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>),
      HabitRow,
      PrefetchHooks Function()
    >;
typedef $$HabitCompletionRowsTableCreateCompanionBuilder =
    HabitCompletionRowsCompanion Function({
      required String habitId,
      required DateTime day,
      Value<int> rowid,
    });
typedef $$HabitCompletionRowsTableUpdateCompanionBuilder =
    HabitCompletionRowsCompanion Function({
      Value<String> habitId,
      Value<DateTime> day,
      Value<int> rowid,
    });

class $$HabitCompletionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitCompletionRowsTable> {
  $$HabitCompletionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitCompletionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitCompletionRowsTable> {
  $$HabitCompletionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitCompletionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitCompletionRowsTable> {
  $$HabitCompletionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get habitId =>
      $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$HabitCompletionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitCompletionRowsTable,
          HabitCompletionRow,
          $$HabitCompletionRowsTableFilterComposer,
          $$HabitCompletionRowsTableOrderingComposer,
          $$HabitCompletionRowsTableAnnotationComposer,
          $$HabitCompletionRowsTableCreateCompanionBuilder,
          $$HabitCompletionRowsTableUpdateCompanionBuilder,
          (
            HabitCompletionRow,
            BaseReferences<
              _$AppDatabase,
              $HabitCompletionRowsTable,
              HabitCompletionRow
            >,
          ),
          HabitCompletionRow,
          PrefetchHooks Function()
        > {
  $$HabitCompletionRowsTableTableManager(
    _$AppDatabase db,
    $HabitCompletionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitCompletionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitCompletionRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HabitCompletionRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> habitId = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitCompletionRowsCompanion(
                habitId: habitId,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String habitId,
                required DateTime day,
                Value<int> rowid = const Value.absent(),
              }) => HabitCompletionRowsCompanion.insert(
                habitId: habitId,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitCompletionRowsTable, HabitCompletionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $HabitCompletionRowsTable,
                    HabitCompletionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitCompletionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitCompletionRowsTable,
      HabitCompletionRow,
      $$HabitCompletionRowsTableFilterComposer,
      $$HabitCompletionRowsTableOrderingComposer,
      $$HabitCompletionRowsTableAnnotationComposer,
      $$HabitCompletionRowsTableCreateCompanionBuilder,
      $$HabitCompletionRowsTableUpdateCompanionBuilder,
      (
        HabitCompletionRow,
        BaseReferences<
          _$AppDatabase,
          $HabitCompletionRowsTable,
          HabitCompletionRow
        >,
      ),
      HabitCompletionRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsRowsTableCreateCompanionBuilder =
    SettingsRowsCompanion Function({
      Value<int> id,
      required String name,
      required String email,
      required int stepGoal,
      required int weeklyWorkoutTarget,
      required bool dailyReminder,
      required int reminderMinutes,
      required bool tracking,
      required ThemeMode theme,
      required bool hasSampleSteps,
    });
typedef $$SettingsRowsTableUpdateCompanionBuilder =
    SettingsRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> email,
      Value<int> stepGoal,
      Value<int> weeklyWorkoutTarget,
      Value<bool> dailyReminder,
      Value<int> reminderMinutes,
      Value<bool> tracking,
      Value<ThemeMode> theme,
      Value<bool> hasSampleSteps,
    });

class $$SettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyWorkoutTarget => $composableBuilder(
    column: $table.weeklyWorkoutTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dailyReminder => $composableBuilder(
    column: $table.dailyReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tracking => $composableBuilder(
    column: $table.tracking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeMode, ThemeMode, String> get theme =>
      $composableBuilder(
        column: $table.theme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get hasSampleSteps => $composableBuilder(
    column: $table.hasSampleSteps,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyWorkoutTarget => $composableBuilder(
    column: $table.weeklyWorkoutTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dailyReminder => $composableBuilder(
    column: $table.dailyReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tracking => $composableBuilder(
    column: $table.tracking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasSampleSteps => $composableBuilder(
    column: $table.hasSampleSteps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsRowsTable> {
  $$SettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<int> get stepGoal =>
      $composableBuilder(column: $table.stepGoal, builder: (column) => column);

  GeneratedColumn<int> get weeklyWorkoutTarget => $composableBuilder(
    column: $table.weeklyWorkoutTarget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dailyReminder => $composableBuilder(
    column: $table.dailyReminder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tracking =>
      $composableBuilder(column: $table.tracking, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ThemeMode, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<bool> get hasSampleSteps => $composableBuilder(
    column: $table.hasSampleSteps,
    builder: (column) => column,
  );
}

class $$SettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsRowsTable,
          SettingsRow,
          $$SettingsRowsTableFilterComposer,
          $$SettingsRowsTableOrderingComposer,
          $$SettingsRowsTableAnnotationComposer,
          $$SettingsRowsTableCreateCompanionBuilder,
          $$SettingsRowsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsRowsTableTableManager(_$AppDatabase db, $SettingsRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<int> stepGoal = const Value.absent(),
                Value<int> weeklyWorkoutTarget = const Value.absent(),
                Value<bool> dailyReminder = const Value.absent(),
                Value<int> reminderMinutes = const Value.absent(),
                Value<bool> tracking = const Value.absent(),
                Value<ThemeMode> theme = const Value.absent(),
                Value<bool> hasSampleSteps = const Value.absent(),
              }) => SettingsRowsCompanion(
                id: id,
                name: name,
                email: email,
                stepGoal: stepGoal,
                weeklyWorkoutTarget: weeklyWorkoutTarget,
                dailyReminder: dailyReminder,
                reminderMinutes: reminderMinutes,
                tracking: tracking,
                theme: theme,
                hasSampleSteps: hasSampleSteps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String email,
                required int stepGoal,
                required int weeklyWorkoutTarget,
                required bool dailyReminder,
                required int reminderMinutes,
                required bool tracking,
                required ThemeMode theme,
                required bool hasSampleSteps,
              }) => SettingsRowsCompanion.insert(
                id: id,
                name: name,
                email: email,
                stepGoal: stepGoal,
                weeklyWorkoutTarget: weeklyWorkoutTarget,
                dailyReminder: dailyReminder,
                reminderMinutes: reminderMinutes,
                tracking: tracking,
                theme: theme,
                hasSampleSteps: hasSampleSteps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsRowsTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsRowsTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsRowsTable,
      SettingsRow,
      $$SettingsRowsTableFilterComposer,
      $$SettingsRowsTableOrderingComposer,
      $$SettingsRowsTableAnnotationComposer,
      $$SettingsRowsTableCreateCompanionBuilder,
      $$SettingsRowsTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsRowsTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$CachedExerciseRowsTableCreateCompanionBuilder =
    CachedExerciseRowsCompanion Function({
      required String id,
      required String json,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$CachedExerciseRowsTableUpdateCompanionBuilder =
    CachedExerciseRowsCompanion Function({
      Value<String> id,
      Value<String> json,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$CachedExerciseRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedExerciseRowsTable> {
  $$CachedExerciseRowsTableFilterComposer({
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

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedExerciseRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedExerciseRowsTable> {
  $$CachedExerciseRowsTableOrderingComposer({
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

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedExerciseRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedExerciseRowsTable> {
  $$CachedExerciseRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedExerciseRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedExerciseRowsTable,
          CachedExerciseRow,
          $$CachedExerciseRowsTableFilterComposer,
          $$CachedExerciseRowsTableOrderingComposer,
          $$CachedExerciseRowsTableAnnotationComposer,
          $$CachedExerciseRowsTableCreateCompanionBuilder,
          $$CachedExerciseRowsTableUpdateCompanionBuilder,
          (
            CachedExerciseRow,
            BaseReferences<
              _$AppDatabase,
              $CachedExerciseRowsTable,
              CachedExerciseRow
            >,
          ),
          CachedExerciseRow,
          PrefetchHooks Function()
        > {
  $$CachedExerciseRowsTableTableManager(
    _$AppDatabase db,
    $CachedExerciseRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedExerciseRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedExerciseRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedExerciseRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedExerciseRowsCompanion(
                id: id,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String json,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedExerciseRowsCompanion.insert(
                id: id,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedExerciseRowsTable, CachedExerciseRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedExerciseRowsTable,
                    CachedExerciseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedExerciseRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedExerciseRowsTable,
      CachedExerciseRow,
      $$CachedExerciseRowsTableFilterComposer,
      $$CachedExerciseRowsTableOrderingComposer,
      $$CachedExerciseRowsTableAnnotationComposer,
      $$CachedExerciseRowsTableCreateCompanionBuilder,
      $$CachedExerciseRowsTableUpdateCompanionBuilder,
      (
        CachedExerciseRow,
        BaseReferences<
          _$AppDatabase,
          $CachedExerciseRowsTable,
          CachedExerciseRow
        >,
      ),
      CachedExerciseRow,
      PrefetchHooks Function()
    >;
typedef $$ActivityRowsTableCreateCompanionBuilder =
    ActivityRowsCompanion Function({
      required String id,
      required ActivityType type,
      required String title,
      required DateTime startedAt,
      required int movingSeconds,
      required double distanceMeters,
      required List<TrackPoint> route,
      Value<int?> averageHeartRate,
      Value<int?> maxHeartRate,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ActivityRowsTableUpdateCompanionBuilder =
    ActivityRowsCompanion Function({
      Value<String> id,
      Value<ActivityType> type,
      Value<String> title,
      Value<DateTime> startedAt,
      Value<int> movingSeconds,
      Value<double> distanceMeters,
      Value<List<TrackPoint>> route,
      Value<int?> averageHeartRate,
      Value<int?> maxHeartRate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ActivityRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityRowsTable> {
  $$ActivityRowsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ActivityType, ActivityType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingSeconds => $composableBuilder(
    column: $table.movingSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<TrackPoint>, List<TrackPoint>, String>
  get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get averageHeartRate => $composableBuilder(
    column: $table.averageHeartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityRowsTable> {
  $$ActivityRowsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingSeconds => $composableBuilder(
    column: $table.movingSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageHeartRate => $composableBuilder(
    column: $table.averageHeartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityRowsTable> {
  $$ActivityRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get movingSeconds => $composableBuilder(
    column: $table.movingSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<TrackPoint>, String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumn<int> get averageHeartRate => $composableBuilder(
    column: $table.averageHeartRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ActivityRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityRowsTable,
          ActivityRow,
          $$ActivityRowsTableFilterComposer,
          $$ActivityRowsTableOrderingComposer,
          $$ActivityRowsTableAnnotationComposer,
          $$ActivityRowsTableCreateCompanionBuilder,
          $$ActivityRowsTableUpdateCompanionBuilder,
          (
            ActivityRow,
            BaseReferences<_$AppDatabase, $ActivityRowsTable, ActivityRow>,
          ),
          ActivityRow,
          PrefetchHooks Function()
        > {
  $$ActivityRowsTableTableManager(_$AppDatabase db, $ActivityRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ActivityType> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> movingSeconds = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<List<TrackPoint>> route = const Value.absent(),
                Value<int?> averageHeartRate = const Value.absent(),
                Value<int?> maxHeartRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityRowsCompanion(
                id: id,
                type: type,
                title: title,
                startedAt: startedAt,
                movingSeconds: movingSeconds,
                distanceMeters: distanceMeters,
                route: route,
                averageHeartRate: averageHeartRate,
                maxHeartRate: maxHeartRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ActivityType type,
                required String title,
                required DateTime startedAt,
                required int movingSeconds,
                required double distanceMeters,
                required List<TrackPoint> route,
                Value<int?> averageHeartRate = const Value.absent(),
                Value<int?> maxHeartRate = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ActivityRowsCompanion.insert(
                id: id,
                type: type,
                title: title,
                startedAt: startedAt,
                movingSeconds: movingSeconds,
                distanceMeters: distanceMeters,
                route: route,
                averageHeartRate: averageHeartRate,
                maxHeartRate: maxHeartRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityRowsTable, ActivityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ActivityRowsTable,
                    ActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityRowsTable,
      ActivityRow,
      $$ActivityRowsTableFilterComposer,
      $$ActivityRowsTableOrderingComposer,
      $$ActivityRowsTableAnnotationComposer,
      $$ActivityRowsTableCreateCompanionBuilder,
      $$ActivityRowsTableUpdateCompanionBuilder,
      (
        ActivityRow,
        BaseReferences<_$AppDatabase, $ActivityRowsTable, ActivityRow>,
      ),
      ActivityRow,
      PrefetchHooks Function()
    >;
typedef $$VitalRowsTableCreateCompanionBuilder =
    VitalRowsCompanion Function({
      Value<int> id,
      required VitalKind kind,
      required DateTime measuredAt,
      required int value,
      Value<int?> diastolic,
      Value<VitalSource> source,
    });
typedef $$VitalRowsTableUpdateCompanionBuilder =
    VitalRowsCompanion Function({
      Value<int> id,
      Value<VitalKind> kind,
      Value<DateTime> measuredAt,
      Value<int> value,
      Value<int?> diastolic,
      Value<VitalSource> source,
    });

class $$VitalRowsTableFilterComposer
    extends Composer<_$AppDatabase, $VitalRowsTable> {
  $$VitalRowsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<VitalKind, VitalKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diastolic => $composableBuilder(
    column: $table.diastolic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VitalSource, VitalSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$VitalRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $VitalRowsTable> {
  $$VitalRowsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diastolic => $composableBuilder(
    column: $table.diastolic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VitalRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VitalRowsTable> {
  $$VitalRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VitalKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get diastolic =>
      $composableBuilder(column: $table.diastolic, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VitalSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$VitalRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VitalRowsTable,
          VitalRow,
          $$VitalRowsTableFilterComposer,
          $$VitalRowsTableOrderingComposer,
          $$VitalRowsTableAnnotationComposer,
          $$VitalRowsTableCreateCompanionBuilder,
          $$VitalRowsTableUpdateCompanionBuilder,
          (VitalRow, BaseReferences<_$AppDatabase, $VitalRowsTable, VitalRow>),
          VitalRow,
          PrefetchHooks Function()
        > {
  $$VitalRowsTableTableManager(_$AppDatabase db, $VitalRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VitalRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VitalRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VitalRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<VitalKind> kind = const Value.absent(),
                Value<DateTime> measuredAt = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int?> diastolic = const Value.absent(),
                Value<VitalSource> source = const Value.absent(),
              }) => VitalRowsCompanion(
                id: id,
                kind: kind,
                measuredAt: measuredAt,
                value: value,
                diastolic: diastolic,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required VitalKind kind,
                required DateTime measuredAt,
                required int value,
                Value<int?> diastolic = const Value.absent(),
                Value<VitalSource> source = const Value.absent(),
              }) => VitalRowsCompanion.insert(
                id: id,
                kind: kind,
                measuredAt: measuredAt,
                value: value,
                diastolic: diastolic,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VitalRowsTable, VitalRow>(table),
                  BaseReferences<_$AppDatabase, $VitalRowsTable, VitalRow>(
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

typedef $$VitalRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VitalRowsTable,
      VitalRow,
      $$VitalRowsTableFilterComposer,
      $$VitalRowsTableOrderingComposer,
      $$VitalRowsTableAnnotationComposer,
      $$VitalRowsTableCreateCompanionBuilder,
      $$VitalRowsTableUpdateCompanionBuilder,
      (VitalRow, BaseReferences<_$AppDatabase, $VitalRowsTable, VitalRow>),
      VitalRow,
      PrefetchHooks Function()
    >;
typedef $$StepDayRowsTableCreateCompanionBuilder =
    StepDayRowsCompanion Function({
      required DateTime day,
      required int steps,
      required int lastTotal,
      Value<int> rowid,
    });
typedef $$StepDayRowsTableUpdateCompanionBuilder =
    StepDayRowsCompanion Function({
      Value<DateTime> day,
      Value<int> steps,
      Value<int> lastTotal,
      Value<int> rowid,
    });

class $$StepDayRowsTableFilterComposer
    extends Composer<_$AppDatabase, $StepDayRowsTable> {
  $$StepDayRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastTotal => $composableBuilder(
    column: $table.lastTotal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepDayRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepDayRowsTable> {
  $$StepDayRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastTotal => $composableBuilder(
    column: $table.lastTotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepDayRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepDayRowsTable> {
  $$StepDayRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<int> get lastTotal =>
      $composableBuilder(column: $table.lastTotal, builder: (column) => column);
}

class $$StepDayRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepDayRowsTable,
          StepDayRow,
          $$StepDayRowsTableFilterComposer,
          $$StepDayRowsTableOrderingComposer,
          $$StepDayRowsTableAnnotationComposer,
          $$StepDayRowsTableCreateCompanionBuilder,
          $$StepDayRowsTableUpdateCompanionBuilder,
          (
            StepDayRow,
            BaseReferences<_$AppDatabase, $StepDayRowsTable, StepDayRow>,
          ),
          StepDayRow,
          PrefetchHooks Function()
        > {
  $$StepDayRowsTableTableManager(_$AppDatabase db, $StepDayRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepDayRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepDayRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepDayRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> day = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<int> lastTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StepDayRowsCompanion(
                day: day,
                steps: steps,
                lastTotal: lastTotal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime day,
                required int steps,
                required int lastTotal,
                Value<int> rowid = const Value.absent(),
              }) => StepDayRowsCompanion.insert(
                day: day,
                steps: steps,
                lastTotal: lastTotal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepDayRowsTable, StepDayRow>(table),
                  BaseReferences<_$AppDatabase, $StepDayRowsTable, StepDayRow>(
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

typedef $$StepDayRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepDayRowsTable,
      StepDayRow,
      $$StepDayRowsTableFilterComposer,
      $$StepDayRowsTableOrderingComposer,
      $$StepDayRowsTableAnnotationComposer,
      $$StepDayRowsTableCreateCompanionBuilder,
      $$StepDayRowsTableUpdateCompanionBuilder,
      (
        StepDayRow,
        BaseReferences<_$AppDatabase, $StepDayRowsTable, StepDayRow>,
      ),
      StepDayRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkoutRowsTableTableManager get workoutRows =>
      $$WorkoutRowsTableTableManager(_db, _db.workoutRows);
  $$HabitRowsTableTableManager get habitRows =>
      $$HabitRowsTableTableManager(_db, _db.habitRows);
  $$HabitCompletionRowsTableTableManager get habitCompletionRows =>
      $$HabitCompletionRowsTableTableManager(_db, _db.habitCompletionRows);
  $$SettingsRowsTableTableManager get settingsRows =>
      $$SettingsRowsTableTableManager(_db, _db.settingsRows);
  $$CachedExerciseRowsTableTableManager get cachedExerciseRows =>
      $$CachedExerciseRowsTableTableManager(_db, _db.cachedExerciseRows);
  $$ActivityRowsTableTableManager get activityRows =>
      $$ActivityRowsTableTableManager(_db, _db.activityRows);
  $$VitalRowsTableTableManager get vitalRows =>
      $$VitalRowsTableTableManager(_db, _db.vitalRows);
  $$StepDayRowsTableTableManager get stepDayRows =>
      $$StepDayRowsTableTableManager(_db, _db.stepDayRows);
}
