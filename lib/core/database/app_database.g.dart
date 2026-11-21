// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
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
    defaultValue: const Constant('strength'),
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bodyweight'),
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _muscleGroupsMeta = const VerificationMeta(
    'muscleGroups',
  );
  @override
  late final GeneratedColumn<String> muscleGroups = GeneratedColumn<String>(
    'muscle_groups',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    equipment,
    instructions,
    muscleGroups,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exercise> instance, {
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
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('muscle_groups')) {
      context.handle(
        _muscleGroupsMeta,
        muscleGroups.isAcceptableOrUnknown(
          data['muscle_groups']!,
          _muscleGroupsMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      muscleGroups: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_groups'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }
}

class Exercise extends DataClass implements Insertable<Exercise> {
  final int id;
  final String name;
  final String category;
  final String equipment;
  final String instructions;
  final String muscleGroups;
  final bool isCustom;
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.equipment,
    required this.instructions,
    required this.muscleGroups,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['equipment'] = Variable<String>(equipment);
    map['instructions'] = Variable<String>(instructions);
    map['muscle_groups'] = Variable<String>(muscleGroups);
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      equipment: Value(equipment),
      instructions: Value(instructions),
      muscleGroups: Value(muscleGroups),
      isCustom: Value(isCustom),
    );
  }

  factory Exercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exercise(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      equipment: serializer.fromJson<String>(json['equipment']),
      instructions: serializer.fromJson<String>(json['instructions']),
      muscleGroups: serializer.fromJson<String>(json['muscleGroups']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'equipment': serializer.toJson<String>(equipment),
      'instructions': serializer.toJson<String>(instructions),
      'muscleGroups': serializer.toJson<String>(muscleGroups),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  Exercise copyWith({
    int? id,
    String? name,
    String? category,
    String? equipment,
    String? instructions,
    String? muscleGroups,
    bool? isCustom,
  }) => Exercise(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    equipment: equipment ?? this.equipment,
    instructions: instructions ?? this.instructions,
    muscleGroups: muscleGroups ?? this.muscleGroups,
    isCustom: isCustom ?? this.isCustom,
  );
  Exercise copyWithCompanion(ExercisesCompanion data) {
    return Exercise(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      muscleGroups: data.muscleGroups.present
          ? data.muscleGroups.value
          : this.muscleGroups,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exercise(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('equipment: $equipment, ')
          ..write('instructions: $instructions, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    equipment,
    instructions,
    muscleGroups,
    isCustom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exercise &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.equipment == this.equipment &&
          other.instructions == this.instructions &&
          other.muscleGroups == this.muscleGroups &&
          other.isCustom == this.isCustom);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> category;
  final Value<String> equipment;
  final Value<String> instructions;
  final Value<String> muscleGroups;
  final Value<bool> isCustom;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.equipment = const Value.absent(),
    this.instructions = const Value.absent(),
    this.muscleGroups = const Value.absent(),
    this.isCustom = const Value.absent(),
  });
  ExercisesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.category = const Value.absent(),
    this.equipment = const Value.absent(),
    this.instructions = const Value.absent(),
    this.muscleGroups = const Value.absent(),
    this.isCustom = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Exercise> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? equipment,
    Expression<String>? instructions,
    Expression<String>? muscleGroups,
    Expression<bool>? isCustom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (equipment != null) 'equipment': equipment,
      if (instructions != null) 'instructions': instructions,
      if (muscleGroups != null) 'muscle_groups': muscleGroups,
      if (isCustom != null) 'is_custom': isCustom,
    });
  }

  ExercisesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? category,
    Value<String>? equipment,
    Value<String>? instructions,
    Value<String>? muscleGroups,
    Value<bool>? isCustom,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      equipment: equipment ?? this.equipment,
      instructions: instructions ?? this.instructions,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      isCustom: isCustom ?? this.isCustom,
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
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (muscleGroups.present) {
      map['muscle_groups'] = Variable<String>(muscleGroups.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('equipment: $equipment, ')
          ..write('instructions: $instructions, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }
}

class $WorkoutTemplatesTable extends WorkoutTemplates
    with TableInfo<$WorkoutTemplatesTable, WorkoutTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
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
  List<GeneratedColumn> get $columns => [id, name, notes, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutTemplate> instance, {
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
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  WorkoutTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $WorkoutTemplatesTable createAlias(String alias) {
    return $WorkoutTemplatesTable(attachedDatabase, alias);
  }
}

class WorkoutTemplate extends DataClass implements Insertable<WorkoutTemplate> {
  final int id;
  final String name;
  final String notes;
  final int position;
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.notes,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    map['position'] = Variable<int>(position);
    return map;
  }

  WorkoutTemplatesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      notes: Value(notes),
      position: Value(position),
    );
  }

  factory WorkoutTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutTemplate(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
      'position': serializer.toJson<int>(position),
    };
  }

  WorkoutTemplate copyWith({
    int? id,
    String? name,
    String? notes,
    int? position,
  }) => WorkoutTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    position: position ?? this.position,
  );
  WorkoutTemplate copyWithCompanion(WorkoutTemplatesCompanion data) {
    return WorkoutTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, notes, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.position == this.position);
}

class WorkoutTemplatesCompanion extends UpdateCompanion<WorkoutTemplate> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> notes;
  final Value<int> position;
  const WorkoutTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.position = const Value.absent(),
  });
  WorkoutTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.notes = const Value.absent(),
    this.position = const Value.absent(),
  }) : name = Value(name);
  static Insertable<WorkoutTemplate> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (position != null) 'position': position,
    });
  }

  WorkoutTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? notes,
    Value<int>? position,
  }) {
    return WorkoutTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      position: position ?? this.position,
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
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $ScheduleDaysTable extends ScheduleDays
    with TableInfo<$ScheduleDaysTable, ScheduleDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_templates (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [weekday, templateId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekday};
  @override
  ScheduleDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleDay(
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
    );
  }

  @override
  $ScheduleDaysTable createAlias(String alias) {
    return $ScheduleDaysTable(attachedDatabase, alias);
  }
}

class ScheduleDay extends DataClass implements Insertable<ScheduleDay> {
  final int weekday;
  final int? templateId;
  const ScheduleDay({required this.weekday, this.templateId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['weekday'] = Variable<int>(weekday);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    return map;
  }

  ScheduleDaysCompanion toCompanion(bool nullToAbsent) {
    return ScheduleDaysCompanion(
      weekday: Value(weekday),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
    );
  }

  factory ScheduleDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleDay(
      weekday: serializer.fromJson<int>(json['weekday']),
      templateId: serializer.fromJson<int?>(json['templateId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekday': serializer.toJson<int>(weekday),
      'templateId': serializer.toJson<int?>(templateId),
    };
  }

  ScheduleDay copyWith({
    int? weekday,
    Value<int?> templateId = const Value.absent(),
  }) => ScheduleDay(
    weekday: weekday ?? this.weekday,
    templateId: templateId.present ? templateId.value : this.templateId,
  );
  ScheduleDay copyWithCompanion(ScheduleDaysCompanion data) {
    return ScheduleDay(
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleDay(')
          ..write('weekday: $weekday, ')
          ..write('templateId: $templateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekday, templateId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleDay &&
          other.weekday == this.weekday &&
          other.templateId == this.templateId);
}

class ScheduleDaysCompanion extends UpdateCompanion<ScheduleDay> {
  final Value<int> weekday;
  final Value<int?> templateId;
  const ScheduleDaysCompanion({
    this.weekday = const Value.absent(),
    this.templateId = const Value.absent(),
  });
  ScheduleDaysCompanion.insert({
    this.weekday = const Value.absent(),
    this.templateId = const Value.absent(),
  });
  static Insertable<ScheduleDay> custom({
    Expression<int>? weekday,
    Expression<int>? templateId,
  }) {
    return RawValuesInsertable({
      if (weekday != null) 'weekday': weekday,
      if (templateId != null) 'template_id': templateId,
    });
  }

  ScheduleDaysCompanion copyWith({
    Value<int>? weekday,
    Value<int?>? templateId,
  }) {
    return ScheduleDaysCompanion(
      weekday: weekday ?? this.weekday,
      templateId: templateId ?? this.templateId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleDaysCompanion(')
          ..write('weekday: $weekday, ')
          ..write('templateId: $templateId')
          ..write(')'))
        .toString();
  }
}

class $TemplateExercisesTable extends TemplateExercises
    with TableInfo<$TemplateExercisesTable, TemplateExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateExercisesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    check: () => ComparableExpr(position).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, templateId, exerciseId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TemplateExercisesTable createAlias(String alias) {
    return $TemplateExercisesTable(attachedDatabase, alias);
  }
}

class TemplateExercise extends DataClass
    implements Insertable<TemplateExercise> {
  final int id;
  final int templateId;
  final int exerciseId;
  final int position;
  const TemplateExercise({
    required this.id,
    required this.templateId,
    required this.exerciseId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template_id'] = Variable<int>(templateId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['position'] = Variable<int>(position);
    return map;
  }

  TemplateExercisesCompanion toCompanion(bool nullToAbsent) {
    return TemplateExercisesCompanion(
      id: Value(id),
      templateId: Value(templateId),
      exerciseId: Value(exerciseId),
      position: Value(position),
    );
  }

  factory TemplateExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateExercise(
      id: serializer.fromJson<int>(json['id']),
      templateId: serializer.fromJson<int>(json['templateId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'templateId': serializer.toJson<int>(templateId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'position': serializer.toJson<int>(position),
    };
  }

  TemplateExercise copyWith({
    int? id,
    int? templateId,
    int? exerciseId,
    int? position,
  }) => TemplateExercise(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
  );
  TemplateExercise copyWithCompanion(TemplateExercisesCompanion data) {
    return TemplateExercise(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateExercise(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, templateId, exerciseId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateExercise &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position);
}

class TemplateExercisesCompanion extends UpdateCompanion<TemplateExercise> {
  final Value<int> id;
  final Value<int> templateId;
  final Value<int> exerciseId;
  final Value<int> position;
  const TemplateExercisesCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
  });
  TemplateExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int templateId,
    required int exerciseId,
    required int position,
  }) : templateId = Value(templateId),
       exerciseId = Value(exerciseId),
       position = Value(position);
  static Insertable<TemplateExercise> custom({
    Expression<int>? id,
    Expression<int>? templateId,
    Expression<int>? exerciseId,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
    });
  }

  TemplateExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? templateId,
    Value<int>? exerciseId,
    Value<int>? position,
  }) {
    return TemplateExercisesCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateExercisesCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $TemplateSetsTable extends TemplateSets
    with TableInfo<$TemplateSetsTable, TemplateSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateSetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _templateExerciseIdMeta =
      const VerificationMeta('templateExerciseId');
  @override
  late final GeneratedColumn<int> templateExerciseId = GeneratedColumn<int>(
    'template_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES template_exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    check: () => ComparableExpr(position).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    check: () => ComparableExpr(reps).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMaxMeta = const VerificationMeta(
    'repsMax',
  );
  @override
  late final GeneratedColumn<int> repsMax = GeneratedColumn<int>(
    'reps_max',
    aliasedName,
    true,
    check: () =>
        ComparableExpr(repsMax).isBiggerOrEqualValue(0) &
        (reps.isNull() | ComparableExpr(repsMax).isBiggerOrEqual(reps)),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(weightKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assistanceKgMeta = const VerificationMeta(
    'assistanceKg',
  );
  @override
  late final GeneratedColumn<double> assistanceKg = GeneratedColumn<double>(
    'assistance_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(assistanceKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _holdSecondsMeta = const VerificationMeta(
    'holdSeconds',
  );
  @override
  late final GeneratedColumn<int> holdSeconds = GeneratedColumn<int>(
    'hold_seconds',
    aliasedName,
    true,
    check: () => ComparableExpr(holdSeconds).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateExerciseId,
    position,
    reps,
    repsMax,
    weightKg,
    assistanceKg,
    holdSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_exercise_id')) {
      context.handle(
        _templateExerciseIdMeta,
        templateExerciseId.isAcceptableOrUnknown(
          data['template_exercise_id']!,
          _templateExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateExerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('reps_max')) {
      context.handle(
        _repsMaxMeta,
        repsMax.isAcceptableOrUnknown(data['reps_max']!, _repsMaxMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('assistance_kg')) {
      context.handle(
        _assistanceKgMeta,
        assistanceKg.isAcceptableOrUnknown(
          data['assistance_kg']!,
          _assistanceKgMeta,
        ),
      );
    }
    if (data.containsKey('hold_seconds')) {
      context.handle(
        _holdSecondsMeta,
        holdSeconds.isAcceptableOrUnknown(
          data['hold_seconds']!,
          _holdSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      templateExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      repsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_max'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      assistanceKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}assistance_kg'],
      ),
      holdSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_seconds'],
      ),
    );
  }

  @override
  $TemplateSetsTable createAlias(String alias) {
    return $TemplateSetsTable(attachedDatabase, alias);
  }
}

class TemplateSet extends DataClass implements Insertable<TemplateSet> {
  final int id;
  final int templateExerciseId;
  final int position;
  final int? reps;
  final int? repsMax;
  final double? weightKg;
  final double? assistanceKg;
  final int? holdSeconds;
  const TemplateSet({
    required this.id,
    required this.templateExerciseId,
    required this.position,
    this.reps,
    this.repsMax,
    this.weightKg,
    this.assistanceKg,
    this.holdSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template_exercise_id'] = Variable<int>(templateExerciseId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || repsMax != null) {
      map['reps_max'] = Variable<int>(repsMax);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || assistanceKg != null) {
      map['assistance_kg'] = Variable<double>(assistanceKg);
    }
    if (!nullToAbsent || holdSeconds != null) {
      map['hold_seconds'] = Variable<int>(holdSeconds);
    }
    return map;
  }

  TemplateSetsCompanion toCompanion(bool nullToAbsent) {
    return TemplateSetsCompanion(
      id: Value(id),
      templateExerciseId: Value(templateExerciseId),
      position: Value(position),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      repsMax: repsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(repsMax),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      assistanceKg: assistanceKg == null && nullToAbsent
          ? const Value.absent()
          : Value(assistanceKg),
      holdSeconds: holdSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(holdSeconds),
    );
  }

  factory TemplateSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateSet(
      id: serializer.fromJson<int>(json['id']),
      templateExerciseId: serializer.fromJson<int>(json['templateExerciseId']),
      position: serializer.fromJson<int>(json['position']),
      reps: serializer.fromJson<int?>(json['reps']),
      repsMax: serializer.fromJson<int?>(json['repsMax']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      assistanceKg: serializer.fromJson<double?>(json['assistanceKg']),
      holdSeconds: serializer.fromJson<int?>(json['holdSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'templateExerciseId': serializer.toJson<int>(templateExerciseId),
      'position': serializer.toJson<int>(position),
      'reps': serializer.toJson<int?>(reps),
      'repsMax': serializer.toJson<int?>(repsMax),
      'weightKg': serializer.toJson<double?>(weightKg),
      'assistanceKg': serializer.toJson<double?>(assistanceKg),
      'holdSeconds': serializer.toJson<int?>(holdSeconds),
    };
  }

  TemplateSet copyWith({
    int? id,
    int? templateExerciseId,
    int? position,
    Value<int?> reps = const Value.absent(),
    Value<int?> repsMax = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    Value<double?> assistanceKg = const Value.absent(),
    Value<int?> holdSeconds = const Value.absent(),
  }) => TemplateSet(
    id: id ?? this.id,
    templateExerciseId: templateExerciseId ?? this.templateExerciseId,
    position: position ?? this.position,
    reps: reps.present ? reps.value : this.reps,
    repsMax: repsMax.present ? repsMax.value : this.repsMax,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    assistanceKg: assistanceKg.present ? assistanceKg.value : this.assistanceKg,
    holdSeconds: holdSeconds.present ? holdSeconds.value : this.holdSeconds,
  );
  TemplateSet copyWithCompanion(TemplateSetsCompanion data) {
    return TemplateSet(
      id: data.id.present ? data.id.value : this.id,
      templateExerciseId: data.templateExerciseId.present
          ? data.templateExerciseId.value
          : this.templateExerciseId,
      position: data.position.present ? data.position.value : this.position,
      reps: data.reps.present ? data.reps.value : this.reps,
      repsMax: data.repsMax.present ? data.repsMax.value : this.repsMax,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      assistanceKg: data.assistanceKg.present
          ? data.assistanceKg.value
          : this.assistanceKg,
      holdSeconds: data.holdSeconds.present
          ? data.holdSeconds.value
          : this.holdSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateSet(')
          ..write('id: $id, ')
          ..write('templateExerciseId: $templateExerciseId, ')
          ..write('position: $position, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax, ')
          ..write('weightKg: $weightKg, ')
          ..write('assistanceKg: $assistanceKg, ')
          ..write('holdSeconds: $holdSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateExerciseId,
    position,
    reps,
    repsMax,
    weightKg,
    assistanceKg,
    holdSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateSet &&
          other.id == this.id &&
          other.templateExerciseId == this.templateExerciseId &&
          other.position == this.position &&
          other.reps == this.reps &&
          other.repsMax == this.repsMax &&
          other.weightKg == this.weightKg &&
          other.assistanceKg == this.assistanceKg &&
          other.holdSeconds == this.holdSeconds);
}

class TemplateSetsCompanion extends UpdateCompanion<TemplateSet> {
  final Value<int> id;
  final Value<int> templateExerciseId;
  final Value<int> position;
  final Value<int?> reps;
  final Value<int?> repsMax;
  final Value<double?> weightKg;
  final Value<double?> assistanceKg;
  final Value<int?> holdSeconds;
  const TemplateSetsCompanion({
    this.id = const Value.absent(),
    this.templateExerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.reps = const Value.absent(),
    this.repsMax = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.assistanceKg = const Value.absent(),
    this.holdSeconds = const Value.absent(),
  });
  TemplateSetsCompanion.insert({
    this.id = const Value.absent(),
    required int templateExerciseId,
    required int position,
    this.reps = const Value.absent(),
    this.repsMax = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.assistanceKg = const Value.absent(),
    this.holdSeconds = const Value.absent(),
  }) : templateExerciseId = Value(templateExerciseId),
       position = Value(position);
  static Insertable<TemplateSet> custom({
    Expression<int>? id,
    Expression<int>? templateExerciseId,
    Expression<int>? position,
    Expression<int>? reps,
    Expression<int>? repsMax,
    Expression<double>? weightKg,
    Expression<double>? assistanceKg,
    Expression<int>? holdSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateExerciseId != null)
        'template_exercise_id': templateExerciseId,
      if (position != null) 'position': position,
      if (reps != null) 'reps': reps,
      if (repsMax != null) 'reps_max': repsMax,
      if (weightKg != null) 'weight_kg': weightKg,
      if (assistanceKg != null) 'assistance_kg': assistanceKg,
      if (holdSeconds != null) 'hold_seconds': holdSeconds,
    });
  }

  TemplateSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? templateExerciseId,
    Value<int>? position,
    Value<int?>? reps,
    Value<int?>? repsMax,
    Value<double?>? weightKg,
    Value<double?>? assistanceKg,
    Value<int?>? holdSeconds,
  }) {
    return TemplateSetsCompanion(
      id: id ?? this.id,
      templateExerciseId: templateExerciseId ?? this.templateExerciseId,
      position: position ?? this.position,
      reps: reps ?? this.reps,
      repsMax: repsMax ?? this.repsMax,
      weightKg: weightKg ?? this.weightKg,
      assistanceKg: assistanceKg ?? this.assistanceKg,
      holdSeconds: holdSeconds ?? this.holdSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (templateExerciseId.present) {
      map['template_exercise_id'] = Variable<int>(templateExerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (repsMax.present) {
      map['reps_max'] = Variable<int>(repsMax.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (assistanceKg.present) {
      map['assistance_kg'] = Variable<double>(assistanceKg.value);
    }
    if (holdSeconds.present) {
      map['hold_seconds'] = Variable<int>(holdSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateSetsCompanion(')
          ..write('id: $id, ')
          ..write('templateExerciseId: $templateExerciseId, ')
          ..write('position: $position, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax, ')
          ..write('weightKg: $weightKg, ')
          ..write('assistanceKg: $assistanceKg, ')
          ..write('holdSeconds: $holdSeconds')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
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
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _activeSlotMeta = const VerificationMeta(
    'activeSlot',
  );
  @override
  late final GeneratedColumn<int> activeSlot = GeneratedColumn<int>(
    'active_slot',
    aliasedName,
    true,
    check: () => activeSlot.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startedAt,
    completedAt,
    notes,
    activeSlot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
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
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('active_slot')) {
      context.handle(
        _activeSlotMeta,
        activeSlot.isAcceptableOrUnknown(data['active_slot']!, _activeSlotMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      activeSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_slot'],
      ),
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final int id;
  final String name;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String notes;
  final int? activeSlot;
  const WorkoutSession({
    required this.id,
    required this.name,
    required this.startedAt,
    this.completedAt,
    required this.notes,
    this.activeSlot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || activeSlot != null) {
      map['active_slot'] = Variable<int>(activeSlot);
    }
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      name: Value(name),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      notes: Value(notes),
      activeSlot: activeSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(activeSlot),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      notes: serializer.fromJson<String>(json['notes']),
      activeSlot: serializer.fromJson<int?>(json['activeSlot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'notes': serializer.toJson<String>(notes),
      'activeSlot': serializer.toJson<int?>(activeSlot),
    };
  }

  WorkoutSession copyWith({
    int? id,
    String? name,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    String? notes,
    Value<int?> activeSlot = const Value.absent(),
  }) => WorkoutSession(
    id: id ?? this.id,
    name: name ?? this.name,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    notes: notes ?? this.notes,
    activeSlot: activeSlot.present ? activeSlot.value : this.activeSlot,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      activeSlot: data.activeSlot.present
          ? data.activeSlot.value
          : this.activeSlot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes, ')
          ..write('activeSlot: $activeSlot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, startedAt, completedAt, notes, activeSlot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.id == this.id &&
          other.name == this.name &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.notes == this.notes &&
          other.activeSlot == this.activeSlot);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String> notes;
  final Value<int?> activeSlot;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.activeSlot = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.activeSlot = const Value.absent(),
  }) : name = Value(name),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSession> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? notes,
    Expression<int>? activeSlot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (notes != null) 'notes': notes,
      if (activeSlot != null) 'active_slot': activeSlot,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String>? notes,
    Value<int?>? activeSlot,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      activeSlot: activeSlot ?? this.activeSlot,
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
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (activeSlot.present) {
      map['active_slot'] = Variable<int>(activeSlot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes, ')
          ..write('activeSlot: $activeSlot')
          ..write(')'))
        .toString();
  }
}

class $SessionExercisesTable extends SessionExercises
    with TableInfo<$SessionExercisesTable, SessionExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExercisesTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _historyKeyMeta = const VerificationMeta(
    'historyKey',
  );
  @override
  late final GeneratedColumn<int> historyKey = GeneratedColumn<int>(
    'history_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _masteryExerciseIdMeta = const VerificationMeta(
    'masteryExerciseId',
  );
  @override
  late final GeneratedColumn<String> masteryExerciseId =
      GeneratedColumn<String>(
        'mastery_exercise_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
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
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    check: () => ComparableExpr(position).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    historyKey,
    masteryExerciseId,
    name,
    category,
    equipment,
    notes,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionExercise> instance, {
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
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    if (data.containsKey('history_key')) {
      context.handle(
        _historyKeyMeta,
        historyKey.isAcceptableOrUnknown(data['history_key']!, _historyKeyMeta),
      );
    }
    if (data.containsKey('mastery_exercise_id')) {
      context.handle(
        _masteryExerciseIdMeta,
        masteryExerciseId.isAcceptableOrUnknown(
          data['mastery_exercise_id']!,
          _masteryExerciseIdMeta,
        ),
      );
    }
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
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      ),
      historyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_key'],
      ),
      masteryExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mastery_exercise_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SessionExercisesTable createAlias(String alias) {
    return $SessionExercisesTable(attachedDatabase, alias);
  }
}

class SessionExercise extends DataClass implements Insertable<SessionExercise> {
  final int id;
  final int sessionId;
  final int? exerciseId;
  final int? historyKey;
  final String? masteryExerciseId;
  final String name;
  final String category;
  final String equipment;
  final String notes;
  final int position;
  const SessionExercise({
    required this.id,
    required this.sessionId,
    this.exerciseId,
    this.historyKey,
    this.masteryExerciseId,
    required this.name,
    required this.category,
    required this.equipment,
    required this.notes,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<int>(exerciseId);
    }
    if (!nullToAbsent || historyKey != null) {
      map['history_key'] = Variable<int>(historyKey);
    }
    if (!nullToAbsent || masteryExerciseId != null) {
      map['mastery_exercise_id'] = Variable<String>(masteryExerciseId);
    }
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['equipment'] = Variable<String>(equipment);
    map['notes'] = Variable<String>(notes);
    map['position'] = Variable<int>(position);
    return map;
  }

  SessionExercisesCompanion toCompanion(bool nullToAbsent) {
    return SessionExercisesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
      historyKey: historyKey == null && nullToAbsent
          ? const Value.absent()
          : Value(historyKey),
      masteryExerciseId: masteryExerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(masteryExerciseId),
      name: Value(name),
      category: Value(category),
      equipment: Value(equipment),
      notes: Value(notes),
      position: Value(position),
    );
  }

  factory SessionExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionExercise(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      exerciseId: serializer.fromJson<int?>(json['exerciseId']),
      historyKey: serializer.fromJson<int?>(json['historyKey']),
      masteryExerciseId: serializer.fromJson<String?>(
        json['masteryExerciseId'],
      ),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      equipment: serializer.fromJson<String>(json['equipment']),
      notes: serializer.fromJson<String>(json['notes']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'exerciseId': serializer.toJson<int?>(exerciseId),
      'historyKey': serializer.toJson<int?>(historyKey),
      'masteryExerciseId': serializer.toJson<String?>(masteryExerciseId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'equipment': serializer.toJson<String>(equipment),
      'notes': serializer.toJson<String>(notes),
      'position': serializer.toJson<int>(position),
    };
  }

  SessionExercise copyWith({
    int? id,
    int? sessionId,
    Value<int?> exerciseId = const Value.absent(),
    Value<int?> historyKey = const Value.absent(),
    Value<String?> masteryExerciseId = const Value.absent(),
    String? name,
    String? category,
    String? equipment,
    String? notes,
    int? position,
  }) => SessionExercise(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
    historyKey: historyKey.present ? historyKey.value : this.historyKey,
    masteryExerciseId: masteryExerciseId.present
        ? masteryExerciseId.value
        : this.masteryExerciseId,
    name: name ?? this.name,
    category: category ?? this.category,
    equipment: equipment ?? this.equipment,
    notes: notes ?? this.notes,
    position: position ?? this.position,
  );
  SessionExercise copyWithCompanion(SessionExercisesCompanion data) {
    return SessionExercise(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      historyKey: data.historyKey.present
          ? data.historyKey.value
          : this.historyKey,
      masteryExerciseId: data.masteryExerciseId.present
          ? data.masteryExerciseId.value
          : this.masteryExerciseId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      notes: data.notes.present ? data.notes.value : this.notes,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercise(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('historyKey: $historyKey, ')
          ..write('masteryExerciseId: $masteryExerciseId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('equipment: $equipment, ')
          ..write('notes: $notes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    exerciseId,
    historyKey,
    masteryExerciseId,
    name,
    category,
    equipment,
    notes,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionExercise &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.historyKey == this.historyKey &&
          other.masteryExerciseId == this.masteryExerciseId &&
          other.name == this.name &&
          other.category == this.category &&
          other.equipment == this.equipment &&
          other.notes == this.notes &&
          other.position == this.position);
}

class SessionExercisesCompanion extends UpdateCompanion<SessionExercise> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int?> exerciseId;
  final Value<int?> historyKey;
  final Value<String?> masteryExerciseId;
  final Value<String> name;
  final Value<String> category;
  final Value<String> equipment;
  final Value<String> notes;
  final Value<int> position;
  const SessionExercisesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.historyKey = const Value.absent(),
    this.masteryExerciseId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.equipment = const Value.absent(),
    this.notes = const Value.absent(),
    this.position = const Value.absent(),
  });
  SessionExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    this.exerciseId = const Value.absent(),
    this.historyKey = const Value.absent(),
    this.masteryExerciseId = const Value.absent(),
    required String name,
    required String category,
    required String equipment,
    this.notes = const Value.absent(),
    required int position,
  }) : sessionId = Value(sessionId),
       name = Value(name),
       category = Value(category),
       equipment = Value(equipment),
       position = Value(position);
  static Insertable<SessionExercise> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? exerciseId,
    Expression<int>? historyKey,
    Expression<String>? masteryExerciseId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? equipment,
    Expression<String>? notes,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (historyKey != null) 'history_key': historyKey,
      if (masteryExerciseId != null) 'mastery_exercise_id': masteryExerciseId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (equipment != null) 'equipment': equipment,
      if (notes != null) 'notes': notes,
      if (position != null) 'position': position,
    });
  }

  SessionExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int?>? exerciseId,
    Value<int?>? historyKey,
    Value<String?>? masteryExerciseId,
    Value<String>? name,
    Value<String>? category,
    Value<String>? equipment,
    Value<String>? notes,
    Value<int>? position,
  }) {
    return SessionExercisesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      historyKey: historyKey ?? this.historyKey,
      masteryExerciseId: masteryExerciseId ?? this.masteryExerciseId,
      name: name ?? this.name,
      category: category ?? this.category,
      equipment: equipment ?? this.equipment,
      notes: notes ?? this.notes,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (historyKey.present) {
      map['history_key'] = Variable<int>(historyKey.value);
    }
    if (masteryExerciseId.present) {
      map['mastery_exercise_id'] = Variable<String>(masteryExerciseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercisesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('historyKey: $historyKey, ')
          ..write('masteryExerciseId: $masteryExerciseId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('equipment: $equipment, ')
          ..write('notes: $notes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $SessionSetsTable extends SessionSets
    with TableInfo<$SessionSetsTable, SessionSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionExerciseIdMeta = const VerificationMeta(
    'sessionExerciseId',
  );
  @override
  late final GeneratedColumn<int> sessionExerciseId = GeneratedColumn<int>(
    'session_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    check: () => ComparableExpr(position).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    check: () => ComparableExpr(reps).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(weightKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assistanceKgMeta = const VerificationMeta(
    'assistanceKg',
  );
  @override
  late final GeneratedColumn<double> assistanceKg = GeneratedColumn<double>(
    'assistance_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(assistanceKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _holdSecondsMeta = const VerificationMeta(
    'holdSeconds',
  );
  @override
  late final GeneratedColumn<int> holdSeconds = GeneratedColumn<int>(
    'hold_seconds',
    aliasedName,
    true,
    check: () => ComparableExpr(holdSeconds).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    check: () =>
        ComparableExpr(rpe).isBiggerOrEqualValue(0) &
        ComparableExpr(rpe).isSmallerOrEqualValue(10),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rirMeta = const VerificationMeta('rir');
  @override
  late final GeneratedColumn<double> rir = GeneratedColumn<double>(
    'rir',
    aliasedName,
    true,
    check: () =>
        ComparableExpr(rir).isBiggerOrEqualValue(0) &
        ComparableExpr(rir).isSmallerOrEqualValue(10),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMaxMeta = const VerificationMeta(
    'targetRepsMax',
  );
  @override
  late final GeneratedColumn<int> targetRepsMax = GeneratedColumn<int>(
    'target_reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetAssistanceKgMeta =
      const VerificationMeta('targetAssistanceKg');
  @override
  late final GeneratedColumn<double> targetAssistanceKg =
      GeneratedColumn<double>(
        'target_assistance_kg',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _targetHoldSecondsMeta = const VerificationMeta(
    'targetHoldSeconds',
  );
  @override
  late final GeneratedColumn<int> targetHoldSeconds = GeneratedColumn<int>(
    'target_hold_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionExerciseId,
    position,
    reps,
    weightKg,
    assistanceKg,
    holdSeconds,
    isCompleted,
    rpe,
    rir,
    targetReps,
    targetRepsMax,
    targetWeightKg,
    targetAssistanceKg,
    targetHoldSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_exercise_id')) {
      context.handle(
        _sessionExerciseIdMeta,
        sessionExerciseId.isAcceptableOrUnknown(
          data['session_exercise_id']!,
          _sessionExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionExerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('assistance_kg')) {
      context.handle(
        _assistanceKgMeta,
        assistanceKg.isAcceptableOrUnknown(
          data['assistance_kg']!,
          _assistanceKgMeta,
        ),
      );
    }
    if (data.containsKey('hold_seconds')) {
      context.handle(
        _holdSecondsMeta,
        holdSeconds.isAcceptableOrUnknown(
          data['hold_seconds']!,
          _holdSecondsMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('rir')) {
      context.handle(
        _rirMeta,
        rir.isAcceptableOrUnknown(data['rir']!, _rirMeta),
      );
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('target_reps_max')) {
      context.handle(
        _targetRepsMaxMeta,
        targetRepsMax.isAcceptableOrUnknown(
          data['target_reps_max']!,
          _targetRepsMaxMeta,
        ),
      );
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('target_assistance_kg')) {
      context.handle(
        _targetAssistanceKgMeta,
        targetAssistanceKg.isAcceptableOrUnknown(
          data['target_assistance_kg']!,
          _targetAssistanceKgMeta,
        ),
      );
    }
    if (data.containsKey('target_hold_seconds')) {
      context.handle(
        _targetHoldSecondsMeta,
        targetHoldSeconds.isAcceptableOrUnknown(
          data['target_hold_seconds']!,
          _targetHoldSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      assistanceKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}assistance_kg'],
      ),
      holdSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hold_seconds'],
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      rir: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rir'],
      ),
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
      targetRepsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps_max'],
      ),
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      ),
      targetAssistanceKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_assistance_kg'],
      ),
      targetHoldSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_hold_seconds'],
      ),
    );
  }

  @override
  $SessionSetsTable createAlias(String alias) {
    return $SessionSetsTable(attachedDatabase, alias);
  }
}

class SessionSet extends DataClass implements Insertable<SessionSet> {
  final int id;
  final int sessionExerciseId;
  final int position;
  final int? reps;
  final double? weightKg;
  final double? assistanceKg;
  final int? holdSeconds;
  final bool isCompleted;
  final double? rpe;
  final double? rir;
  final int? targetReps;
  final int? targetRepsMax;
  final double? targetWeightKg;
  final double? targetAssistanceKg;
  final int? targetHoldSeconds;
  const SessionSet({
    required this.id,
    required this.sessionExerciseId,
    required this.position,
    this.reps,
    this.weightKg,
    this.assistanceKg,
    this.holdSeconds,
    required this.isCompleted,
    this.rpe,
    this.rir,
    this.targetReps,
    this.targetRepsMax,
    this.targetWeightKg,
    this.targetAssistanceKg,
    this.targetHoldSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_exercise_id'] = Variable<int>(sessionExerciseId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || assistanceKg != null) {
      map['assistance_kg'] = Variable<double>(assistanceKg);
    }
    if (!nullToAbsent || holdSeconds != null) {
      map['hold_seconds'] = Variable<int>(holdSeconds);
    }
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    if (!nullToAbsent || rir != null) {
      map['rir'] = Variable<double>(rir);
    }
    if (!nullToAbsent || targetReps != null) {
      map['target_reps'] = Variable<int>(targetReps);
    }
    if (!nullToAbsent || targetRepsMax != null) {
      map['target_reps_max'] = Variable<int>(targetRepsMax);
    }
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || targetAssistanceKg != null) {
      map['target_assistance_kg'] = Variable<double>(targetAssistanceKg);
    }
    if (!nullToAbsent || targetHoldSeconds != null) {
      map['target_hold_seconds'] = Variable<int>(targetHoldSeconds);
    }
    return map;
  }

  SessionSetsCompanion toCompanion(bool nullToAbsent) {
    return SessionSetsCompanion(
      id: Value(id),
      sessionExerciseId: Value(sessionExerciseId),
      position: Value(position),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      assistanceKg: assistanceKg == null && nullToAbsent
          ? const Value.absent()
          : Value(assistanceKg),
      holdSeconds: holdSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(holdSeconds),
      isCompleted: Value(isCompleted),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      rir: rir == null && nullToAbsent ? const Value.absent() : Value(rir),
      targetReps: targetReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetReps),
      targetRepsMax: targetRepsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(targetRepsMax),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      targetAssistanceKg: targetAssistanceKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetAssistanceKg),
      targetHoldSeconds: targetHoldSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(targetHoldSeconds),
    );
  }

  factory SessionSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSet(
      id: serializer.fromJson<int>(json['id']),
      sessionExerciseId: serializer.fromJson<int>(json['sessionExerciseId']),
      position: serializer.fromJson<int>(json['position']),
      reps: serializer.fromJson<int?>(json['reps']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      assistanceKg: serializer.fromJson<double?>(json['assistanceKg']),
      holdSeconds: serializer.fromJson<int?>(json['holdSeconds']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      rir: serializer.fromJson<double?>(json['rir']),
      targetReps: serializer.fromJson<int?>(json['targetReps']),
      targetRepsMax: serializer.fromJson<int?>(json['targetRepsMax']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      targetAssistanceKg: serializer.fromJson<double?>(
        json['targetAssistanceKg'],
      ),
      targetHoldSeconds: serializer.fromJson<int?>(json['targetHoldSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionExerciseId': serializer.toJson<int>(sessionExerciseId),
      'position': serializer.toJson<int>(position),
      'reps': serializer.toJson<int?>(reps),
      'weightKg': serializer.toJson<double?>(weightKg),
      'assistanceKg': serializer.toJson<double?>(assistanceKg),
      'holdSeconds': serializer.toJson<int?>(holdSeconds),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'rpe': serializer.toJson<double?>(rpe),
      'rir': serializer.toJson<double?>(rir),
      'targetReps': serializer.toJson<int?>(targetReps),
      'targetRepsMax': serializer.toJson<int?>(targetRepsMax),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'targetAssistanceKg': serializer.toJson<double?>(targetAssistanceKg),
      'targetHoldSeconds': serializer.toJson<int?>(targetHoldSeconds),
    };
  }

  SessionSet copyWith({
    int? id,
    int? sessionExerciseId,
    int? position,
    Value<int?> reps = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    Value<double?> assistanceKg = const Value.absent(),
    Value<int?> holdSeconds = const Value.absent(),
    bool? isCompleted,
    Value<double?> rpe = const Value.absent(),
    Value<double?> rir = const Value.absent(),
    Value<int?> targetReps = const Value.absent(),
    Value<int?> targetRepsMax = const Value.absent(),
    Value<double?> targetWeightKg = const Value.absent(),
    Value<double?> targetAssistanceKg = const Value.absent(),
    Value<int?> targetHoldSeconds = const Value.absent(),
  }) => SessionSet(
    id: id ?? this.id,
    sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
    position: position ?? this.position,
    reps: reps.present ? reps.value : this.reps,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    assistanceKg: assistanceKg.present ? assistanceKg.value : this.assistanceKg,
    holdSeconds: holdSeconds.present ? holdSeconds.value : this.holdSeconds,
    isCompleted: isCompleted ?? this.isCompleted,
    rpe: rpe.present ? rpe.value : this.rpe,
    rir: rir.present ? rir.value : this.rir,
    targetReps: targetReps.present ? targetReps.value : this.targetReps,
    targetRepsMax: targetRepsMax.present
        ? targetRepsMax.value
        : this.targetRepsMax,
    targetWeightKg: targetWeightKg.present
        ? targetWeightKg.value
        : this.targetWeightKg,
    targetAssistanceKg: targetAssistanceKg.present
        ? targetAssistanceKg.value
        : this.targetAssistanceKg,
    targetHoldSeconds: targetHoldSeconds.present
        ? targetHoldSeconds.value
        : this.targetHoldSeconds,
  );
  SessionSet copyWithCompanion(SessionSetsCompanion data) {
    return SessionSet(
      id: data.id.present ? data.id.value : this.id,
      sessionExerciseId: data.sessionExerciseId.present
          ? data.sessionExerciseId.value
          : this.sessionExerciseId,
      position: data.position.present ? data.position.value : this.position,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      assistanceKg: data.assistanceKg.present
          ? data.assistanceKg.value
          : this.assistanceKg,
      holdSeconds: data.holdSeconds.present
          ? data.holdSeconds.value
          : this.holdSeconds,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      rir: data.rir.present ? data.rir.value : this.rir,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      targetRepsMax: data.targetRepsMax.present
          ? data.targetRepsMax.value
          : this.targetRepsMax,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetAssistanceKg: data.targetAssistanceKg.present
          ? data.targetAssistanceKg.value
          : this.targetAssistanceKg,
      targetHoldSeconds: data.targetHoldSeconds.present
          ? data.targetHoldSeconds.value
          : this.targetHoldSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSet(')
          ..write('id: $id, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('position: $position, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('assistanceKg: $assistanceKg, ')
          ..write('holdSeconds: $holdSeconds, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rpe: $rpe, ')
          ..write('rir: $rir, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetAssistanceKg: $targetAssistanceKg, ')
          ..write('targetHoldSeconds: $targetHoldSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionExerciseId,
    position,
    reps,
    weightKg,
    assistanceKg,
    holdSeconds,
    isCompleted,
    rpe,
    rir,
    targetReps,
    targetRepsMax,
    targetWeightKg,
    targetAssistanceKg,
    targetHoldSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSet &&
          other.id == this.id &&
          other.sessionExerciseId == this.sessionExerciseId &&
          other.position == this.position &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.assistanceKg == this.assistanceKg &&
          other.holdSeconds == this.holdSeconds &&
          other.isCompleted == this.isCompleted &&
          other.rpe == this.rpe &&
          other.rir == this.rir &&
          other.targetReps == this.targetReps &&
          other.targetRepsMax == this.targetRepsMax &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetAssistanceKg == this.targetAssistanceKg &&
          other.targetHoldSeconds == this.targetHoldSeconds);
}

class SessionSetsCompanion extends UpdateCompanion<SessionSet> {
  final Value<int> id;
  final Value<int> sessionExerciseId;
  final Value<int> position;
  final Value<int?> reps;
  final Value<double?> weightKg;
  final Value<double?> assistanceKg;
  final Value<int?> holdSeconds;
  final Value<bool> isCompleted;
  final Value<double?> rpe;
  final Value<double?> rir;
  final Value<int?> targetReps;
  final Value<int?> targetRepsMax;
  final Value<double?> targetWeightKg;
  final Value<double?> targetAssistanceKg;
  final Value<int?> targetHoldSeconds;
  const SessionSetsCompanion({
    this.id = const Value.absent(),
    this.sessionExerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.assistanceKg = const Value.absent(),
    this.holdSeconds = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rpe = const Value.absent(),
    this.rir = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetAssistanceKg = const Value.absent(),
    this.targetHoldSeconds = const Value.absent(),
  });
  SessionSetsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionExerciseId,
    required int position,
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.assistanceKg = const Value.absent(),
    this.holdSeconds = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rpe = const Value.absent(),
    this.rir = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetRepsMax = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetAssistanceKg = const Value.absent(),
    this.targetHoldSeconds = const Value.absent(),
  }) : sessionExerciseId = Value(sessionExerciseId),
       position = Value(position);
  static Insertable<SessionSet> custom({
    Expression<int>? id,
    Expression<int>? sessionExerciseId,
    Expression<int>? position,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<double>? assistanceKg,
    Expression<int>? holdSeconds,
    Expression<bool>? isCompleted,
    Expression<double>? rpe,
    Expression<double>? rir,
    Expression<int>? targetReps,
    Expression<int>? targetRepsMax,
    Expression<double>? targetWeightKg,
    Expression<double>? targetAssistanceKg,
    Expression<int>? targetHoldSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionExerciseId != null) 'session_exercise_id': sessionExerciseId,
      if (position != null) 'position': position,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (assistanceKg != null) 'assistance_kg': assistanceKg,
      if (holdSeconds != null) 'hold_seconds': holdSeconds,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (rpe != null) 'rpe': rpe,
      if (rir != null) 'rir': rir,
      if (targetReps != null) 'target_reps': targetReps,
      if (targetRepsMax != null) 'target_reps_max': targetRepsMax,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetAssistanceKg != null)
        'target_assistance_kg': targetAssistanceKg,
      if (targetHoldSeconds != null) 'target_hold_seconds': targetHoldSeconds,
    });
  }

  SessionSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionExerciseId,
    Value<int>? position,
    Value<int?>? reps,
    Value<double?>? weightKg,
    Value<double?>? assistanceKg,
    Value<int?>? holdSeconds,
    Value<bool>? isCompleted,
    Value<double?>? rpe,
    Value<double?>? rir,
    Value<int?>? targetReps,
    Value<int?>? targetRepsMax,
    Value<double?>? targetWeightKg,
    Value<double?>? targetAssistanceKg,
    Value<int?>? targetHoldSeconds,
  }) {
    return SessionSetsCompanion(
      id: id ?? this.id,
      sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
      position: position ?? this.position,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      assistanceKg: assistanceKg ?? this.assistanceKg,
      holdSeconds: holdSeconds ?? this.holdSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      rpe: rpe ?? this.rpe,
      rir: rir ?? this.rir,
      targetReps: targetReps ?? this.targetReps,
      targetRepsMax: targetRepsMax ?? this.targetRepsMax,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetAssistanceKg: targetAssistanceKg ?? this.targetAssistanceKg,
      targetHoldSeconds: targetHoldSeconds ?? this.targetHoldSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionExerciseId.present) {
      map['session_exercise_id'] = Variable<int>(sessionExerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (assistanceKg.present) {
      map['assistance_kg'] = Variable<double>(assistanceKg.value);
    }
    if (holdSeconds.present) {
      map['hold_seconds'] = Variable<int>(holdSeconds.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (rir.present) {
      map['rir'] = Variable<double>(rir.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (targetRepsMax.present) {
      map['target_reps_max'] = Variable<int>(targetRepsMax.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetAssistanceKg.present) {
      map['target_assistance_kg'] = Variable<double>(targetAssistanceKg.value);
    }
    if (targetHoldSeconds.present) {
      map['target_hold_seconds'] = Variable<int>(targetHoldSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSetsCompanion(')
          ..write('id: $id, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('position: $position, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('assistanceKg: $assistanceKg, ')
          ..write('holdSeconds: $holdSeconds, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rpe: $rpe, ')
          ..write('rir: $rir, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetRepsMax: $targetRepsMax, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetAssistanceKg: $targetAssistanceKg, ')
          ..write('targetHoldSeconds: $targetHoldSeconds')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bodyweightKgMeta = const VerificationMeta(
    'bodyweightKg',
  );
  @override
  late final GeneratedColumn<double> bodyweightKg = GeneratedColumn<double>(
    'bodyweight_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(bodyweightKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(chestCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(waistCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(hipsCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armCmMeta = const VerificationMeta('armCm');
  @override
  late final GeneratedColumn<double> armCm = GeneratedColumn<double>(
    'arm_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(armCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(thighCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordedAt,
    bodyweightKg,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('bodyweight_kg')) {
      context.handle(
        _bodyweightKgMeta,
        bodyweightKg.isAcceptableOrUnknown(
          data['bodyweight_kg']!,
          _bodyweightKgMeta,
        ),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('arm_cm')) {
      context.handle(
        _armCmMeta,
        armCm.isAcceptableOrUnknown(data['arm_cm']!, _armCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      bodyweightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bodyweight_kg'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      armCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}arm_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurement extends DataClass implements Insertable<BodyMeasurement> {
  final int id;
  final DateTime recordedAt;
  final double? bodyweightKg;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
  const BodyMeasurement({
    required this.id,
    required this.recordedAt,
    this.bodyweightKg,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    if (!nullToAbsent || bodyweightKg != null) {
      map['bodyweight_kg'] = Variable<double>(bodyweightKg);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || armCm != null) {
      map['arm_cm'] = Variable<double>(armCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      recordedAt: Value(recordedAt),
      bodyweightKg: bodyweightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyweightKg),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      armCm: armCm == null && nullToAbsent
          ? const Value.absent()
          : Value(armCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
    );
  }

  factory BodyMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurement(
      id: serializer.fromJson<int>(json['id']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      bodyweightKg: serializer.fromJson<double?>(json['bodyweightKg']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      armCm: serializer.fromJson<double?>(json['armCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'bodyweightKg': serializer.toJson<double?>(bodyweightKg),
      'chestCm': serializer.toJson<double?>(chestCm),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'armCm': serializer.toJson<double?>(armCm),
      'thighCm': serializer.toJson<double?>(thighCm),
    };
  }

  BodyMeasurement copyWith({
    int? id,
    DateTime? recordedAt,
    Value<double?> bodyweightKg = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> armCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
  }) => BodyMeasurement(
    id: id ?? this.id,
    recordedAt: recordedAt ?? this.recordedAt,
    bodyweightKg: bodyweightKg.present ? bodyweightKg.value : this.bodyweightKg,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    armCm: armCm.present ? armCm.value : this.armCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
  );
  BodyMeasurement copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurement(
      id: data.id.present ? data.id.value : this.id,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      bodyweightKg: data.bodyweightKg.present
          ? data.bodyweightKg.value
          : this.bodyweightKg,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      armCm: data.armCm.present ? data.armCm.value : this.armCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurement(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('bodyweightKg: $bodyweightKg, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordedAt,
    bodyweightKg,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurement &&
          other.id == this.id &&
          other.recordedAt == this.recordedAt &&
          other.bodyweightKg == this.bodyweightKg &&
          other.chestCm == this.chestCm &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.armCm == this.armCm &&
          other.thighCm == this.thighCm);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurement> {
  final Value<int> id;
  final Value<DateTime> recordedAt;
  final Value<double?> bodyweightKg;
  final Value<double?> chestCm;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> armCm;
  final Value<double?> thighCm;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.bodyweightKg = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime recordedAt,
    this.bodyweightKg = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
  }) : recordedAt = Value(recordedAt);
  static Insertable<BodyMeasurement> custom({
    Expression<int>? id,
    Expression<DateTime>? recordedAt,
    Expression<double>? bodyweightKg,
    Expression<double>? chestCm,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? armCm,
    Expression<double>? thighCm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (bodyweightKg != null) 'bodyweight_kg': bodyweightKg,
      if (chestCm != null) 'chest_cm': chestCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (armCm != null) 'arm_cm': armCm,
      if (thighCm != null) 'thigh_cm': thighCm,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? recordedAt,
    Value<double?>? bodyweightKg,
    Value<double?>? chestCm,
    Value<double?>? waistCm,
    Value<double?>? hipsCm,
    Value<double?>? armCm,
    Value<double?>? thighCm,
  }) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      recordedAt: recordedAt ?? this.recordedAt,
      bodyweightKg: bodyweightKg ?? this.bodyweightKg,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (bodyweightKg.present) {
      map['bodyweight_kg'] = Variable<double>(bodyweightKg.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (armCm.present) {
      map['arm_cm'] = Variable<double>(armCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('bodyweightKg: $bodyweightKg, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm')
          ..write(')'))
        .toString();
  }
}

class $ProgressPhotosTable extends ProgressPhotos
    with TableInfo<$ProgressPhotosTable, ProgressPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressPhotosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageDataMeta = const VerificationMeta(
    'imageData',
  );
  @override
  late final GeneratedColumn<Uint8List> imageData = GeneratedColumn<Uint8List>(
    'image_data',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('image/jpeg'),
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
    recordedAt,
    localPath,
    imageData,
    mimeType,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('image_data')) {
      context.handle(
        _imageDataMeta,
        imageData.isAcceptableOrUnknown(data['image_data']!, _imageDataMeta),
      );
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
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
  ProgressPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      imageData: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image_data'],
      ),
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $ProgressPhotosTable createAlias(String alias) {
    return $ProgressPhotosTable(attachedDatabase, alias);
  }
}

class ProgressPhoto extends DataClass implements Insertable<ProgressPhoto> {
  final int id;
  final DateTime recordedAt;
  final String localPath;
  final Uint8List? imageData;
  final String mimeType;
  final String notes;
  const ProgressPhoto({
    required this.id,
    required this.recordedAt,
    required this.localPath,
    this.imageData,
    required this.mimeType,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || imageData != null) {
      map['image_data'] = Variable<Uint8List>(imageData);
    }
    map['mime_type'] = Variable<String>(mimeType);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  ProgressPhotosCompanion toCompanion(bool nullToAbsent) {
    return ProgressPhotosCompanion(
      id: Value(id),
      recordedAt: Value(recordedAt),
      localPath: Value(localPath),
      imageData: imageData == null && nullToAbsent
          ? const Value.absent()
          : Value(imageData),
      mimeType: Value(mimeType),
      notes: Value(notes),
    );
  }

  factory ProgressPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressPhoto(
      id: serializer.fromJson<int>(json['id']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      localPath: serializer.fromJson<String>(json['localPath']),
      imageData: serializer.fromJson<Uint8List?>(json['imageData']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'localPath': serializer.toJson<String>(localPath),
      'imageData': serializer.toJson<Uint8List?>(imageData),
      'mimeType': serializer.toJson<String>(mimeType),
      'notes': serializer.toJson<String>(notes),
    };
  }

  ProgressPhoto copyWith({
    int? id,
    DateTime? recordedAt,
    String? localPath,
    Value<Uint8List?> imageData = const Value.absent(),
    String? mimeType,
    String? notes,
  }) => ProgressPhoto(
    id: id ?? this.id,
    recordedAt: recordedAt ?? this.recordedAt,
    localPath: localPath ?? this.localPath,
    imageData: imageData.present ? imageData.value : this.imageData,
    mimeType: mimeType ?? this.mimeType,
    notes: notes ?? this.notes,
  );
  ProgressPhoto copyWithCompanion(ProgressPhotosCompanion data) {
    return ProgressPhoto(
      id: data.id.present ? data.id.value : this.id,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      imageData: data.imageData.present ? data.imageData.value : this.imageData,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhoto(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('localPath: $localPath, ')
          ..write('imageData: $imageData, ')
          ..write('mimeType: $mimeType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordedAt,
    localPath,
    $driftBlobEquality.hash(imageData),
    mimeType,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressPhoto &&
          other.id == this.id &&
          other.recordedAt == this.recordedAt &&
          other.localPath == this.localPath &&
          $driftBlobEquality.equals(other.imageData, this.imageData) &&
          other.mimeType == this.mimeType &&
          other.notes == this.notes);
}

class ProgressPhotosCompanion extends UpdateCompanion<ProgressPhoto> {
  final Value<int> id;
  final Value<DateTime> recordedAt;
  final Value<String> localPath;
  final Value<Uint8List?> imageData;
  final Value<String> mimeType;
  final Value<String> notes;
  const ProgressPhotosCompanion({
    this.id = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.localPath = const Value.absent(),
    this.imageData = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.notes = const Value.absent(),
  });
  ProgressPhotosCompanion.insert({
    this.id = const Value.absent(),
    required DateTime recordedAt,
    required String localPath,
    this.imageData = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.notes = const Value.absent(),
  }) : recordedAt = Value(recordedAt),
       localPath = Value(localPath);
  static Insertable<ProgressPhoto> custom({
    Expression<int>? id,
    Expression<DateTime>? recordedAt,
    Expression<String>? localPath,
    Expression<Uint8List>? imageData,
    Expression<String>? mimeType,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (localPath != null) 'local_path': localPath,
      if (imageData != null) 'image_data': imageData,
      if (mimeType != null) 'mime_type': mimeType,
      if (notes != null) 'notes': notes,
    });
  }

  ProgressPhotosCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? recordedAt,
    Value<String>? localPath,
    Value<Uint8List?>? imageData,
    Value<String>? mimeType,
    Value<String>? notes,
  }) {
    return ProgressPhotosCompanion(
      id: id ?? this.id,
      recordedAt: recordedAt ?? this.recordedAt,
      localPath: localPath ?? this.localPath,
      imageData: imageData ?? this.imageData,
      mimeType: mimeType ?? this.mimeType,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (imageData.present) {
      map['image_data'] = Variable<Uint8List>(imageData.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhotosCompanion(')
          ..write('id: $id, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('localPath: $localPath, ')
          ..write('imageData: $imageData, ')
          ..write('mimeType: $mimeType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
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
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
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
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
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

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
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
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelAttemptsTable extends LevelAttempts
    with TableInfo<$LevelAttemptsTable, LevelAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelAttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelNumberMeta = const VerificationMeta(
    'levelNumber',
  );
  @override
  late final GeneratedColumn<int> levelNumber = GeneratedColumn<int>(
    'level_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelVersionMeta = const VerificationMeta(
    'levelVersion',
  );
  @override
  late final GeneratedColumn<int> levelVersion = GeneratedColumn<int>(
    'level_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPassedMeta = const VerificationMeta(
    'isPassed',
  );
  @override
  late final GeneratedColumn<bool> isPassed = GeneratedColumn<bool>(
    'is_passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_passed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isAbandonedMeta = const VerificationMeta(
    'isAbandoned',
  );
  @override
  late final GeneratedColumn<bool> isAbandoned = GeneratedColumn<bool>(
    'is_abandoned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_abandoned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _evaluationNotesMeta = const VerificationMeta(
    'evaluationNotes',
  );
  @override
  late final GeneratedColumn<String> evaluationNotes = GeneratedColumn<String>(
    'evaluation_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    levelId,
    levelNumber,
    levelVersion,
    sessionId,
    startedAt,
    completedAt,
    isPassed,
    isAbandoned,
    evaluationNotes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('level_number')) {
      context.handle(
        _levelNumberMeta,
        levelNumber.isAcceptableOrUnknown(
          data['level_number']!,
          _levelNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelNumberMeta);
    }
    if (data.containsKey('level_version')) {
      context.handle(
        _levelVersionMeta,
        levelVersion.isAcceptableOrUnknown(
          data['level_version']!,
          _levelVersionMeta,
        ),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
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
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_passed')) {
      context.handle(
        _isPassedMeta,
        isPassed.isAcceptableOrUnknown(data['is_passed']!, _isPassedMeta),
      );
    }
    if (data.containsKey('is_abandoned')) {
      context.handle(
        _isAbandonedMeta,
        isAbandoned.isAcceptableOrUnknown(
          data['is_abandoned']!,
          _isAbandonedMeta,
        ),
      );
    }
    if (data.containsKey('evaluation_notes')) {
      context.handle(
        _evaluationNotesMeta,
        evaluationNotes.isAcceptableOrUnknown(
          data['evaluation_notes']!,
          _evaluationNotesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LevelAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      levelNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_number'],
      )!,
      levelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_version'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      isPassed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_passed'],
      )!,
      isAbandoned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_abandoned'],
      )!,
      evaluationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evaluation_notes'],
      )!,
    );
  }

  @override
  $LevelAttemptsTable createAlias(String alias) {
    return $LevelAttemptsTable(attachedDatabase, alias);
  }
}

class LevelAttempt extends DataClass implements Insertable<LevelAttempt> {
  final int id;
  final String trackId;
  final String levelId;
  final int levelNumber;
  final int levelVersion;
  final int? sessionId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final bool isPassed;
  final bool isAbandoned;
  final String evaluationNotes;
  const LevelAttempt({
    required this.id,
    required this.trackId,
    required this.levelId,
    required this.levelNumber,
    required this.levelVersion,
    this.sessionId,
    required this.startedAt,
    this.completedAt,
    required this.isPassed,
    required this.isAbandoned,
    required this.evaluationNotes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<String>(trackId);
    map['level_id'] = Variable<String>(levelId);
    map['level_number'] = Variable<int>(levelNumber);
    map['level_version'] = Variable<int>(levelVersion);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['is_passed'] = Variable<bool>(isPassed);
    map['is_abandoned'] = Variable<bool>(isAbandoned);
    map['evaluation_notes'] = Variable<String>(evaluationNotes);
    return map;
  }

  LevelAttemptsCompanion toCompanion(bool nullToAbsent) {
    return LevelAttemptsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      levelId: Value(levelId),
      levelNumber: Value(levelNumber),
      levelVersion: Value(levelVersion),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      isPassed: Value(isPassed),
      isAbandoned: Value(isAbandoned),
      evaluationNotes: Value(evaluationNotes),
    );
  }

  factory LevelAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelAttempt(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<String>(json['trackId']),
      levelId: serializer.fromJson<String>(json['levelId']),
      levelNumber: serializer.fromJson<int>(json['levelNumber']),
      levelVersion: serializer.fromJson<int>(json['levelVersion']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      isPassed: serializer.fromJson<bool>(json['isPassed']),
      isAbandoned: serializer.fromJson<bool>(json['isAbandoned']),
      evaluationNotes: serializer.fromJson<String>(json['evaluationNotes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<String>(trackId),
      'levelId': serializer.toJson<String>(levelId),
      'levelNumber': serializer.toJson<int>(levelNumber),
      'levelVersion': serializer.toJson<int>(levelVersion),
      'sessionId': serializer.toJson<int?>(sessionId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'isPassed': serializer.toJson<bool>(isPassed),
      'isAbandoned': serializer.toJson<bool>(isAbandoned),
      'evaluationNotes': serializer.toJson<String>(evaluationNotes),
    };
  }

  LevelAttempt copyWith({
    int? id,
    String? trackId,
    String? levelId,
    int? levelNumber,
    int? levelVersion,
    Value<int?> sessionId = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    bool? isPassed,
    bool? isAbandoned,
    String? evaluationNotes,
  }) => LevelAttempt(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    levelId: levelId ?? this.levelId,
    levelNumber: levelNumber ?? this.levelNumber,
    levelVersion: levelVersion ?? this.levelVersion,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    isPassed: isPassed ?? this.isPassed,
    isAbandoned: isAbandoned ?? this.isAbandoned,
    evaluationNotes: evaluationNotes ?? this.evaluationNotes,
  );
  LevelAttempt copyWithCompanion(LevelAttemptsCompanion data) {
    return LevelAttempt(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      levelNumber: data.levelNumber.present
          ? data.levelNumber.value
          : this.levelNumber,
      levelVersion: data.levelVersion.present
          ? data.levelVersion.value
          : this.levelVersion,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      isPassed: data.isPassed.present ? data.isPassed.value : this.isPassed,
      isAbandoned: data.isAbandoned.present
          ? data.isAbandoned.value
          : this.isAbandoned,
      evaluationNotes: data.evaluationNotes.present
          ? data.evaluationNotes.value
          : this.evaluationNotes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelAttempt(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('levelId: $levelId, ')
          ..write('levelNumber: $levelNumber, ')
          ..write('levelVersion: $levelVersion, ')
          ..write('sessionId: $sessionId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('isPassed: $isPassed, ')
          ..write('isAbandoned: $isAbandoned, ')
          ..write('evaluationNotes: $evaluationNotes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackId,
    levelId,
    levelNumber,
    levelVersion,
    sessionId,
    startedAt,
    completedAt,
    isPassed,
    isAbandoned,
    evaluationNotes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelAttempt &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.levelId == this.levelId &&
          other.levelNumber == this.levelNumber &&
          other.levelVersion == this.levelVersion &&
          other.sessionId == this.sessionId &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.isPassed == this.isPassed &&
          other.isAbandoned == this.isAbandoned &&
          other.evaluationNotes == this.evaluationNotes);
}

class LevelAttemptsCompanion extends UpdateCompanion<LevelAttempt> {
  final Value<int> id;
  final Value<String> trackId;
  final Value<String> levelId;
  final Value<int> levelNumber;
  final Value<int> levelVersion;
  final Value<int?> sessionId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<bool> isPassed;
  final Value<bool> isAbandoned;
  final Value<String> evaluationNotes;
  const LevelAttemptsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.levelId = const Value.absent(),
    this.levelNumber = const Value.absent(),
    this.levelVersion = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.isAbandoned = const Value.absent(),
    this.evaluationNotes = const Value.absent(),
  });
  LevelAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String trackId,
    required String levelId,
    required int levelNumber,
    this.levelVersion = const Value.absent(),
    this.sessionId = const Value.absent(),
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.isAbandoned = const Value.absent(),
    this.evaluationNotes = const Value.absent(),
  }) : trackId = Value(trackId),
       levelId = Value(levelId),
       levelNumber = Value(levelNumber),
       startedAt = Value(startedAt);
  static Insertable<LevelAttempt> custom({
    Expression<int>? id,
    Expression<String>? trackId,
    Expression<String>? levelId,
    Expression<int>? levelNumber,
    Expression<int>? levelVersion,
    Expression<int>? sessionId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<bool>? isPassed,
    Expression<bool>? isAbandoned,
    Expression<String>? evaluationNotes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (levelId != null) 'level_id': levelId,
      if (levelNumber != null) 'level_number': levelNumber,
      if (levelVersion != null) 'level_version': levelVersion,
      if (sessionId != null) 'session_id': sessionId,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (isPassed != null) 'is_passed': isPassed,
      if (isAbandoned != null) 'is_abandoned': isAbandoned,
      if (evaluationNotes != null) 'evaluation_notes': evaluationNotes,
    });
  }

  LevelAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? trackId,
    Value<String>? levelId,
    Value<int>? levelNumber,
    Value<int>? levelVersion,
    Value<int?>? sessionId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<bool>? isPassed,
    Value<bool>? isAbandoned,
    Value<String>? evaluationNotes,
  }) {
    return LevelAttemptsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      levelId: levelId ?? this.levelId,
      levelNumber: levelNumber ?? this.levelNumber,
      levelVersion: levelVersion ?? this.levelVersion,
      sessionId: sessionId ?? this.sessionId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      isPassed: isPassed ?? this.isPassed,
      isAbandoned: isAbandoned ?? this.isAbandoned,
      evaluationNotes: evaluationNotes ?? this.evaluationNotes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (levelNumber.present) {
      map['level_number'] = Variable<int>(levelNumber.value);
    }
    if (levelVersion.present) {
      map['level_version'] = Variable<int>(levelVersion.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (isPassed.present) {
      map['is_passed'] = Variable<bool>(isPassed.value);
    }
    if (isAbandoned.present) {
      map['is_abandoned'] = Variable<bool>(isAbandoned.value);
    }
    if (evaluationNotes.present) {
      map['evaluation_notes'] = Variable<String>(evaluationNotes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('levelId: $levelId, ')
          ..write('levelNumber: $levelNumber, ')
          ..write('levelVersion: $levelVersion, ')
          ..write('sessionId: $sessionId, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('isPassed: $isPassed, ')
          ..write('isAbandoned: $isAbandoned, ')
          ..write('evaluationNotes: $evaluationNotes')
          ..write(')'))
        .toString();
  }
}

class $LevelProgressRecordsTable extends LevelProgressRecords
    with TableInfo<$LevelProgressRecordsTable, LevelProgressRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelProgressRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelNumberMeta = const VerificationMeta(
    'levelNumber',
  );
  @override
  late final GeneratedColumn<int> levelNumber = GeneratedColumn<int>(
    'level_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isUnlockedMeta = const VerificationMeta(
    'isUnlocked',
  );
  @override
  late final GeneratedColumn<bool> isUnlocked = GeneratedColumn<bool>(
    'is_unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPassedMeta = const VerificationMeta(
    'isPassed',
  );
  @override
  late final GeneratedColumn<bool> isPassed = GeneratedColumn<bool>(
    'is_passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_passed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passedAtMeta = const VerificationMeta(
    'passedAt',
  );
  @override
  late final GeneratedColumn<DateTime> passedAt = GeneratedColumn<DateTime>(
    'passed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsCountMeta = const VerificationMeta(
    'attemptsCount',
  );
  @override
  late final GeneratedColumn<int> attemptsCount = GeneratedColumn<int>(
    'attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestAttemptIdMeta = const VerificationMeta(
    'bestAttemptId',
  );
  @override
  late final GeneratedColumn<int> bestAttemptId = GeneratedColumn<int>(
    'best_attempt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionStatusMeta = const VerificationMeta(
    'completionStatus',
  );
  @override
  late final GeneratedColumn<String> completionStatus = GeneratedColumn<String>(
    'completion_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('locked'),
  );
  static const VerificationMeta _autoSkippedByAttemptIdMeta =
      const VerificationMeta('autoSkippedByAttemptId');
  @override
  late final GeneratedColumn<int> autoSkippedByAttemptId = GeneratedColumn<int>(
    'auto_skipped_by_attempt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoSkippedBySessionIdMeta =
      const VerificationMeta('autoSkippedBySessionId');
  @override
  late final GeneratedColumn<int> autoSkippedBySessionId = GeneratedColumn<int>(
    'auto_skipped_by_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoSkipReasonMeta = const VerificationMeta(
    'autoSkipReason',
  );
  @override
  late final GeneratedColumn<String> autoSkipReason = GeneratedColumn<String>(
    'auto_skip_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    levelId,
    levelNumber,
    isUnlocked,
    isPassed,
    unlockedAt,
    passedAt,
    attemptsCount,
    bestAttemptId,
    completionStatus,
    autoSkippedByAttemptId,
    autoSkippedBySessionId,
    autoSkipReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_progress_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelProgressRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('level_number')) {
      context.handle(
        _levelNumberMeta,
        levelNumber.isAcceptableOrUnknown(
          data['level_number']!,
          _levelNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelNumberMeta);
    }
    if (data.containsKey('is_unlocked')) {
      context.handle(
        _isUnlockedMeta,
        isUnlocked.isAcceptableOrUnknown(data['is_unlocked']!, _isUnlockedMeta),
      );
    }
    if (data.containsKey('is_passed')) {
      context.handle(
        _isPassedMeta,
        isPassed.isAcceptableOrUnknown(data['is_passed']!, _isPassedMeta),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    if (data.containsKey('passed_at')) {
      context.handle(
        _passedAtMeta,
        passedAt.isAcceptableOrUnknown(data['passed_at']!, _passedAtMeta),
      );
    }
    if (data.containsKey('attempts_count')) {
      context.handle(
        _attemptsCountMeta,
        attemptsCount.isAcceptableOrUnknown(
          data['attempts_count']!,
          _attemptsCountMeta,
        ),
      );
    }
    if (data.containsKey('best_attempt_id')) {
      context.handle(
        _bestAttemptIdMeta,
        bestAttemptId.isAcceptableOrUnknown(
          data['best_attempt_id']!,
          _bestAttemptIdMeta,
        ),
      );
    }
    if (data.containsKey('completion_status')) {
      context.handle(
        _completionStatusMeta,
        completionStatus.isAcceptableOrUnknown(
          data['completion_status']!,
          _completionStatusMeta,
        ),
      );
    }
    if (data.containsKey('auto_skipped_by_attempt_id')) {
      context.handle(
        _autoSkippedByAttemptIdMeta,
        autoSkippedByAttemptId.isAcceptableOrUnknown(
          data['auto_skipped_by_attempt_id']!,
          _autoSkippedByAttemptIdMeta,
        ),
      );
    }
    if (data.containsKey('auto_skipped_by_session_id')) {
      context.handle(
        _autoSkippedBySessionIdMeta,
        autoSkippedBySessionId.isAcceptableOrUnknown(
          data['auto_skipped_by_session_id']!,
          _autoSkippedBySessionIdMeta,
        ),
      );
    }
    if (data.containsKey('auto_skip_reason')) {
      context.handle(
        _autoSkipReasonMeta,
        autoSkipReason.isAcceptableOrUnknown(
          data['auto_skip_reason']!,
          _autoSkipReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, levelId};
  @override
  LevelProgressRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelProgressRecord(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      levelNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_number'],
      )!,
      isUnlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unlocked'],
      )!,
      isPassed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_passed'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      ),
      passedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}passed_at'],
      ),
      attemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts_count'],
      )!,
      bestAttemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_attempt_id'],
      ),
      completionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_status'],
      )!,
      autoSkippedByAttemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_skipped_by_attempt_id'],
      ),
      autoSkippedBySessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_skipped_by_session_id'],
      ),
      autoSkipReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_skip_reason'],
      ),
    );
  }

  @override
  $LevelProgressRecordsTable createAlias(String alias) {
    return $LevelProgressRecordsTable(attachedDatabase, alias);
  }
}

class LevelProgressRecord extends DataClass
    implements Insertable<LevelProgressRecord> {
  final String trackId;
  final String levelId;
  final int levelNumber;
  final bool isUnlocked;
  final bool isPassed;
  final DateTime? unlockedAt;
  final DateTime? passedAt;
  final int attemptsCount;
  final int? bestAttemptId;
  final String completionStatus;
  final int? autoSkippedByAttemptId;
  final int? autoSkippedBySessionId;
  final String? autoSkipReason;
  const LevelProgressRecord({
    required this.trackId,
    required this.levelId,
    required this.levelNumber,
    required this.isUnlocked,
    required this.isPassed,
    this.unlockedAt,
    this.passedAt,
    required this.attemptsCount,
    this.bestAttemptId,
    required this.completionStatus,
    this.autoSkippedByAttemptId,
    this.autoSkippedBySessionId,
    this.autoSkipReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['level_id'] = Variable<String>(levelId);
    map['level_number'] = Variable<int>(levelNumber);
    map['is_unlocked'] = Variable<bool>(isUnlocked);
    map['is_passed'] = Variable<bool>(isPassed);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    }
    if (!nullToAbsent || passedAt != null) {
      map['passed_at'] = Variable<DateTime>(passedAt);
    }
    map['attempts_count'] = Variable<int>(attemptsCount);
    if (!nullToAbsent || bestAttemptId != null) {
      map['best_attempt_id'] = Variable<int>(bestAttemptId);
    }
    map['completion_status'] = Variable<String>(completionStatus);
    if (!nullToAbsent || autoSkippedByAttemptId != null) {
      map['auto_skipped_by_attempt_id'] = Variable<int>(autoSkippedByAttemptId);
    }
    if (!nullToAbsent || autoSkippedBySessionId != null) {
      map['auto_skipped_by_session_id'] = Variable<int>(autoSkippedBySessionId);
    }
    if (!nullToAbsent || autoSkipReason != null) {
      map['auto_skip_reason'] = Variable<String>(autoSkipReason);
    }
    return map;
  }

  LevelProgressRecordsCompanion toCompanion(bool nullToAbsent) {
    return LevelProgressRecordsCompanion(
      trackId: Value(trackId),
      levelId: Value(levelId),
      levelNumber: Value(levelNumber),
      isUnlocked: Value(isUnlocked),
      isPassed: Value(isPassed),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      passedAt: passedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(passedAt),
      attemptsCount: Value(attemptsCount),
      bestAttemptId: bestAttemptId == null && nullToAbsent
          ? const Value.absent()
          : Value(bestAttemptId),
      completionStatus: Value(completionStatus),
      autoSkippedByAttemptId: autoSkippedByAttemptId == null && nullToAbsent
          ? const Value.absent()
          : Value(autoSkippedByAttemptId),
      autoSkippedBySessionId: autoSkippedBySessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(autoSkippedBySessionId),
      autoSkipReason: autoSkipReason == null && nullToAbsent
          ? const Value.absent()
          : Value(autoSkipReason),
    );
  }

  factory LevelProgressRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelProgressRecord(
      trackId: serializer.fromJson<String>(json['trackId']),
      levelId: serializer.fromJson<String>(json['levelId']),
      levelNumber: serializer.fromJson<int>(json['levelNumber']),
      isUnlocked: serializer.fromJson<bool>(json['isUnlocked']),
      isPassed: serializer.fromJson<bool>(json['isPassed']),
      unlockedAt: serializer.fromJson<DateTime?>(json['unlockedAt']),
      passedAt: serializer.fromJson<DateTime?>(json['passedAt']),
      attemptsCount: serializer.fromJson<int>(json['attemptsCount']),
      bestAttemptId: serializer.fromJson<int?>(json['bestAttemptId']),
      completionStatus: serializer.fromJson<String>(json['completionStatus']),
      autoSkippedByAttemptId: serializer.fromJson<int?>(
        json['autoSkippedByAttemptId'],
      ),
      autoSkippedBySessionId: serializer.fromJson<int?>(
        json['autoSkippedBySessionId'],
      ),
      autoSkipReason: serializer.fromJson<String?>(json['autoSkipReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'levelId': serializer.toJson<String>(levelId),
      'levelNumber': serializer.toJson<int>(levelNumber),
      'isUnlocked': serializer.toJson<bool>(isUnlocked),
      'isPassed': serializer.toJson<bool>(isPassed),
      'unlockedAt': serializer.toJson<DateTime?>(unlockedAt),
      'passedAt': serializer.toJson<DateTime?>(passedAt),
      'attemptsCount': serializer.toJson<int>(attemptsCount),
      'bestAttemptId': serializer.toJson<int?>(bestAttemptId),
      'completionStatus': serializer.toJson<String>(completionStatus),
      'autoSkippedByAttemptId': serializer.toJson<int?>(autoSkippedByAttemptId),
      'autoSkippedBySessionId': serializer.toJson<int?>(autoSkippedBySessionId),
      'autoSkipReason': serializer.toJson<String?>(autoSkipReason),
    };
  }

  LevelProgressRecord copyWith({
    String? trackId,
    String? levelId,
    int? levelNumber,
    bool? isUnlocked,
    bool? isPassed,
    Value<DateTime?> unlockedAt = const Value.absent(),
    Value<DateTime?> passedAt = const Value.absent(),
    int? attemptsCount,
    Value<int?> bestAttemptId = const Value.absent(),
    String? completionStatus,
    Value<int?> autoSkippedByAttemptId = const Value.absent(),
    Value<int?> autoSkippedBySessionId = const Value.absent(),
    Value<String?> autoSkipReason = const Value.absent(),
  }) => LevelProgressRecord(
    trackId: trackId ?? this.trackId,
    levelId: levelId ?? this.levelId,
    levelNumber: levelNumber ?? this.levelNumber,
    isUnlocked: isUnlocked ?? this.isUnlocked,
    isPassed: isPassed ?? this.isPassed,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
    passedAt: passedAt.present ? passedAt.value : this.passedAt,
    attemptsCount: attemptsCount ?? this.attemptsCount,
    bestAttemptId: bestAttemptId.present
        ? bestAttemptId.value
        : this.bestAttemptId,
    completionStatus: completionStatus ?? this.completionStatus,
    autoSkippedByAttemptId: autoSkippedByAttemptId.present
        ? autoSkippedByAttemptId.value
        : this.autoSkippedByAttemptId,
    autoSkippedBySessionId: autoSkippedBySessionId.present
        ? autoSkippedBySessionId.value
        : this.autoSkippedBySessionId,
    autoSkipReason: autoSkipReason.present
        ? autoSkipReason.value
        : this.autoSkipReason,
  );
  LevelProgressRecord copyWithCompanion(LevelProgressRecordsCompanion data) {
    return LevelProgressRecord(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      levelNumber: data.levelNumber.present
          ? data.levelNumber.value
          : this.levelNumber,
      isUnlocked: data.isUnlocked.present
          ? data.isUnlocked.value
          : this.isUnlocked,
      isPassed: data.isPassed.present ? data.isPassed.value : this.isPassed,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      passedAt: data.passedAt.present ? data.passedAt.value : this.passedAt,
      attemptsCount: data.attemptsCount.present
          ? data.attemptsCount.value
          : this.attemptsCount,
      bestAttemptId: data.bestAttemptId.present
          ? data.bestAttemptId.value
          : this.bestAttemptId,
      completionStatus: data.completionStatus.present
          ? data.completionStatus.value
          : this.completionStatus,
      autoSkippedByAttemptId: data.autoSkippedByAttemptId.present
          ? data.autoSkippedByAttemptId.value
          : this.autoSkippedByAttemptId,
      autoSkippedBySessionId: data.autoSkippedBySessionId.present
          ? data.autoSkippedBySessionId.value
          : this.autoSkippedBySessionId,
      autoSkipReason: data.autoSkipReason.present
          ? data.autoSkipReason.value
          : this.autoSkipReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressRecord(')
          ..write('trackId: $trackId, ')
          ..write('levelId: $levelId, ')
          ..write('levelNumber: $levelNumber, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('isPassed: $isPassed, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('passedAt: $passedAt, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('bestAttemptId: $bestAttemptId, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('autoSkippedByAttemptId: $autoSkippedByAttemptId, ')
          ..write('autoSkippedBySessionId: $autoSkippedBySessionId, ')
          ..write('autoSkipReason: $autoSkipReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    trackId,
    levelId,
    levelNumber,
    isUnlocked,
    isPassed,
    unlockedAt,
    passedAt,
    attemptsCount,
    bestAttemptId,
    completionStatus,
    autoSkippedByAttemptId,
    autoSkippedBySessionId,
    autoSkipReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelProgressRecord &&
          other.trackId == this.trackId &&
          other.levelId == this.levelId &&
          other.levelNumber == this.levelNumber &&
          other.isUnlocked == this.isUnlocked &&
          other.isPassed == this.isPassed &&
          other.unlockedAt == this.unlockedAt &&
          other.passedAt == this.passedAt &&
          other.attemptsCount == this.attemptsCount &&
          other.bestAttemptId == this.bestAttemptId &&
          other.completionStatus == this.completionStatus &&
          other.autoSkippedByAttemptId == this.autoSkippedByAttemptId &&
          other.autoSkippedBySessionId == this.autoSkippedBySessionId &&
          other.autoSkipReason == this.autoSkipReason);
}

class LevelProgressRecordsCompanion
    extends UpdateCompanion<LevelProgressRecord> {
  final Value<String> trackId;
  final Value<String> levelId;
  final Value<int> levelNumber;
  final Value<bool> isUnlocked;
  final Value<bool> isPassed;
  final Value<DateTime?> unlockedAt;
  final Value<DateTime?> passedAt;
  final Value<int> attemptsCount;
  final Value<int?> bestAttemptId;
  final Value<String> completionStatus;
  final Value<int?> autoSkippedByAttemptId;
  final Value<int?> autoSkippedBySessionId;
  final Value<String?> autoSkipReason;
  final Value<int> rowid;
  const LevelProgressRecordsCompanion({
    this.trackId = const Value.absent(),
    this.levelId = const Value.absent(),
    this.levelNumber = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.passedAt = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.bestAttemptId = const Value.absent(),
    this.completionStatus = const Value.absent(),
    this.autoSkippedByAttemptId = const Value.absent(),
    this.autoSkippedBySessionId = const Value.absent(),
    this.autoSkipReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelProgressRecordsCompanion.insert({
    required String trackId,
    required String levelId,
    required int levelNumber,
    this.isUnlocked = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.passedAt = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.bestAttemptId = const Value.absent(),
    this.completionStatus = const Value.absent(),
    this.autoSkippedByAttemptId = const Value.absent(),
    this.autoSkippedBySessionId = const Value.absent(),
    this.autoSkipReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       levelId = Value(levelId),
       levelNumber = Value(levelNumber);
  static Insertable<LevelProgressRecord> custom({
    Expression<String>? trackId,
    Expression<String>? levelId,
    Expression<int>? levelNumber,
    Expression<bool>? isUnlocked,
    Expression<bool>? isPassed,
    Expression<DateTime>? unlockedAt,
    Expression<DateTime>? passedAt,
    Expression<int>? attemptsCount,
    Expression<int>? bestAttemptId,
    Expression<String>? completionStatus,
    Expression<int>? autoSkippedByAttemptId,
    Expression<int>? autoSkippedBySessionId,
    Expression<String>? autoSkipReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (levelId != null) 'level_id': levelId,
      if (levelNumber != null) 'level_number': levelNumber,
      if (isUnlocked != null) 'is_unlocked': isUnlocked,
      if (isPassed != null) 'is_passed': isPassed,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (passedAt != null) 'passed_at': passedAt,
      if (attemptsCount != null) 'attempts_count': attemptsCount,
      if (bestAttemptId != null) 'best_attempt_id': bestAttemptId,
      if (completionStatus != null) 'completion_status': completionStatus,
      if (autoSkippedByAttemptId != null)
        'auto_skipped_by_attempt_id': autoSkippedByAttemptId,
      if (autoSkippedBySessionId != null)
        'auto_skipped_by_session_id': autoSkippedBySessionId,
      if (autoSkipReason != null) 'auto_skip_reason': autoSkipReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelProgressRecordsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? levelId,
    Value<int>? levelNumber,
    Value<bool>? isUnlocked,
    Value<bool>? isPassed,
    Value<DateTime?>? unlockedAt,
    Value<DateTime?>? passedAt,
    Value<int>? attemptsCount,
    Value<int?>? bestAttemptId,
    Value<String>? completionStatus,
    Value<int?>? autoSkippedByAttemptId,
    Value<int?>? autoSkippedBySessionId,
    Value<String?>? autoSkipReason,
    Value<int>? rowid,
  }) {
    return LevelProgressRecordsCompanion(
      trackId: trackId ?? this.trackId,
      levelId: levelId ?? this.levelId,
      levelNumber: levelNumber ?? this.levelNumber,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isPassed: isPassed ?? this.isPassed,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      passedAt: passedAt ?? this.passedAt,
      attemptsCount: attemptsCount ?? this.attemptsCount,
      bestAttemptId: bestAttemptId ?? this.bestAttemptId,
      completionStatus: completionStatus ?? this.completionStatus,
      autoSkippedByAttemptId:
          autoSkippedByAttemptId ?? this.autoSkippedByAttemptId,
      autoSkippedBySessionId:
          autoSkippedBySessionId ?? this.autoSkippedBySessionId,
      autoSkipReason: autoSkipReason ?? this.autoSkipReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (levelNumber.present) {
      map['level_number'] = Variable<int>(levelNumber.value);
    }
    if (isUnlocked.present) {
      map['is_unlocked'] = Variable<bool>(isUnlocked.value);
    }
    if (isPassed.present) {
      map['is_passed'] = Variable<bool>(isPassed.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (passedAt.present) {
      map['passed_at'] = Variable<DateTime>(passedAt.value);
    }
    if (attemptsCount.present) {
      map['attempts_count'] = Variable<int>(attemptsCount.value);
    }
    if (bestAttemptId.present) {
      map['best_attempt_id'] = Variable<int>(bestAttemptId.value);
    }
    if (completionStatus.present) {
      map['completion_status'] = Variable<String>(completionStatus.value);
    }
    if (autoSkippedByAttemptId.present) {
      map['auto_skipped_by_attempt_id'] = Variable<int>(
        autoSkippedByAttemptId.value,
      );
    }
    if (autoSkippedBySessionId.present) {
      map['auto_skipped_by_session_id'] = Variable<int>(
        autoSkippedBySessionId.value,
      );
    }
    if (autoSkipReason.present) {
      map['auto_skip_reason'] = Variable<String>(autoSkipReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressRecordsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('levelId: $levelId, ')
          ..write('levelNumber: $levelNumber, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('isPassed: $isPassed, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('passedAt: $passedAt, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('bestAttemptId: $bestAttemptId, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('autoSkippedByAttemptId: $autoSkippedByAttemptId, ')
          ..write('autoSkippedBySessionId: $autoSkippedBySessionId, ')
          ..write('autoSkipReason: $autoSkipReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackMetadataRecordsTable extends TrackMetadataRecords
    with TableInfo<$TrackMetadataRecordsTable, TrackMetadataRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackMetadataRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastImportedAtMeta = const VerificationMeta(
    'lastImportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastImportedAt =
      GeneratedColumn<DateTime>(
        'last_imported_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    version,
    contentHash,
    lastImportedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_metadata_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackMetadataRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('last_imported_at')) {
      context.handle(
        _lastImportedAtMeta,
        lastImportedAt.isAcceptableOrUnknown(
          data['last_imported_at']!,
          _lastImportedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastImportedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  TrackMetadataRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackMetadataRecord(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      lastImportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_imported_at'],
      )!,
    );
  }

  @override
  $TrackMetadataRecordsTable createAlias(String alias) {
    return $TrackMetadataRecordsTable(attachedDatabase, alias);
  }
}

class TrackMetadataRecord extends DataClass
    implements Insertable<TrackMetadataRecord> {
  final String trackId;
  final int version;
  final String contentHash;
  final DateTime lastImportedAt;
  const TrackMetadataRecord({
    required this.trackId,
    required this.version,
    required this.contentHash,
    required this.lastImportedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['version'] = Variable<int>(version);
    map['content_hash'] = Variable<String>(contentHash);
    map['last_imported_at'] = Variable<DateTime>(lastImportedAt);
    return map;
  }

  TrackMetadataRecordsCompanion toCompanion(bool nullToAbsent) {
    return TrackMetadataRecordsCompanion(
      trackId: Value(trackId),
      version: Value(version),
      contentHash: Value(contentHash),
      lastImportedAt: Value(lastImportedAt),
    );
  }

  factory TrackMetadataRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackMetadataRecord(
      trackId: serializer.fromJson<String>(json['trackId']),
      version: serializer.fromJson<int>(json['version']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      lastImportedAt: serializer.fromJson<DateTime>(json['lastImportedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trackId': serializer.toJson<String>(trackId),
      'version': serializer.toJson<int>(version),
      'contentHash': serializer.toJson<String>(contentHash),
      'lastImportedAt': serializer.toJson<DateTime>(lastImportedAt),
    };
  }

  TrackMetadataRecord copyWith({
    String? trackId,
    int? version,
    String? contentHash,
    DateTime? lastImportedAt,
  }) => TrackMetadataRecord(
    trackId: trackId ?? this.trackId,
    version: version ?? this.version,
    contentHash: contentHash ?? this.contentHash,
    lastImportedAt: lastImportedAt ?? this.lastImportedAt,
  );
  TrackMetadataRecord copyWithCompanion(TrackMetadataRecordsCompanion data) {
    return TrackMetadataRecord(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      version: data.version.present ? data.version.value : this.version,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      lastImportedAt: data.lastImportedAt.present
          ? data.lastImportedAt.value
          : this.lastImportedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackMetadataRecord(')
          ..write('trackId: $trackId, ')
          ..write('version: $version, ')
          ..write('contentHash: $contentHash, ')
          ..write('lastImportedAt: $lastImportedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(trackId, version, contentHash, lastImportedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackMetadataRecord &&
          other.trackId == this.trackId &&
          other.version == this.version &&
          other.contentHash == this.contentHash &&
          other.lastImportedAt == this.lastImportedAt);
}

class TrackMetadataRecordsCompanion
    extends UpdateCompanion<TrackMetadataRecord> {
  final Value<String> trackId;
  final Value<int> version;
  final Value<String> contentHash;
  final Value<DateTime> lastImportedAt;
  final Value<int> rowid;
  const TrackMetadataRecordsCompanion({
    this.trackId = const Value.absent(),
    this.version = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.lastImportedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackMetadataRecordsCompanion.insert({
    required String trackId,
    this.version = const Value.absent(),
    this.contentHash = const Value.absent(),
    required DateTime lastImportedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       lastImportedAt = Value(lastImportedAt);
  static Insertable<TrackMetadataRecord> custom({
    Expression<String>? trackId,
    Expression<int>? version,
    Expression<String>? contentHash,
    Expression<DateTime>? lastImportedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (version != null) 'version': version,
      if (contentHash != null) 'content_hash': contentHash,
      if (lastImportedAt != null) 'last_imported_at': lastImportedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackMetadataRecordsCompanion copyWith({
    Value<String>? trackId,
    Value<int>? version,
    Value<String>? contentHash,
    Value<DateTime>? lastImportedAt,
    Value<int>? rowid,
  }) {
    return TrackMetadataRecordsCompanion(
      trackId: trackId ?? this.trackId,
      version: version ?? this.version,
      contentHash: contentHash ?? this.contentHash,
      lastImportedAt: lastImportedAt ?? this.lastImportedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (lastImportedAt.present) {
      map['last_imported_at'] = Variable<DateTime>(lastImportedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackMetadataRecordsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('version: $version, ')
          ..write('contentHash: $contentHash, ')
          ..write('lastImportedAt: $lastImportedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseBaselinesTable extends ExerciseBaselines
    with TableInfo<$ExerciseBaselinesTable, ExerciseBaseline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseBaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workingWeightKgMeta = const VerificationMeta(
    'workingWeightKg',
  );
  @override
  late final GeneratedColumn<double> workingWeightKg = GeneratedColumn<double>(
    'working_weight_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(workingWeightKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceSetsMeta = const VerificationMeta(
    'referenceSets',
  );
  @override
  late final GeneratedColumn<int> referenceSets = GeneratedColumn<int>(
    'reference_sets',
    aliasedName,
    false,
    check: () => ComparableExpr(referenceSets).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _referenceRepsMeta = const VerificationMeta(
    'referenceReps',
  );
  @override
  late final GeneratedColumn<int> referenceReps = GeneratedColumn<int>(
    'reference_reps',
    aliasedName,
    false,
    check: () => ComparableExpr(referenceReps).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _loadTypeMeta = const VerificationMeta(
    'loadType',
  );
  @override
  late final GeneratedColumn<String> loadType = GeneratedColumn<String>(
    'load_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barWeightKgMeta = const VerificationMeta(
    'barWeightKg',
  );
  @override
  late final GeneratedColumn<double> barWeightKg = GeneratedColumn<double>(
    'bar_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availablePlatesCsvMeta =
      const VerificationMeta('availablePlatesCsv');
  @override
  late final GeneratedColumn<String> availablePlatesCsv =
      GeneratedColumn<String>(
        'available_plates_csv',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _availableDumbbellsCsvMeta =
      const VerificationMeta('availableDumbbellsCsv');
  @override
  late final GeneratedColumn<String> availableDumbbellsCsv =
      GeneratedColumn<String>(
        'available_dumbbells_csv',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _machineIncrementKgMeta =
      const VerificationMeta('machineIncrementKg');
  @override
  late final GeneratedColumn<double> machineIncrementKg =
      GeneratedColumn<double>(
        'machine_increment_kg',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _configuredAtMeta = const VerificationMeta(
    'configuredAt',
  );
  @override
  late final GeneratedColumn<DateTime> configuredAt = GeneratedColumn<DateTime>(
    'configured_at',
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
  @override
  List<GeneratedColumn> get $columns => [
    exerciseId,
    workingWeightKg,
    referenceSets,
    referenceReps,
    loadType,
    barWeightKg,
    availablePlatesCsv,
    availableDumbbellsCsv,
    machineIncrementKg,
    configuredAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseBaseline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('working_weight_kg')) {
      context.handle(
        _workingWeightKgMeta,
        workingWeightKg.isAcceptableOrUnknown(
          data['working_weight_kg']!,
          _workingWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workingWeightKgMeta);
    }
    if (data.containsKey('reference_sets')) {
      context.handle(
        _referenceSetsMeta,
        referenceSets.isAcceptableOrUnknown(
          data['reference_sets']!,
          _referenceSetsMeta,
        ),
      );
    }
    if (data.containsKey('reference_reps')) {
      context.handle(
        _referenceRepsMeta,
        referenceReps.isAcceptableOrUnknown(
          data['reference_reps']!,
          _referenceRepsMeta,
        ),
      );
    }
    if (data.containsKey('load_type')) {
      context.handle(
        _loadTypeMeta,
        loadType.isAcceptableOrUnknown(data['load_type']!, _loadTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_loadTypeMeta);
    }
    if (data.containsKey('bar_weight_kg')) {
      context.handle(
        _barWeightKgMeta,
        barWeightKg.isAcceptableOrUnknown(
          data['bar_weight_kg']!,
          _barWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('available_plates_csv')) {
      context.handle(
        _availablePlatesCsvMeta,
        availablePlatesCsv.isAcceptableOrUnknown(
          data['available_plates_csv']!,
          _availablePlatesCsvMeta,
        ),
      );
    }
    if (data.containsKey('available_dumbbells_csv')) {
      context.handle(
        _availableDumbbellsCsvMeta,
        availableDumbbellsCsv.isAcceptableOrUnknown(
          data['available_dumbbells_csv']!,
          _availableDumbbellsCsvMeta,
        ),
      );
    }
    if (data.containsKey('machine_increment_kg')) {
      context.handle(
        _machineIncrementKgMeta,
        machineIncrementKg.isAcceptableOrUnknown(
          data['machine_increment_kg']!,
          _machineIncrementKgMeta,
        ),
      );
    }
    if (data.containsKey('configured_at')) {
      context.handle(
        _configuredAtMeta,
        configuredAt.isAcceptableOrUnknown(
          data['configured_at']!,
          _configuredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configuredAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  ExerciseBaseline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseBaseline(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      workingWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}working_weight_kg'],
      )!,
      referenceSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_sets'],
      )!,
      referenceReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_reps'],
      )!,
      loadType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}load_type'],
      )!,
      barWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bar_weight_kg'],
      ),
      availablePlatesCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_plates_csv'],
      ),
      availableDumbbellsCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_dumbbells_csv'],
      ),
      machineIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}machine_increment_kg'],
      ),
      configuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}configured_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExerciseBaselinesTable createAlias(String alias) {
    return $ExerciseBaselinesTable(attachedDatabase, alias);
  }
}

class ExerciseBaseline extends DataClass
    implements Insertable<ExerciseBaseline> {
  final String exerciseId;
  final double workingWeightKg;
  final int referenceSets;
  final int referenceReps;
  final String loadType;
  final double? barWeightKg;
  final String? availablePlatesCsv;
  final String? availableDumbbellsCsv;
  final double? machineIncrementKg;
  final DateTime configuredAt;
  final DateTime updatedAt;
  const ExerciseBaseline({
    required this.exerciseId,
    required this.workingWeightKg,
    required this.referenceSets,
    required this.referenceReps,
    required this.loadType,
    this.barWeightKg,
    this.availablePlatesCsv,
    this.availableDumbbellsCsv,
    this.machineIncrementKg,
    required this.configuredAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['working_weight_kg'] = Variable<double>(workingWeightKg);
    map['reference_sets'] = Variable<int>(referenceSets);
    map['reference_reps'] = Variable<int>(referenceReps);
    map['load_type'] = Variable<String>(loadType);
    if (!nullToAbsent || barWeightKg != null) {
      map['bar_weight_kg'] = Variable<double>(barWeightKg);
    }
    if (!nullToAbsent || availablePlatesCsv != null) {
      map['available_plates_csv'] = Variable<String>(availablePlatesCsv);
    }
    if (!nullToAbsent || availableDumbbellsCsv != null) {
      map['available_dumbbells_csv'] = Variable<String>(availableDumbbellsCsv);
    }
    if (!nullToAbsent || machineIncrementKg != null) {
      map['machine_increment_kg'] = Variable<double>(machineIncrementKg);
    }
    map['configured_at'] = Variable<DateTime>(configuredAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExerciseBaselinesCompanion toCompanion(bool nullToAbsent) {
    return ExerciseBaselinesCompanion(
      exerciseId: Value(exerciseId),
      workingWeightKg: Value(workingWeightKg),
      referenceSets: Value(referenceSets),
      referenceReps: Value(referenceReps),
      loadType: Value(loadType),
      barWeightKg: barWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(barWeightKg),
      availablePlatesCsv: availablePlatesCsv == null && nullToAbsent
          ? const Value.absent()
          : Value(availablePlatesCsv),
      availableDumbbellsCsv: availableDumbbellsCsv == null && nullToAbsent
          ? const Value.absent()
          : Value(availableDumbbellsCsv),
      machineIncrementKg: machineIncrementKg == null && nullToAbsent
          ? const Value.absent()
          : Value(machineIncrementKg),
      configuredAt: Value(configuredAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExerciseBaseline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseBaseline(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      workingWeightKg: serializer.fromJson<double>(json['workingWeightKg']),
      referenceSets: serializer.fromJson<int>(json['referenceSets']),
      referenceReps: serializer.fromJson<int>(json['referenceReps']),
      loadType: serializer.fromJson<String>(json['loadType']),
      barWeightKg: serializer.fromJson<double?>(json['barWeightKg']),
      availablePlatesCsv: serializer.fromJson<String?>(
        json['availablePlatesCsv'],
      ),
      availableDumbbellsCsv: serializer.fromJson<String?>(
        json['availableDumbbellsCsv'],
      ),
      machineIncrementKg: serializer.fromJson<double?>(
        json['machineIncrementKg'],
      ),
      configuredAt: serializer.fromJson<DateTime>(json['configuredAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'workingWeightKg': serializer.toJson<double>(workingWeightKg),
      'referenceSets': serializer.toJson<int>(referenceSets),
      'referenceReps': serializer.toJson<int>(referenceReps),
      'loadType': serializer.toJson<String>(loadType),
      'barWeightKg': serializer.toJson<double?>(barWeightKg),
      'availablePlatesCsv': serializer.toJson<String?>(availablePlatesCsv),
      'availableDumbbellsCsv': serializer.toJson<String?>(
        availableDumbbellsCsv,
      ),
      'machineIncrementKg': serializer.toJson<double?>(machineIncrementKg),
      'configuredAt': serializer.toJson<DateTime>(configuredAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExerciseBaseline copyWith({
    String? exerciseId,
    double? workingWeightKg,
    int? referenceSets,
    int? referenceReps,
    String? loadType,
    Value<double?> barWeightKg = const Value.absent(),
    Value<String?> availablePlatesCsv = const Value.absent(),
    Value<String?> availableDumbbellsCsv = const Value.absent(),
    Value<double?> machineIncrementKg = const Value.absent(),
    DateTime? configuredAt,
    DateTime? updatedAt,
  }) => ExerciseBaseline(
    exerciseId: exerciseId ?? this.exerciseId,
    workingWeightKg: workingWeightKg ?? this.workingWeightKg,
    referenceSets: referenceSets ?? this.referenceSets,
    referenceReps: referenceReps ?? this.referenceReps,
    loadType: loadType ?? this.loadType,
    barWeightKg: barWeightKg.present ? barWeightKg.value : this.barWeightKg,
    availablePlatesCsv: availablePlatesCsv.present
        ? availablePlatesCsv.value
        : this.availablePlatesCsv,
    availableDumbbellsCsv: availableDumbbellsCsv.present
        ? availableDumbbellsCsv.value
        : this.availableDumbbellsCsv,
    machineIncrementKg: machineIncrementKg.present
        ? machineIncrementKg.value
        : this.machineIncrementKg,
    configuredAt: configuredAt ?? this.configuredAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExerciseBaseline copyWithCompanion(ExerciseBaselinesCompanion data) {
    return ExerciseBaseline(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      workingWeightKg: data.workingWeightKg.present
          ? data.workingWeightKg.value
          : this.workingWeightKg,
      referenceSets: data.referenceSets.present
          ? data.referenceSets.value
          : this.referenceSets,
      referenceReps: data.referenceReps.present
          ? data.referenceReps.value
          : this.referenceReps,
      loadType: data.loadType.present ? data.loadType.value : this.loadType,
      barWeightKg: data.barWeightKg.present
          ? data.barWeightKg.value
          : this.barWeightKg,
      availablePlatesCsv: data.availablePlatesCsv.present
          ? data.availablePlatesCsv.value
          : this.availablePlatesCsv,
      availableDumbbellsCsv: data.availableDumbbellsCsv.present
          ? data.availableDumbbellsCsv.value
          : this.availableDumbbellsCsv,
      machineIncrementKg: data.machineIncrementKg.present
          ? data.machineIncrementKg.value
          : this.machineIncrementKg,
      configuredAt: data.configuredAt.present
          ? data.configuredAt.value
          : this.configuredAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseBaseline(')
          ..write('exerciseId: $exerciseId, ')
          ..write('workingWeightKg: $workingWeightKg, ')
          ..write('referenceSets: $referenceSets, ')
          ..write('referenceReps: $referenceReps, ')
          ..write('loadType: $loadType, ')
          ..write('barWeightKg: $barWeightKg, ')
          ..write('availablePlatesCsv: $availablePlatesCsv, ')
          ..write('availableDumbbellsCsv: $availableDumbbellsCsv, ')
          ..write('machineIncrementKg: $machineIncrementKg, ')
          ..write('configuredAt: $configuredAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    exerciseId,
    workingWeightKg,
    referenceSets,
    referenceReps,
    loadType,
    barWeightKg,
    availablePlatesCsv,
    availableDumbbellsCsv,
    machineIncrementKg,
    configuredAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseBaseline &&
          other.exerciseId == this.exerciseId &&
          other.workingWeightKg == this.workingWeightKg &&
          other.referenceSets == this.referenceSets &&
          other.referenceReps == this.referenceReps &&
          other.loadType == this.loadType &&
          other.barWeightKg == this.barWeightKg &&
          other.availablePlatesCsv == this.availablePlatesCsv &&
          other.availableDumbbellsCsv == this.availableDumbbellsCsv &&
          other.machineIncrementKg == this.machineIncrementKg &&
          other.configuredAt == this.configuredAt &&
          other.updatedAt == this.updatedAt);
}

class ExerciseBaselinesCompanion extends UpdateCompanion<ExerciseBaseline> {
  final Value<String> exerciseId;
  final Value<double> workingWeightKg;
  final Value<int> referenceSets;
  final Value<int> referenceReps;
  final Value<String> loadType;
  final Value<double?> barWeightKg;
  final Value<String?> availablePlatesCsv;
  final Value<String?> availableDumbbellsCsv;
  final Value<double?> machineIncrementKg;
  final Value<DateTime> configuredAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ExerciseBaselinesCompanion({
    this.exerciseId = const Value.absent(),
    this.workingWeightKg = const Value.absent(),
    this.referenceSets = const Value.absent(),
    this.referenceReps = const Value.absent(),
    this.loadType = const Value.absent(),
    this.barWeightKg = const Value.absent(),
    this.availablePlatesCsv = const Value.absent(),
    this.availableDumbbellsCsv = const Value.absent(),
    this.machineIncrementKg = const Value.absent(),
    this.configuredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseBaselinesCompanion.insert({
    required String exerciseId,
    required double workingWeightKg,
    this.referenceSets = const Value.absent(),
    this.referenceReps = const Value.absent(),
    required String loadType,
    this.barWeightKg = const Value.absent(),
    this.availablePlatesCsv = const Value.absent(),
    this.availableDumbbellsCsv = const Value.absent(),
    this.machineIncrementKg = const Value.absent(),
    required DateTime configuredAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       workingWeightKg = Value(workingWeightKg),
       loadType = Value(loadType),
       configuredAt = Value(configuredAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExerciseBaseline> custom({
    Expression<String>? exerciseId,
    Expression<double>? workingWeightKg,
    Expression<int>? referenceSets,
    Expression<int>? referenceReps,
    Expression<String>? loadType,
    Expression<double>? barWeightKg,
    Expression<String>? availablePlatesCsv,
    Expression<String>? availableDumbbellsCsv,
    Expression<double>? machineIncrementKg,
    Expression<DateTime>? configuredAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (workingWeightKg != null) 'working_weight_kg': workingWeightKg,
      if (referenceSets != null) 'reference_sets': referenceSets,
      if (referenceReps != null) 'reference_reps': referenceReps,
      if (loadType != null) 'load_type': loadType,
      if (barWeightKg != null) 'bar_weight_kg': barWeightKg,
      if (availablePlatesCsv != null)
        'available_plates_csv': availablePlatesCsv,
      if (availableDumbbellsCsv != null)
        'available_dumbbells_csv': availableDumbbellsCsv,
      if (machineIncrementKg != null)
        'machine_increment_kg': machineIncrementKg,
      if (configuredAt != null) 'configured_at': configuredAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseBaselinesCompanion copyWith({
    Value<String>? exerciseId,
    Value<double>? workingWeightKg,
    Value<int>? referenceSets,
    Value<int>? referenceReps,
    Value<String>? loadType,
    Value<double?>? barWeightKg,
    Value<String?>? availablePlatesCsv,
    Value<String?>? availableDumbbellsCsv,
    Value<double?>? machineIncrementKg,
    Value<DateTime>? configuredAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ExerciseBaselinesCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      workingWeightKg: workingWeightKg ?? this.workingWeightKg,
      referenceSets: referenceSets ?? this.referenceSets,
      referenceReps: referenceReps ?? this.referenceReps,
      loadType: loadType ?? this.loadType,
      barWeightKg: barWeightKg ?? this.barWeightKg,
      availablePlatesCsv: availablePlatesCsv ?? this.availablePlatesCsv,
      availableDumbbellsCsv:
          availableDumbbellsCsv ?? this.availableDumbbellsCsv,
      machineIncrementKg: machineIncrementKg ?? this.machineIncrementKg,
      configuredAt: configuredAt ?? this.configuredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (workingWeightKg.present) {
      map['working_weight_kg'] = Variable<double>(workingWeightKg.value);
    }
    if (referenceSets.present) {
      map['reference_sets'] = Variable<int>(referenceSets.value);
    }
    if (referenceReps.present) {
      map['reference_reps'] = Variable<int>(referenceReps.value);
    }
    if (loadType.present) {
      map['load_type'] = Variable<String>(loadType.value);
    }
    if (barWeightKg.present) {
      map['bar_weight_kg'] = Variable<double>(barWeightKg.value);
    }
    if (availablePlatesCsv.present) {
      map['available_plates_csv'] = Variable<String>(availablePlatesCsv.value);
    }
    if (availableDumbbellsCsv.present) {
      map['available_dumbbells_csv'] = Variable<String>(
        availableDumbbellsCsv.value,
      );
    }
    if (machineIncrementKg.present) {
      map['machine_increment_kg'] = Variable<double>(machineIncrementKg.value);
    }
    if (configuredAt.present) {
      map['configured_at'] = Variable<DateTime>(configuredAt.value);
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
    return (StringBuffer('ExerciseBaselinesCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('workingWeightKg: $workingWeightKg, ')
          ..write('referenceSets: $referenceSets, ')
          ..write('referenceReps: $referenceReps, ')
          ..write('loadType: $loadType, ')
          ..write('barWeightKg: $barWeightKg, ')
          ..write('availablePlatesCsv: $availablePlatesCsv, ')
          ..write('availableDumbbellsCsv: $availableDumbbellsCsv, ')
          ..write('machineIncrementKg: $machineIncrementKg, ')
          ..write('configuredAt: $configuredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $WorkoutTemplatesTable workoutTemplates = $WorkoutTemplatesTable(
    this,
  );
  late final $ScheduleDaysTable scheduleDays = $ScheduleDaysTable(this);
  late final $TemplateExercisesTable templateExercises =
      $TemplateExercisesTable(this);
  late final $TemplateSetsTable templateSets = $TemplateSetsTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $SessionExercisesTable sessionExercises = $SessionExercisesTable(
    this,
  );
  late final $SessionSetsTable sessionSets = $SessionSetsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $ProgressPhotosTable progressPhotos = $ProgressPhotosTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $LevelAttemptsTable levelAttempts = $LevelAttemptsTable(this);
  late final $LevelProgressRecordsTable levelProgressRecords =
      $LevelProgressRecordsTable(this);
  late final $TrackMetadataRecordsTable trackMetadataRecords =
      $TrackMetadataRecordsTable(this);
  late final $ExerciseBaselinesTable exerciseBaselines =
      $ExerciseBaselinesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exercises,
    workoutTemplates,
    scheduleDays,
    templateExercises,
    templateSets,
    workoutSessions,
    sessionExercises,
    sessionSets,
    bodyMeasurements,
    progressPhotos,
    appSettings,
    levelAttempts,
    levelProgressRecords,
    trackMetadataRecords,
    exerciseBaselines,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('schedule_days', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('template_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'template_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('template_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exercises', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('level_attempts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> category,
  Value<String> equipment,
  Value<String> instructions,
  Value<String> muscleGroups,
  Value<bool> isCustom,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> category,
  Value<String> equipment,
  Value<String> instructions,
  Value<String> muscleGroups,
  Value<bool> isCustom,
});

final class $$ExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $ExercisesTable, Exercise> {
  $$ExercisesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TemplateExercisesTable, List<TemplateExercise>>
  _templateExercisesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.templateExercises,
        aliasName: 'exercises__id__template_exercises__exercise_id',
      );

  $$TemplateExercisesTableProcessedTableManager get templateExercisesRefs {
    final manager = $$TemplateExercisesTableTableManager(
      $_db,
      $_db.templateExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _templateExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'exercises__id__session_exercises__exercise_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> templateExercisesRefs(
    Expression<bool> Function($$TemplateExercisesTableFilterComposer f) f,
  ) {
    final $$TemplateExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateExercisesTableFilterComposer(
            $db: $db,
            $table: $db.templateExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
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

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get muscleGroups => $composableBuilder(
    column: $table.muscleGroups,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  Expression<T> templateExercisesRefs<T extends Object>(
    Expression<T> Function($$TemplateExercisesTableAnnotationComposer a) f,
  ) {
    final $$TemplateExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.templateExercises,
          getReferencedColumn: (t) => t.exerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TemplateExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.templateExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTable,
          Exercise,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Exercise, $$ExercisesTableReferences),
          Exercise,
          PrefetchHooks Function({
            bool templateExercisesRefs,
            bool sessionExercisesRefs,
          })
        > {
  $$ExercisesTableTableManager(_$AppDatabase db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> muscleGroups = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
              }) => ExercisesCompanion(
                id: id,
                name: name,
                category: category,
                equipment: equipment,
                instructions: instructions,
                muscleGroups: muscleGroups,
                isCustom: isCustom,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> category = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> muscleGroups = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                name: name,
                category: category,
                equipment: equipment,
                instructions: instructions,
                muscleGroups: muscleGroups,
                isCustom: isCustom,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Exercise>(table),
                  $$ExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({templateExercisesRefs = false, sessionExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (templateExercisesRefs) db.templateExercises,
                    if (sessionExercisesRefs) db.sessionExercises,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (templateExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          TemplateExercise,
                          $TemplateExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._templateExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).templateExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (sessionExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          SessionExercise,
                          $SessionExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTable,
      Exercise,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Exercise, $$ExercisesTableReferences),
      Exercise,
      PrefetchHooks Function({
        bool templateExercisesRefs,
        bool sessionExercisesRefs,
      })
    >;
typedef $$WorkoutTemplatesTableCreateCompanionBuilder =
    WorkoutTemplatesCompanion Function({
      Value<int> id,
      required String name,
      Value<String> notes,
      Value<int> position,
    });
typedef $$WorkoutTemplatesTableUpdateCompanionBuilder =
    WorkoutTemplatesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> notes,
      Value<int> position,
    });

final class $$WorkoutTemplatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutTemplatesTable, WorkoutTemplate> {
  $$WorkoutTemplatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ScheduleDaysTable, List<ScheduleDay>>
  _scheduleDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scheduleDays,
    aliasName: 'workout_templates__id__schedule_days__template_id',
  );

  $$ScheduleDaysTableProcessedTableManager get scheduleDaysRefs {
    final manager = $$ScheduleDaysTableTableManager(
      $_db,
      $_db.scheduleDays,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_scheduleDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TemplateExercisesTable, List<TemplateExercise>>
  _templateExercisesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.templateExercises,
        aliasName: 'workout_templates__id__template_exercises__template_id',
      );

  $$TemplateExercisesTableProcessedTableManager get templateExercisesRefs {
    final manager = $$TemplateExercisesTableTableManager(
      $_db,
      $_db.templateExercises,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _templateExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutTemplatesTable> {
  $$WorkoutTemplatesTableFilterComposer({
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

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> scheduleDaysRefs(
    Expression<bool> Function($$ScheduleDaysTableFilterComposer f) f,
  ) {
    final $$ScheduleDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleDays,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleDaysTableFilterComposer(
            $db: $db,
            $table: $db.scheduleDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> templateExercisesRefs(
    Expression<bool> Function($$TemplateExercisesTableFilterComposer f) f,
  ) {
    final $$TemplateExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateExercises,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateExercisesTableFilterComposer(
            $db: $db,
            $table: $db.templateExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutTemplatesTable> {
  $$WorkoutTemplatesTableOrderingComposer({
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

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutTemplatesTable> {
  $$WorkoutTemplatesTableAnnotationComposer({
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

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> scheduleDaysRefs<T extends Object>(
    Expression<T> Function($$ScheduleDaysTableAnnotationComposer a) f,
  ) {
    final $$ScheduleDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleDays,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> templateExercisesRefs<T extends Object>(
    Expression<T> Function($$TemplateExercisesTableAnnotationComposer a) f,
  ) {
    final $$TemplateExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.templateExercises,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TemplateExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.templateExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutTemplatesTable,
          WorkoutTemplate,
          $$WorkoutTemplatesTableFilterComposer,
          $$WorkoutTemplatesTableOrderingComposer,
          $$WorkoutTemplatesTableAnnotationComposer,
          $$WorkoutTemplatesTableCreateCompanionBuilder,
          $$WorkoutTemplatesTableUpdateCompanionBuilder,
          (WorkoutTemplate, $$WorkoutTemplatesTableReferences),
          WorkoutTemplate,
          PrefetchHooks Function({
            bool scheduleDaysRefs,
            bool templateExercisesRefs,
          })
        > {
  $$WorkoutTemplatesTableTableManager(
    _$AppDatabase db,
    $WorkoutTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => WorkoutTemplatesCompanion(
                id: id,
                name: name,
                notes: notes,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> notes = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => WorkoutTemplatesCompanion.insert(
                id: id,
                name: name,
                notes: notes,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutTemplatesTable, WorkoutTemplate>(table),
                  $$WorkoutTemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({scheduleDaysRefs = false, templateExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scheduleDaysRefs) db.scheduleDays,
                    if (templateExercisesRefs) db.templateExercises,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scheduleDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutTemplate,
                          $WorkoutTemplatesTable,
                          ScheduleDay,
                          $ScheduleDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutTemplatesTableReferences
                              ._scheduleDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (templateExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutTemplate,
                          $WorkoutTemplatesTable,
                          TemplateExercise,
                          $TemplateExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutTemplatesTableReferences
                              ._templateExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).templateExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutTemplatesTable,
      WorkoutTemplate,
      $$WorkoutTemplatesTableFilterComposer,
      $$WorkoutTemplatesTableOrderingComposer,
      $$WorkoutTemplatesTableAnnotationComposer,
      $$WorkoutTemplatesTableCreateCompanionBuilder,
      $$WorkoutTemplatesTableUpdateCompanionBuilder,
      (WorkoutTemplate, $$WorkoutTemplatesTableReferences),
      WorkoutTemplate,
      PrefetchHooks Function({
        bool scheduleDaysRefs,
        bool templateExercisesRefs,
      })
    >;
typedef $$ScheduleDaysTableCreateCompanionBuilder =
    ScheduleDaysCompanion Function({
      Value<int> weekday,
      Value<int?> templateId,
    });
typedef $$ScheduleDaysTableUpdateCompanionBuilder =
    ScheduleDaysCompanion Function({
      Value<int> weekday,
      Value<int?> templateId,
    });

final class $$ScheduleDaysTableReferences
    extends BaseReferences<_$AppDatabase, $ScheduleDaysTable, ScheduleDay> {
  $$ScheduleDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .workoutTemplates
      .createAlias('schedule_days__template_id__workout_templates__id');

  $$WorkoutTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$WorkoutTemplatesTableTableManager(
      $_db,
      $_db.workoutTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleDaysTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleDaysTable> {
  $$ScheduleDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutTemplatesTableFilterComposer get templateId {
    final $$WorkoutTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleDaysTable> {
  $$ScheduleDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutTemplatesTableOrderingComposer get templateId {
    final $$WorkoutTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleDaysTable> {
  $$ScheduleDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  $$WorkoutTemplatesTableAnnotationComposer get templateId {
    final $$WorkoutTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleDaysTable,
          ScheduleDay,
          $$ScheduleDaysTableFilterComposer,
          $$ScheduleDaysTableOrderingComposer,
          $$ScheduleDaysTableAnnotationComposer,
          $$ScheduleDaysTableCreateCompanionBuilder,
          $$ScheduleDaysTableUpdateCompanionBuilder,
          (ScheduleDay, $$ScheduleDaysTableReferences),
          ScheduleDay,
          PrefetchHooks Function({bool templateId})
        > {
  $$ScheduleDaysTableTableManager(_$AppDatabase db, $ScheduleDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> weekday = const Value.absent(),
            Value<int?> templateId = const Value.absent(),
          }) => ScheduleDaysCompanion(weekday: weekday, templateId: templateId),
          createCompanionCallback:
              ({
                Value<int> weekday = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
              }) => ScheduleDaysCompanion.insert(
                weekday: weekday,
                templateId: templateId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleDaysTable, ScheduleDay>(table),
                  $$ScheduleDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false}) {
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
                    if (templateId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.templateId,
                        referencedTable: $$ScheduleDaysTableReferences
                            ._templateIdTable(db),
                        referencedColumn: $$ScheduleDaysTableReferences
                            ._templateIdTable(db)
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

typedef $$ScheduleDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleDaysTable,
      ScheduleDay,
      $$ScheduleDaysTableFilterComposer,
      $$ScheduleDaysTableOrderingComposer,
      $$ScheduleDaysTableAnnotationComposer,
      $$ScheduleDaysTableCreateCompanionBuilder,
      $$ScheduleDaysTableUpdateCompanionBuilder,
      (ScheduleDay, $$ScheduleDaysTableReferences),
      ScheduleDay,
      PrefetchHooks Function({bool templateId})
    >;
typedef $$TemplateExercisesTableCreateCompanionBuilder =
    TemplateExercisesCompanion Function({
      Value<int> id,
      required int templateId,
      required int exerciseId,
      required int position,
    });
typedef $$TemplateExercisesTableUpdateCompanionBuilder =
    TemplateExercisesCompanion Function({
      Value<int> id,
      Value<int> templateId,
      Value<int> exerciseId,
      Value<int> position,
    });

final class $$TemplateExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TemplateExercisesTable,
          TemplateExercise
        > {
  $$TemplateExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .workoutTemplates
      .createAlias('template_exercises__template_id__workout_templates__id');

  $$WorkoutTemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<int>('template_id')!;

    final manager = $$WorkoutTemplatesTableTableManager(
      $_db,
      $_db.workoutTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) => db.exercises
      .createAlias('template_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TemplateSetsTable, List<TemplateSet>>
  _templateSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.templateSets,
    aliasName: 'template_exercises__id__template_sets__template_exercise_id',
  );

  $$TemplateSetsTableProcessedTableManager get templateSetsRefs {
    final manager = $$TemplateSetsTableTableManager($_db, $_db.templateSets)
        .filter(
          (f) => f.templateExerciseId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_templateSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemplateExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutTemplatesTableFilterComposer get templateId {
    final $$WorkoutTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> templateSetsRefs(
    Expression<bool> Function($$TemplateSetsTableFilterComposer f) f,
  ) {
    final $$TemplateSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateSets,
      getReferencedColumn: (t) => t.templateExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateSetsTableFilterComposer(
            $db: $db,
            $table: $db.templateSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutTemplatesTableOrderingComposer get templateId {
    final $$WorkoutTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$WorkoutTemplatesTableAnnotationComposer get templateId {
    final $$WorkoutTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.workoutTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> templateSetsRefs<T extends Object>(
    Expression<T> Function($$TemplateSetsTableAnnotationComposer a) f,
  ) {
    final $$TemplateSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateSets,
      getReferencedColumn: (t) => t.templateExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.templateSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateExercisesTable,
          TemplateExercise,
          $$TemplateExercisesTableFilterComposer,
          $$TemplateExercisesTableOrderingComposer,
          $$TemplateExercisesTableAnnotationComposer,
          $$TemplateExercisesTableCreateCompanionBuilder,
          $$TemplateExercisesTableUpdateCompanionBuilder,
          (TemplateExercise, $$TemplateExercisesTableReferences),
          TemplateExercise,
          PrefetchHooks Function({
            bool templateId,
            bool exerciseId,
            bool templateSetsRefs,
          })
        > {
  $$TemplateExercisesTableTableManager(
    _$AppDatabase db,
    $TemplateExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> templateId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => TemplateExercisesCompanion(
                id: id,
                templateId: templateId,
                exerciseId: exerciseId,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int templateId,
                required int exerciseId,
                required int position,
              }) => TemplateExercisesCompanion.insert(
                id: id,
                templateId: templateId,
                exerciseId: exerciseId,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateExercisesTable, TemplateExercise>(table),
                  $$TemplateExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                templateId = false,
                exerciseId = false,
                templateSetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (templateSetsRefs) db.templateSets,
                  ],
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
                        if (templateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.templateId,
                            referencedTable: $$TemplateExercisesTableReferences
                                ._templateIdTable(db),
                            referencedColumn: $$TemplateExercisesTableReferences
                                ._templateIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$TemplateExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$TemplateExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (templateSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          TemplateExercise,
                          $TemplateExercisesTable,
                          TemplateSet,
                          $TemplateSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TemplateExercisesTableReferences
                              ._templateSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TemplateExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).templateSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TemplateExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateExercisesTable,
      TemplateExercise,
      $$TemplateExercisesTableFilterComposer,
      $$TemplateExercisesTableOrderingComposer,
      $$TemplateExercisesTableAnnotationComposer,
      $$TemplateExercisesTableCreateCompanionBuilder,
      $$TemplateExercisesTableUpdateCompanionBuilder,
      (TemplateExercise, $$TemplateExercisesTableReferences),
      TemplateExercise,
      PrefetchHooks Function({
        bool templateId,
        bool exerciseId,
        bool templateSetsRefs,
      })
    >;
typedef $$TemplateSetsTableCreateCompanionBuilder =
    TemplateSetsCompanion Function({
      Value<int> id,
      required int templateExerciseId,
      required int position,
      Value<int?> reps,
      Value<int?> repsMax,
      Value<double?> weightKg,
      Value<double?> assistanceKg,
      Value<int?> holdSeconds,
    });
typedef $$TemplateSetsTableUpdateCompanionBuilder =
    TemplateSetsCompanion Function({
      Value<int> id,
      Value<int> templateExerciseId,
      Value<int> position,
      Value<int?> reps,
      Value<int?> repsMax,
      Value<double?> weightKg,
      Value<double?> assistanceKg,
      Value<int?> holdSeconds,
    });

final class $$TemplateSetsTableReferences
    extends BaseReferences<_$AppDatabase, $TemplateSetsTable, TemplateSet> {
  $$TemplateSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TemplateExercisesTable _templateExerciseIdTable(_$AppDatabase db) =>
      db.templateExercises.createAlias(
        'template_sets__template_exercise_id__template_exercises__id',
      );

  $$TemplateExercisesTableProcessedTableManager get templateExerciseId {
    final $_column = $_itemColumn<int>('template_exercise_id')!;

    final manager = $$TemplateExercisesTableTableManager(
      $_db,
      $_db.templateExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TemplateSetsTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateSetsTable> {
  $$TemplateSetsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$TemplateExercisesTableFilterComposer get templateExerciseId {
    final $$TemplateExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateExerciseId,
      referencedTable: $db.templateExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateExercisesTableFilterComposer(
            $db: $db,
            $table: $db.templateExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateSetsTable> {
  $$TemplateSetsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$TemplateExercisesTableOrderingComposer get templateExerciseId {
    final $$TemplateExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateExerciseId,
      referencedTable: $db.templateExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.templateExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateSetsTable> {
  $$TemplateSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get repsMax =>
      $composableBuilder(column: $table.repsMax, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => column,
  );

  $$TemplateExercisesTableAnnotationComposer get templateExerciseId {
    final $$TemplateExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateExerciseId,
          referencedTable: $db.templateExercises,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TemplateExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.templateExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$TemplateSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateSetsTable,
          TemplateSet,
          $$TemplateSetsTableFilterComposer,
          $$TemplateSetsTableOrderingComposer,
          $$TemplateSetsTableAnnotationComposer,
          $$TemplateSetsTableCreateCompanionBuilder,
          $$TemplateSetsTableUpdateCompanionBuilder,
          (TemplateSet, $$TemplateSetsTableReferences),
          TemplateSet,
          PrefetchHooks Function({bool templateExerciseId})
        > {
  $$TemplateSetsTableTableManager(_$AppDatabase db, $TemplateSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> templateExerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> assistanceKg = const Value.absent(),
                Value<int?> holdSeconds = const Value.absent(),
              }) => TemplateSetsCompanion(
                id: id,
                templateExerciseId: templateExerciseId,
                position: position,
                reps: reps,
                repsMax: repsMax,
                weightKg: weightKg,
                assistanceKg: assistanceKg,
                holdSeconds: holdSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int templateExerciseId,
                required int position,
                Value<int?> reps = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> assistanceKg = const Value.absent(),
                Value<int?> holdSeconds = const Value.absent(),
              }) => TemplateSetsCompanion.insert(
                id: id,
                templateExerciseId: templateExerciseId,
                position: position,
                reps: reps,
                repsMax: repsMax,
                weightKg: weightKg,
                assistanceKg: assistanceKg,
                holdSeconds: holdSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateSetsTable, TemplateSet>(table),
                  $$TemplateSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateExerciseId = false}) {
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
                    if (templateExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.templateExerciseId,
                        referencedTable: $$TemplateSetsTableReferences
                            ._templateExerciseIdTable(db),
                        referencedColumn: $$TemplateSetsTableReferences
                            ._templateExerciseIdTable(db)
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

typedef $$TemplateSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateSetsTable,
      TemplateSet,
      $$TemplateSetsTableFilterComposer,
      $$TemplateSetsTableOrderingComposer,
      $$TemplateSetsTableAnnotationComposer,
      $$TemplateSetsTableCreateCompanionBuilder,
      $$TemplateSetsTableUpdateCompanionBuilder,
      (TemplateSet, $$TemplateSetsTableReferences),
      TemplateSet,
      PrefetchHooks Function({bool templateExerciseId})
    >;
typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<int> id,
      required String name,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<String> notes,
      Value<int?> activeSlot,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<String> notes,
      Value<int?> activeSlot,
    });

final class $$WorkoutSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutSessionsTable, WorkoutSession> {
  $$WorkoutSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'workout_sessions__id__session_exercises__session_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LevelAttemptsTable, List<LevelAttempt>>
  _levelAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.levelAttempts,
    aliasName: 'workout_sessions__id__level_attempts__session_id',
  );

  $$LevelAttemptsTableProcessedTableManager get levelAttemptsRefs {
    final manager = $$LevelAttemptsTableTableManager(
      $_db,
      $_db.levelAttempts,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_levelAttemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeSlot => $composableBuilder(
    column: $table.activeSlot,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> levelAttemptsRefs(
    Expression<bool> Function($$LevelAttemptsTableFilterComposer f) f,
  ) {
    final $$LevelAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.levelAttempts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LevelAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.levelAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeSlot => $composableBuilder(
    column: $table.activeSlot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get activeSlot => $composableBuilder(
    column: $table.activeSlot,
    builder: (column) => column,
  );

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> levelAttemptsRefs<T extends Object>(
    Expression<T> Function($$LevelAttemptsTableAnnotationComposer a) f,
  ) {
    final $$LevelAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.levelAttempts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LevelAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.levelAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSession, $$WorkoutSessionsTableReferences),
          WorkoutSession,
          PrefetchHooks Function({
            bool sessionExercisesRefs,
            bool levelAttemptsRefs,
          })
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int?> activeSlot = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                id: id,
                name: name,
                startedAt: startedAt,
                completedAt: completedAt,
                notes: notes,
                activeSlot: activeSlot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int?> activeSlot = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                id: id,
                name: name,
                startedAt: startedAt,
                completedAt: completedAt,
                notes: notes,
                activeSlot: activeSlot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  $$WorkoutSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionExercisesRefs = false, levelAttemptsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionExercisesRefs) db.sessionExercises,
                    if (levelAttemptsRefs) db.levelAttempts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          SessionExercise,
                          $SessionExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (levelAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          LevelAttempt,
                          $LevelAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._levelAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).levelAttemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSession, $$WorkoutSessionsTableReferences),
      WorkoutSession,
      PrefetchHooks Function({
        bool sessionExercisesRefs,
        bool levelAttemptsRefs,
      })
    >;
typedef $$SessionExercisesTableCreateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<int> id,
      required int sessionId,
      Value<int?> exerciseId,
      Value<int?> historyKey,
      Value<String?> masteryExerciseId,
      required String name,
      required String category,
      required String equipment,
      Value<String> notes,
      required int position,
    });
typedef $$SessionExercisesTableUpdateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int?> exerciseId,
      Value<int?> historyKey,
      Value<String?> masteryExerciseId,
      Value<String> name,
      Value<String> category,
      Value<String> equipment,
      Value<String> notes,
      Value<int> position,
    });

final class $$SessionExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionExercisesTable, SessionExercise> {
  $$SessionExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('session_exercises__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('session_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager? get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id');
    if ($_column == null) return null;
    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionSetsTable, List<SessionSet>>
  _sessionSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionSets,
    aliasName: 'session_exercises__id__session_sets__session_exercise_id',
  );

  $$SessionSetsTableProcessedTableManager get sessionSetsRefs {
    final manager = $$SessionSetsTableTableManager(
      $_db,
      $_db.sessionSets,
    ).filter((f) => f.sessionExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableFilterComposer({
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

  ColumnFilters<int> get historyKey => $composableBuilder(
    column: $table.historyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get masteryExerciseId => $composableBuilder(
    column: $table.masteryExerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionSetsRefs(
    Expression<bool> Function($$SessionSetsTableFilterComposer f) f,
  ) {
    final $$SessionSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSets,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableOrderingComposer({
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

  ColumnOrderings<int> get historyKey => $composableBuilder(
    column: $table.historyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get masteryExerciseId => $composableBuilder(
    column: $table.masteryExerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get historyKey => $composableBuilder(
    column: $table.historyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get masteryExerciseId => $composableBuilder(
    column: $table.masteryExerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionSetsRefs<T extends Object>(
    Expression<T> Function($$SessionSetsTableAnnotationComposer a) f,
  ) {
    final $$SessionSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSets,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionExercisesTable,
          SessionExercise,
          $$SessionExercisesTableFilterComposer,
          $$SessionExercisesTableOrderingComposer,
          $$SessionExercisesTableAnnotationComposer,
          $$SessionExercisesTableCreateCompanionBuilder,
          $$SessionExercisesTableUpdateCompanionBuilder,
          (SessionExercise, $$SessionExercisesTableReferences),
          SessionExercise,
          PrefetchHooks Function({
            bool sessionId,
            bool exerciseId,
            bool sessionSetsRefs,
          })
        > {
  $$SessionExercisesTableTableManager(
    _$AppDatabase db,
    $SessionExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int?> exerciseId = const Value.absent(),
                Value<int?> historyKey = const Value.absent(),
                Value<String?> masteryExerciseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => SessionExercisesCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                historyKey: historyKey,
                masteryExerciseId: masteryExerciseId,
                name: name,
                category: category,
                equipment: equipment,
                notes: notes,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                Value<int?> exerciseId = const Value.absent(),
                Value<int?> historyKey = const Value.absent(),
                Value<String?> masteryExerciseId = const Value.absent(),
                required String name,
                required String category,
                required String equipment,
                Value<String> notes = const Value.absent(),
                required int position,
              }) => SessionExercisesCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                historyKey: historyKey,
                masteryExerciseId: masteryExerciseId,
                name: name,
                category: category,
                equipment: equipment,
                notes: notes,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExercisesTable, SessionExercise>(table),
                  $$SessionExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                exerciseId = false,
                sessionSetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionSetsRefs) db.sessionSets,
                  ],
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
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionExercise,
                          $SessionExercisesTable,
                          SessionSet,
                          $SessionSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionExercisesTableReferences
                              ._sessionSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionExercisesTable,
      SessionExercise,
      $$SessionExercisesTableFilterComposer,
      $$SessionExercisesTableOrderingComposer,
      $$SessionExercisesTableAnnotationComposer,
      $$SessionExercisesTableCreateCompanionBuilder,
      $$SessionExercisesTableUpdateCompanionBuilder,
      (SessionExercise, $$SessionExercisesTableReferences),
      SessionExercise,
      PrefetchHooks Function({
        bool sessionId,
        bool exerciseId,
        bool sessionSetsRefs,
      })
    >;
typedef $$SessionSetsTableCreateCompanionBuilder =
    SessionSetsCompanion Function({
      Value<int> id,
      required int sessionExerciseId,
      required int position,
      Value<int?> reps,
      Value<double?> weightKg,
      Value<double?> assistanceKg,
      Value<int?> holdSeconds,
      Value<bool> isCompleted,
      Value<double?> rpe,
      Value<double?> rir,
      Value<int?> targetReps,
      Value<int?> targetRepsMax,
      Value<double?> targetWeightKg,
      Value<double?> targetAssistanceKg,
      Value<int?> targetHoldSeconds,
    });
typedef $$SessionSetsTableUpdateCompanionBuilder =
    SessionSetsCompanion Function({
      Value<int> id,
      Value<int> sessionExerciseId,
      Value<int> position,
      Value<int?> reps,
      Value<double?> weightKg,
      Value<double?> assistanceKg,
      Value<int?> holdSeconds,
      Value<bool> isCompleted,
      Value<double?> rpe,
      Value<double?> rir,
      Value<int?> targetReps,
      Value<int?> targetRepsMax,
      Value<double?> targetWeightKg,
      Value<double?> targetAssistanceKg,
      Value<int?> targetHoldSeconds,
    });

final class $$SessionSetsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionSetsTable, SessionSet> {
  $$SessionSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionExercisesTable _sessionExerciseIdTable(_$AppDatabase db) => db
      .sessionExercises
      .createAlias('session_sets__session_exercise_id__session_exercises__id');

  $$SessionExercisesTableProcessedTableManager get sessionExerciseId {
    final $_column = $_itemColumn<int>('session_exercise_id')!;

    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionSetsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSetsTable> {
  $$SessionSetsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetAssistanceKg => $composableBuilder(
    column: $table.targetAssistanceKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetHoldSeconds => $composableBuilder(
    column: $table.targetHoldSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionExercisesTableFilterComposer get sessionExerciseId {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSetsTable> {
  $$SessionSetsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetAssistanceKg => $composableBuilder(
    column: $table.targetAssistanceKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetHoldSeconds => $composableBuilder(
    column: $table.targetHoldSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionExercisesTableOrderingComposer get sessionExerciseId {
    final $$SessionExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSetsTable> {
  $$SessionSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get assistanceKg => $composableBuilder(
    column: $table.assistanceKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get holdSeconds => $composableBuilder(
    column: $table.holdSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<double> get rir =>
      $composableBuilder(column: $table.rir, builder: (column) => column);

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetRepsMax => $composableBuilder(
    column: $table.targetRepsMax,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetAssistanceKg => $composableBuilder(
    column: $table.targetAssistanceKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetHoldSeconds => $composableBuilder(
    column: $table.targetHoldSeconds,
    builder: (column) => column,
  );

  $$SessionExercisesTableAnnotationComposer get sessionExerciseId {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionSetsTable,
          SessionSet,
          $$SessionSetsTableFilterComposer,
          $$SessionSetsTableOrderingComposer,
          $$SessionSetsTableAnnotationComposer,
          $$SessionSetsTableCreateCompanionBuilder,
          $$SessionSetsTableUpdateCompanionBuilder,
          (SessionSet, $$SessionSetsTableReferences),
          SessionSet,
          PrefetchHooks Function({bool sessionExerciseId})
        > {
  $$SessionSetsTableTableManager(_$AppDatabase db, $SessionSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionExerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> assistanceKg = const Value.absent(),
                Value<int?> holdSeconds = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<double?> rir = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetRepsMax = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<double?> targetAssistanceKg = const Value.absent(),
                Value<int?> targetHoldSeconds = const Value.absent(),
              }) => SessionSetsCompanion(
                id: id,
                sessionExerciseId: sessionExerciseId,
                position: position,
                reps: reps,
                weightKg: weightKg,
                assistanceKg: assistanceKg,
                holdSeconds: holdSeconds,
                isCompleted: isCompleted,
                rpe: rpe,
                rir: rir,
                targetReps: targetReps,
                targetRepsMax: targetRepsMax,
                targetWeightKg: targetWeightKg,
                targetAssistanceKg: targetAssistanceKg,
                targetHoldSeconds: targetHoldSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionExerciseId,
                required int position,
                Value<int?> reps = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> assistanceKg = const Value.absent(),
                Value<int?> holdSeconds = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<double?> rir = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetRepsMax = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<double?> targetAssistanceKg = const Value.absent(),
                Value<int?> targetHoldSeconds = const Value.absent(),
              }) => SessionSetsCompanion.insert(
                id: id,
                sessionExerciseId: sessionExerciseId,
                position: position,
                reps: reps,
                weightKg: weightKg,
                assistanceKg: assistanceKg,
                holdSeconds: holdSeconds,
                isCompleted: isCompleted,
                rpe: rpe,
                rir: rir,
                targetReps: targetReps,
                targetRepsMax: targetRepsMax,
                targetWeightKg: targetWeightKg,
                targetAssistanceKg: targetAssistanceKg,
                targetHoldSeconds: targetHoldSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionSetsTable, SessionSet>(table),
                  $$SessionSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionExerciseId = false}) {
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
                    if (sessionExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionExerciseId,
                        referencedTable: $$SessionSetsTableReferences
                            ._sessionExerciseIdTable(db),
                        referencedColumn: $$SessionSetsTableReferences
                            ._sessionExerciseIdTable(db)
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

typedef $$SessionSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionSetsTable,
      SessionSet,
      $$SessionSetsTableFilterComposer,
      $$SessionSetsTableOrderingComposer,
      $$SessionSetsTableAnnotationComposer,
      $$SessionSetsTableCreateCompanionBuilder,
      $$SessionSetsTableUpdateCompanionBuilder,
      (SessionSet, $$SessionSetsTableReferences),
      SessionSet,
      PrefetchHooks Function({bool sessionExerciseId})
    >;
typedef $$BodyMeasurementsTableCreateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<int> id,
      required DateTime recordedAt,
      Value<double?> bodyweightKg,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
    });
typedef $$BodyMeasurementsTableUpdateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<int> id,
      Value<DateTime> recordedAt,
      Value<double?> bodyweightKg,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
    });

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyweightKg => $composableBuilder(
    column: $table.bodyweightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyweightKg => $composableBuilder(
    column: $table.bodyweightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bodyweightKg => $composableBuilder(
    column: $table.bodyweightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get armCm =>
      $composableBuilder(column: $table.armCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);
}

class $$BodyMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurement,
          $$BodyMeasurementsTableFilterComposer,
          $$BodyMeasurementsTableOrderingComposer,
          $$BodyMeasurementsTableAnnotationComposer,
          $$BodyMeasurementsTableCreateCompanionBuilder,
          $$BodyMeasurementsTableUpdateCompanionBuilder,
          (
            BodyMeasurement,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementsTable,
              BodyMeasurement
            >,
          ),
          BodyMeasurement,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double?> bodyweightKg = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
              }) => BodyMeasurementsCompanion(
                id: id,
                recordedAt: recordedAt,
                bodyweightKg: bodyweightKg,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime recordedAt,
                Value<double?> bodyweightKg = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
              }) => BodyMeasurementsCompanion.insert(
                id: id,
                recordedAt: recordedAt,
                bodyweightKg: bodyweightKg,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyMeasurementsTable, BodyMeasurement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyMeasurementsTable,
                    BodyMeasurement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementsTable,
      BodyMeasurement,
      $$BodyMeasurementsTableFilterComposer,
      $$BodyMeasurementsTableOrderingComposer,
      $$BodyMeasurementsTableAnnotationComposer,
      $$BodyMeasurementsTableCreateCompanionBuilder,
      $$BodyMeasurementsTableUpdateCompanionBuilder,
      (
        BodyMeasurement,
        BaseReferences<_$AppDatabase, $BodyMeasurementsTable, BodyMeasurement>,
      ),
      BodyMeasurement,
      PrefetchHooks Function()
    >;
typedef $$ProgressPhotosTableCreateCompanionBuilder =
    ProgressPhotosCompanion Function({
      Value<int> id,
      required DateTime recordedAt,
      required String localPath,
      Value<Uint8List?> imageData,
      Value<String> mimeType,
      Value<String> notes,
    });
typedef $$ProgressPhotosTableUpdateCompanionBuilder =
    ProgressPhotosCompanion Function({
      Value<int> id,
      Value<DateTime> recordedAt,
      Value<String> localPath,
      Value<Uint8List?> imageData,
      Value<String> mimeType,
      Value<String> notes,
    });

class $$ProgressPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get imageData => $composableBuilder(
    column: $table.imageData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get imageData => $composableBuilder(
    column: $table.imageData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressPhotosTable> {
  $$ProgressPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<Uint8List> get imageData =>
      $composableBuilder(column: $table.imageData, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$ProgressPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressPhotosTable,
          ProgressPhoto,
          $$ProgressPhotosTableFilterComposer,
          $$ProgressPhotosTableOrderingComposer,
          $$ProgressPhotosTableAnnotationComposer,
          $$ProgressPhotosTableCreateCompanionBuilder,
          $$ProgressPhotosTableUpdateCompanionBuilder,
          (
            ProgressPhoto,
            BaseReferences<_$AppDatabase, $ProgressPhotosTable, ProgressPhoto>,
          ),
          ProgressPhoto,
          PrefetchHooks Function()
        > {
  $$ProgressPhotosTableTableManager(
    _$AppDatabase db,
    $ProgressPhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<Uint8List?> imageData = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> notes = const Value.absent(),
              }) => ProgressPhotosCompanion(
                id: id,
                recordedAt: recordedAt,
                localPath: localPath,
                imageData: imageData,
                mimeType: mimeType,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime recordedAt,
                required String localPath,
                Value<Uint8List?> imageData = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> notes = const Value.absent(),
              }) => ProgressPhotosCompanion.insert(
                id: id,
                recordedAt: recordedAt,
                localPath: localPath,
                imageData: imageData,
                mimeType: mimeType,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressPhotosTable, ProgressPhoto>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProgressPhotosTable,
                    ProgressPhoto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressPhotosTable,
      ProgressPhoto,
      $$ProgressPhotosTableFilterComposer,
      $$ProgressPhotosTableOrderingComposer,
      $$ProgressPhotosTableAnnotationComposer,
      $$ProgressPhotosTableCreateCompanionBuilder,
      $$ProgressPhotosTableUpdateCompanionBuilder,
      (
        ProgressPhoto,
        BaseReferences<_$AppDatabase, $ProgressPhotosTable, ProgressPhoto>,
      ),
      ProgressPhoto,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$LevelAttemptsTableCreateCompanionBuilder =
    LevelAttemptsCompanion Function({
      Value<int> id,
      required String trackId,
      required String levelId,
      required int levelNumber,
      Value<int> levelVersion,
      Value<int?> sessionId,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<bool> isPassed,
      Value<bool> isAbandoned,
      Value<String> evaluationNotes,
    });
typedef $$LevelAttemptsTableUpdateCompanionBuilder =
    LevelAttemptsCompanion Function({
      Value<int> id,
      Value<String> trackId,
      Value<String> levelId,
      Value<int> levelNumber,
      Value<int> levelVersion,
      Value<int?> sessionId,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<bool> isPassed,
      Value<bool> isAbandoned,
      Value<String> evaluationNotes,
    });

final class $$LevelAttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $LevelAttemptsTable, LevelAttempt> {
  $$LevelAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('level_attempts__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LevelAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $LevelAttemptsTable> {
  $$LevelAttemptsTableFilterComposer({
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

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelVersion => $composableBuilder(
    column: $table.levelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAbandoned => $composableBuilder(
    column: $table.isAbandoned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get evaluationNotes => $composableBuilder(
    column: $table.evaluationNotes,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelAttemptsTable> {
  $$LevelAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelVersion => $composableBuilder(
    column: $table.levelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAbandoned => $composableBuilder(
    column: $table.isAbandoned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get evaluationNotes => $composableBuilder(
    column: $table.evaluationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelAttemptsTable> {
  $$LevelAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get levelVersion => $composableBuilder(
    column: $table.levelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPassed =>
      $composableBuilder(column: $table.isPassed, builder: (column) => column);

  GeneratedColumn<bool> get isAbandoned => $composableBuilder(
    column: $table.isAbandoned,
    builder: (column) => column,
  );

  GeneratedColumn<String> get evaluationNotes => $composableBuilder(
    column: $table.evaluationNotes,
    builder: (column) => column,
  );

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LevelAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelAttemptsTable,
          LevelAttempt,
          $$LevelAttemptsTableFilterComposer,
          $$LevelAttemptsTableOrderingComposer,
          $$LevelAttemptsTableAnnotationComposer,
          $$LevelAttemptsTableCreateCompanionBuilder,
          $$LevelAttemptsTableUpdateCompanionBuilder,
          (LevelAttempt, $$LevelAttemptsTableReferences),
          LevelAttempt,
          PrefetchHooks Function({bool sessionId})
        > {
  $$LevelAttemptsTableTableManager(_$AppDatabase db, $LevelAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> levelId = const Value.absent(),
                Value<int> levelNumber = const Value.absent(),
                Value<int> levelVersion = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<bool> isAbandoned = const Value.absent(),
                Value<String> evaluationNotes = const Value.absent(),
              }) => LevelAttemptsCompanion(
                id: id,
                trackId: trackId,
                levelId: levelId,
                levelNumber: levelNumber,
                levelVersion: levelVersion,
                sessionId: sessionId,
                startedAt: startedAt,
                completedAt: completedAt,
                isPassed: isPassed,
                isAbandoned: isAbandoned,
                evaluationNotes: evaluationNotes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String trackId,
                required String levelId,
                required int levelNumber,
                Value<int> levelVersion = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<bool> isAbandoned = const Value.absent(),
                Value<String> evaluationNotes = const Value.absent(),
              }) => LevelAttemptsCompanion.insert(
                id: id,
                trackId: trackId,
                levelId: levelId,
                levelNumber: levelNumber,
                levelVersion: levelVersion,
                sessionId: sessionId,
                startedAt: startedAt,
                completedAt: completedAt,
                isPassed: isPassed,
                isAbandoned: isAbandoned,
                evaluationNotes: evaluationNotes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelAttemptsTable, LevelAttempt>(table),
                  $$LevelAttemptsTableReferences(db, table, e),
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
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$LevelAttemptsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$LevelAttemptsTableReferences
                            ._sessionIdTable(db)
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

typedef $$LevelAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelAttemptsTable,
      LevelAttempt,
      $$LevelAttemptsTableFilterComposer,
      $$LevelAttemptsTableOrderingComposer,
      $$LevelAttemptsTableAnnotationComposer,
      $$LevelAttemptsTableCreateCompanionBuilder,
      $$LevelAttemptsTableUpdateCompanionBuilder,
      (LevelAttempt, $$LevelAttemptsTableReferences),
      LevelAttempt,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$LevelProgressRecordsTableCreateCompanionBuilder =
    LevelProgressRecordsCompanion Function({
      required String trackId,
      required String levelId,
      required int levelNumber,
      Value<bool> isUnlocked,
      Value<bool> isPassed,
      Value<DateTime?> unlockedAt,
      Value<DateTime?> passedAt,
      Value<int> attemptsCount,
      Value<int?> bestAttemptId,
      Value<String> completionStatus,
      Value<int?> autoSkippedByAttemptId,
      Value<int?> autoSkippedBySessionId,
      Value<String?> autoSkipReason,
      Value<int> rowid,
    });
typedef $$LevelProgressRecordsTableUpdateCompanionBuilder =
    LevelProgressRecordsCompanion Function({
      Value<String> trackId,
      Value<String> levelId,
      Value<int> levelNumber,
      Value<bool> isUnlocked,
      Value<bool> isPassed,
      Value<DateTime?> unlockedAt,
      Value<DateTime?> passedAt,
      Value<int> attemptsCount,
      Value<int?> bestAttemptId,
      Value<String> completionStatus,
      Value<int?> autoSkippedByAttemptId,
      Value<int?> autoSkippedBySessionId,
      Value<String?> autoSkipReason,
      Value<int> rowid,
    });

class $$LevelProgressRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $LevelProgressRecordsTable> {
  $$LevelProgressRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get passedAt => $composableBuilder(
    column: $table.passedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestAttemptId => $composableBuilder(
    column: $table.bestAttemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoSkippedByAttemptId => $composableBuilder(
    column: $table.autoSkippedByAttemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoSkippedBySessionId => $composableBuilder(
    column: $table.autoSkippedBySessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoSkipReason => $composableBuilder(
    column: $table.autoSkipReason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelProgressRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelProgressRecordsTable> {
  $$LevelProgressRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get passedAt => $composableBuilder(
    column: $table.passedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestAttemptId => $composableBuilder(
    column: $table.bestAttemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoSkippedByAttemptId => $composableBuilder(
    column: $table.autoSkippedByAttemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoSkippedBySessionId => $composableBuilder(
    column: $table.autoSkippedBySessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoSkipReason => $composableBuilder(
    column: $table.autoSkipReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelProgressRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelProgressRecordsTable> {
  $$LevelProgressRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get levelNumber => $composableBuilder(
    column: $table.levelNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPassed =>
      $composableBuilder(column: $table.isPassed, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get passedAt =>
      $composableBuilder(column: $table.passedAt, builder: (column) => column);

  GeneratedColumn<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestAttemptId => $composableBuilder(
    column: $table.bestAttemptId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoSkippedByAttemptId => $composableBuilder(
    column: $table.autoSkippedByAttemptId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoSkippedBySessionId => $composableBuilder(
    column: $table.autoSkippedBySessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autoSkipReason => $composableBuilder(
    column: $table.autoSkipReason,
    builder: (column) => column,
  );
}

class $$LevelProgressRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelProgressRecordsTable,
          LevelProgressRecord,
          $$LevelProgressRecordsTableFilterComposer,
          $$LevelProgressRecordsTableOrderingComposer,
          $$LevelProgressRecordsTableAnnotationComposer,
          $$LevelProgressRecordsTableCreateCompanionBuilder,
          $$LevelProgressRecordsTableUpdateCompanionBuilder,
          (
            LevelProgressRecord,
            BaseReferences<
              _$AppDatabase,
              $LevelProgressRecordsTable,
              LevelProgressRecord
            >,
          ),
          LevelProgressRecord,
          PrefetchHooks Function()
        > {
  $$LevelProgressRecordsTableTableManager(
    _$AppDatabase db,
    $LevelProgressRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelProgressRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelProgressRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LevelProgressRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> levelId = const Value.absent(),
                Value<int> levelNumber = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<DateTime?> passedAt = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<int?> bestAttemptId = const Value.absent(),
                Value<String> completionStatus = const Value.absent(),
                Value<int?> autoSkippedByAttemptId = const Value.absent(),
                Value<int?> autoSkippedBySessionId = const Value.absent(),
                Value<String?> autoSkipReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressRecordsCompanion(
                trackId: trackId,
                levelId: levelId,
                levelNumber: levelNumber,
                isUnlocked: isUnlocked,
                isPassed: isPassed,
                unlockedAt: unlockedAt,
                passedAt: passedAt,
                attemptsCount: attemptsCount,
                bestAttemptId: bestAttemptId,
                completionStatus: completionStatus,
                autoSkippedByAttemptId: autoSkippedByAttemptId,
                autoSkippedBySessionId: autoSkippedBySessionId,
                autoSkipReason: autoSkipReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String levelId,
                required int levelNumber,
                Value<bool> isUnlocked = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<DateTime?> passedAt = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<int?> bestAttemptId = const Value.absent(),
                Value<String> completionStatus = const Value.absent(),
                Value<int?> autoSkippedByAttemptId = const Value.absent(),
                Value<int?> autoSkippedBySessionId = const Value.absent(),
                Value<String?> autoSkipReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressRecordsCompanion.insert(
                trackId: trackId,
                levelId: levelId,
                levelNumber: levelNumber,
                isUnlocked: isUnlocked,
                isPassed: isPassed,
                unlockedAt: unlockedAt,
                passedAt: passedAt,
                attemptsCount: attemptsCount,
                bestAttemptId: bestAttemptId,
                completionStatus: completionStatus,
                autoSkippedByAttemptId: autoSkippedByAttemptId,
                autoSkippedBySessionId: autoSkippedBySessionId,
                autoSkipReason: autoSkipReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelProgressRecordsTable, LevelProgressRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelProgressRecordsTable,
                    LevelProgressRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelProgressRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelProgressRecordsTable,
      LevelProgressRecord,
      $$LevelProgressRecordsTableFilterComposer,
      $$LevelProgressRecordsTableOrderingComposer,
      $$LevelProgressRecordsTableAnnotationComposer,
      $$LevelProgressRecordsTableCreateCompanionBuilder,
      $$LevelProgressRecordsTableUpdateCompanionBuilder,
      (
        LevelProgressRecord,
        BaseReferences<
          _$AppDatabase,
          $LevelProgressRecordsTable,
          LevelProgressRecord
        >,
      ),
      LevelProgressRecord,
      PrefetchHooks Function()
    >;
typedef $$TrackMetadataRecordsTableCreateCompanionBuilder =
    TrackMetadataRecordsCompanion Function({
      required String trackId,
      Value<int> version,
      Value<String> contentHash,
      required DateTime lastImportedAt,
      Value<int> rowid,
    });
typedef $$TrackMetadataRecordsTableUpdateCompanionBuilder =
    TrackMetadataRecordsCompanion Function({
      Value<String> trackId,
      Value<int> version,
      Value<String> contentHash,
      Value<DateTime> lastImportedAt,
      Value<int> rowid,
    });

class $$TrackMetadataRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackMetadataRecordsTable> {
  $$TrackMetadataRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackMetadataRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackMetadataRecordsTable> {
  $$TrackMetadataRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackMetadataRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackMetadataRecordsTable> {
  $$TrackMetadataRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => column,
  );
}

class $$TrackMetadataRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackMetadataRecordsTable,
          TrackMetadataRecord,
          $$TrackMetadataRecordsTableFilterComposer,
          $$TrackMetadataRecordsTableOrderingComposer,
          $$TrackMetadataRecordsTableAnnotationComposer,
          $$TrackMetadataRecordsTableCreateCompanionBuilder,
          $$TrackMetadataRecordsTableUpdateCompanionBuilder,
          (
            TrackMetadataRecord,
            BaseReferences<
              _$AppDatabase,
              $TrackMetadataRecordsTable,
              TrackMetadataRecord
            >,
          ),
          TrackMetadataRecord,
          PrefetchHooks Function()
        > {
  $$TrackMetadataRecordsTableTableManager(
    _$AppDatabase db,
    $TrackMetadataRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackMetadataRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackMetadataRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TrackMetadataRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<DateTime> lastImportedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataRecordsCompanion(
                trackId: trackId,
                version: version,
                contentHash: contentHash,
                lastImportedAt: lastImportedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                Value<int> version = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required DateTime lastImportedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataRecordsCompanion.insert(
                trackId: trackId,
                version: version,
                contentHash: contentHash,
                lastImportedAt: lastImportedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackMetadataRecordsTable, TrackMetadataRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TrackMetadataRecordsTable,
                    TrackMetadataRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackMetadataRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackMetadataRecordsTable,
      TrackMetadataRecord,
      $$TrackMetadataRecordsTableFilterComposer,
      $$TrackMetadataRecordsTableOrderingComposer,
      $$TrackMetadataRecordsTableAnnotationComposer,
      $$TrackMetadataRecordsTableCreateCompanionBuilder,
      $$TrackMetadataRecordsTableUpdateCompanionBuilder,
      (
        TrackMetadataRecord,
        BaseReferences<
          _$AppDatabase,
          $TrackMetadataRecordsTable,
          TrackMetadataRecord
        >,
      ),
      TrackMetadataRecord,
      PrefetchHooks Function()
    >;
typedef $$ExerciseBaselinesTableCreateCompanionBuilder =
    ExerciseBaselinesCompanion Function({
      required String exerciseId,
      required double workingWeightKg,
      Value<int> referenceSets,
      Value<int> referenceReps,
      required String loadType,
      Value<double?> barWeightKg,
      Value<String?> availablePlatesCsv,
      Value<String?> availableDumbbellsCsv,
      Value<double?> machineIncrementKg,
      required DateTime configuredAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ExerciseBaselinesTableUpdateCompanionBuilder =
    ExerciseBaselinesCompanion Function({
      Value<String> exerciseId,
      Value<double> workingWeightKg,
      Value<int> referenceSets,
      Value<int> referenceReps,
      Value<String> loadType,
      Value<double?> barWeightKg,
      Value<String?> availablePlatesCsv,
      Value<String?> availableDumbbellsCsv,
      Value<double?> machineIncrementKg,
      Value<DateTime> configuredAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ExerciseBaselinesTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseBaselinesTable> {
  $$ExerciseBaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get workingWeightKg => $composableBuilder(
    column: $table.workingWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceSets => $composableBuilder(
    column: $table.referenceSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceReps => $composableBuilder(
    column: $table.referenceReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loadType => $composableBuilder(
    column: $table.loadType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get barWeightKg => $composableBuilder(
    column: $table.barWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availablePlatesCsv => $composableBuilder(
    column: $table.availablePlatesCsv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availableDumbbellsCsv => $composableBuilder(
    column: $table.availableDumbbellsCsv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get machineIncrementKg => $composableBuilder(
    column: $table.machineIncrementKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseBaselinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseBaselinesTable> {
  $$ExerciseBaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get workingWeightKg => $composableBuilder(
    column: $table.workingWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceSets => $composableBuilder(
    column: $table.referenceSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceReps => $composableBuilder(
    column: $table.referenceReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loadType => $composableBuilder(
    column: $table.loadType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get barWeightKg => $composableBuilder(
    column: $table.barWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availablePlatesCsv => $composableBuilder(
    column: $table.availablePlatesCsv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableDumbbellsCsv => $composableBuilder(
    column: $table.availableDumbbellsCsv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get machineIncrementKg => $composableBuilder(
    column: $table.machineIncrementKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseBaselinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseBaselinesTable> {
  $$ExerciseBaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get workingWeightKg => $composableBuilder(
    column: $table.workingWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referenceSets => $composableBuilder(
    column: $table.referenceSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referenceReps => $composableBuilder(
    column: $table.referenceReps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loadType =>
      $composableBuilder(column: $table.loadType, builder: (column) => column);

  GeneratedColumn<double> get barWeightKg => $composableBuilder(
    column: $table.barWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availablePlatesCsv => $composableBuilder(
    column: $table.availablePlatesCsv,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availableDumbbellsCsv => $composableBuilder(
    column: $table.availableDumbbellsCsv,
    builder: (column) => column,
  );

  GeneratedColumn<double> get machineIncrementKg => $composableBuilder(
    column: $table.machineIncrementKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get configuredAt => $composableBuilder(
    column: $table.configuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExerciseBaselinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseBaselinesTable,
          ExerciseBaseline,
          $$ExerciseBaselinesTableFilterComposer,
          $$ExerciseBaselinesTableOrderingComposer,
          $$ExerciseBaselinesTableAnnotationComposer,
          $$ExerciseBaselinesTableCreateCompanionBuilder,
          $$ExerciseBaselinesTableUpdateCompanionBuilder,
          (
            ExerciseBaseline,
            BaseReferences<
              _$AppDatabase,
              $ExerciseBaselinesTable,
              ExerciseBaseline
            >,
          ),
          ExerciseBaseline,
          PrefetchHooks Function()
        > {
  $$ExerciseBaselinesTableTableManager(
    _$AppDatabase db,
    $ExerciseBaselinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseBaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseBaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseBaselinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<double> workingWeightKg = const Value.absent(),
                Value<int> referenceSets = const Value.absent(),
                Value<int> referenceReps = const Value.absent(),
                Value<String> loadType = const Value.absent(),
                Value<double?> barWeightKg = const Value.absent(),
                Value<String?> availablePlatesCsv = const Value.absent(),
                Value<String?> availableDumbbellsCsv = const Value.absent(),
                Value<double?> machineIncrementKg = const Value.absent(),
                Value<DateTime> configuredAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseBaselinesCompanion(
                exerciseId: exerciseId,
                workingWeightKg: workingWeightKg,
                referenceSets: referenceSets,
                referenceReps: referenceReps,
                loadType: loadType,
                barWeightKg: barWeightKg,
                availablePlatesCsv: availablePlatesCsv,
                availableDumbbellsCsv: availableDumbbellsCsv,
                machineIncrementKg: machineIncrementKg,
                configuredAt: configuredAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required double workingWeightKg,
                Value<int> referenceSets = const Value.absent(),
                Value<int> referenceReps = const Value.absent(),
                required String loadType,
                Value<double?> barWeightKg = const Value.absent(),
                Value<String?> availablePlatesCsv = const Value.absent(),
                Value<String?> availableDumbbellsCsv = const Value.absent(),
                Value<double?> machineIncrementKg = const Value.absent(),
                required DateTime configuredAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseBaselinesCompanion.insert(
                exerciseId: exerciseId,
                workingWeightKg: workingWeightKg,
                referenceSets: referenceSets,
                referenceReps: referenceReps,
                loadType: loadType,
                barWeightKg: barWeightKg,
                availablePlatesCsv: availablePlatesCsv,
                availableDumbbellsCsv: availableDumbbellsCsv,
                machineIncrementKg: machineIncrementKg,
                configuredAt: configuredAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseBaselinesTable, ExerciseBaseline>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseBaselinesTable,
                    ExerciseBaseline
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseBaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseBaselinesTable,
      ExerciseBaseline,
      $$ExerciseBaselinesTableFilterComposer,
      $$ExerciseBaselinesTableOrderingComposer,
      $$ExerciseBaselinesTableAnnotationComposer,
      $$ExerciseBaselinesTableCreateCompanionBuilder,
      $$ExerciseBaselinesTableUpdateCompanionBuilder,
      (
        ExerciseBaseline,
        BaseReferences<
          _$AppDatabase,
          $ExerciseBaselinesTable,
          ExerciseBaseline
        >,
      ),
      ExerciseBaseline,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$WorkoutTemplatesTableTableManager get workoutTemplates =>
      $$WorkoutTemplatesTableTableManager(_db, _db.workoutTemplates);
  $$ScheduleDaysTableTableManager get scheduleDays =>
      $$ScheduleDaysTableTableManager(_db, _db.scheduleDays);
  $$TemplateExercisesTableTableManager get templateExercises =>
      $$TemplateExercisesTableTableManager(_db, _db.templateExercises);
  $$TemplateSetsTableTableManager get templateSets =>
      $$TemplateSetsTableTableManager(_db, _db.templateSets);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$SessionExercisesTableTableManager get sessionExercises =>
      $$SessionExercisesTableTableManager(_db, _db.sessionExercises);
  $$SessionSetsTableTableManager get sessionSets =>
      $$SessionSetsTableTableManager(_db, _db.sessionSets);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$ProgressPhotosTableTableManager get progressPhotos =>
      $$ProgressPhotosTableTableManager(_db, _db.progressPhotos);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$LevelAttemptsTableTableManager get levelAttempts =>
      $$LevelAttemptsTableTableManager(_db, _db.levelAttempts);
  $$LevelProgressRecordsTableTableManager get levelProgressRecords =>
      $$LevelProgressRecordsTableTableManager(_db, _db.levelProgressRecords);
  $$TrackMetadataRecordsTableTableManager get trackMetadataRecords =>
      $$TrackMetadataRecordsTableTableManager(_db, _db.trackMetadataRecords);
  $$ExerciseBaselinesTableTableManager get exerciseBaselines =>
      $$ExerciseBaselinesTableTableManager(_db, _db.exerciseBaselines);
}
