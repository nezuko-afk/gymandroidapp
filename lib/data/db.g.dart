// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $FoodsTable extends Foods with TableInfo<$FoodsTable, Food> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameLocalMeta = const VerificationMeta('nameLocal');
  @override
  late final GeneratedColumn<String> nameLocal = GeneratedColumn<String>(
    'name_local',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcal100Meta = const VerificationMeta('kcal100');
  @override
  late final GeneratedColumn<double> kcal100 = GeneratedColumn<double>(
    'kcal100',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protein100Meta = const VerificationMeta('protein100');
  @override
  late final GeneratedColumn<double> protein100 = GeneratedColumn<double>(
    'protein100',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbs100Meta = const VerificationMeta('carbs100');
  @override
  late final GeneratedColumn<double> carbs100 = GeneratedColumn<double>(
    'carbs100',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fat100Meta = const VerificationMeta('fat100');
  @override
  late final GeneratedColumn<double> fat100 = GeneratedColumn<double>(
    'fat100',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDenseMeta = const VerificationMeta('isDense');
  @override
  late final GeneratedColumn<bool> isDense = GeneratedColumn<bool>(
    'is_dense',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_dense" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLiquidMeta = const VerificationMeta('isLiquid');
  @override
  late final GeneratedColumn<bool> isLiquid = GeneratedColumn<bool>(
    'is_liquid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_liquid" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unitsJsonMeta = const VerificationMeta('unitsJson');
  @override
  late final GeneratedColumn<String> unitsJson = GeneratedColumn<String>(
    'units_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nameLocal,
    category,
    kcal100,
    protein100,
    carbs100,
    fat100,
    isDense,
    isLiquid,
    unitsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(Insertable<Food> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_local')) {
      context.handle(_nameLocalMeta, nameLocal.isAcceptableOrUnknown(data['name_local']!, _nameLocalMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('kcal100')) {
      context.handle(_kcal100Meta, kcal100.isAcceptableOrUnknown(data['kcal100']!, _kcal100Meta));
    } else if (isInserting) {
      context.missing(_kcal100Meta);
    }
    if (data.containsKey('protein100')) {
      context.handle(_protein100Meta, protein100.isAcceptableOrUnknown(data['protein100']!, _protein100Meta));
    } else if (isInserting) {
      context.missing(_protein100Meta);
    }
    if (data.containsKey('carbs100')) {
      context.handle(_carbs100Meta, carbs100.isAcceptableOrUnknown(data['carbs100']!, _carbs100Meta));
    } else if (isInserting) {
      context.missing(_carbs100Meta);
    }
    if (data.containsKey('fat100')) {
      context.handle(_fat100Meta, fat100.isAcceptableOrUnknown(data['fat100']!, _fat100Meta));
    } else if (isInserting) {
      context.missing(_fat100Meta);
    }
    if (data.containsKey('is_dense')) {
      context.handle(_isDenseMeta, isDense.isAcceptableOrUnknown(data['is_dense']!, _isDenseMeta));
    }
    if (data.containsKey('is_liquid')) {
      context.handle(_isLiquidMeta, isLiquid.isAcceptableOrUnknown(data['is_liquid']!, _isLiquidMeta));
    }
    if (data.containsKey('units_json')) {
      context.handle(_unitsJsonMeta, unitsJson.isAcceptableOrUnknown(data['units_json']!, _unitsJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Food map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Food(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      nameLocal: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name_local']),
      category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category']),
      kcal100: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}kcal100'])!,
      protein100: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}protein100'])!,
      carbs100: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}carbs100'])!,
      fat100: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}fat100'])!,
      isDense: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_dense'])!,
      isLiquid: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_liquid'])!,
      unitsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}units_json'])!,
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }
}

class Food extends DataClass implements Insertable<Food> {
  final String id;
  final String name;
  final String? nameLocal;
  final String? category;
  final double kcal100;
  final double protein100;
  final double carbs100;
  final double fat100;
  final bool isDense;
  final bool isLiquid;

  /// JSON list of {"unit": "katori", "grams": 150}.
  final String unitsJson;
  const Food({
    required this.id,
    required this.name,
    this.nameLocal,
    this.category,
    required this.kcal100,
    required this.protein100,
    required this.carbs100,
    required this.fat100,
    required this.isDense,
    required this.isLiquid,
    required this.unitsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nameLocal != null) {
      map['name_local'] = Variable<String>(nameLocal);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['kcal100'] = Variable<double>(kcal100);
    map['protein100'] = Variable<double>(protein100);
    map['carbs100'] = Variable<double>(carbs100);
    map['fat100'] = Variable<double>(fat100);
    map['is_dense'] = Variable<bool>(isDense);
    map['is_liquid'] = Variable<bool>(isLiquid);
    map['units_json'] = Variable<String>(unitsJson);
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      id: Value(id),
      name: Value(name),
      nameLocal: nameLocal == null && nullToAbsent ? const Value.absent() : Value(nameLocal),
      category: category == null && nullToAbsent ? const Value.absent() : Value(category),
      kcal100: Value(kcal100),
      protein100: Value(protein100),
      carbs100: Value(carbs100),
      fat100: Value(fat100),
      isDense: Value(isDense),
      isLiquid: Value(isLiquid),
      unitsJson: Value(unitsJson),
    );
  }

  factory Food.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Food(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nameLocal: serializer.fromJson<String?>(json['nameLocal']),
      category: serializer.fromJson<String?>(json['category']),
      kcal100: serializer.fromJson<double>(json['kcal100']),
      protein100: serializer.fromJson<double>(json['protein100']),
      carbs100: serializer.fromJson<double>(json['carbs100']),
      fat100: serializer.fromJson<double>(json['fat100']),
      isDense: serializer.fromJson<bool>(json['isDense']),
      isLiquid: serializer.fromJson<bool>(json['isLiquid']),
      unitsJson: serializer.fromJson<String>(json['unitsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nameLocal': serializer.toJson<String?>(nameLocal),
      'category': serializer.toJson<String?>(category),
      'kcal100': serializer.toJson<double>(kcal100),
      'protein100': serializer.toJson<double>(protein100),
      'carbs100': serializer.toJson<double>(carbs100),
      'fat100': serializer.toJson<double>(fat100),
      'isDense': serializer.toJson<bool>(isDense),
      'isLiquid': serializer.toJson<bool>(isLiquid),
      'unitsJson': serializer.toJson<String>(unitsJson),
    };
  }

  Food copyWith({
    String? id,
    String? name,
    Value<String?> nameLocal = const Value.absent(),
    Value<String?> category = const Value.absent(),
    double? kcal100,
    double? protein100,
    double? carbs100,
    double? fat100,
    bool? isDense,
    bool? isLiquid,
    String? unitsJson,
  }) => Food(
    id: id ?? this.id,
    name: name ?? this.name,
    nameLocal: nameLocal.present ? nameLocal.value : this.nameLocal,
    category: category.present ? category.value : this.category,
    kcal100: kcal100 ?? this.kcal100,
    protein100: protein100 ?? this.protein100,
    carbs100: carbs100 ?? this.carbs100,
    fat100: fat100 ?? this.fat100,
    isDense: isDense ?? this.isDense,
    isLiquid: isLiquid ?? this.isLiquid,
    unitsJson: unitsJson ?? this.unitsJson,
  );
  Food copyWithCompanion(FoodsCompanion data) {
    return Food(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nameLocal: data.nameLocal.present ? data.nameLocal.value : this.nameLocal,
      category: data.category.present ? data.category.value : this.category,
      kcal100: data.kcal100.present ? data.kcal100.value : this.kcal100,
      protein100: data.protein100.present ? data.protein100.value : this.protein100,
      carbs100: data.carbs100.present ? data.carbs100.value : this.carbs100,
      fat100: data.fat100.present ? data.fat100.value : this.fat100,
      isDense: data.isDense.present ? data.isDense.value : this.isDense,
      isLiquid: data.isLiquid.present ? data.isLiquid.value : this.isLiquid,
      unitsJson: data.unitsJson.present ? data.unitsJson.value : this.unitsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Food(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameLocal: $nameLocal, ')
          ..write('category: $category, ')
          ..write('kcal100: $kcal100, ')
          ..write('protein100: $protein100, ')
          ..write('carbs100: $carbs100, ')
          ..write('fat100: $fat100, ')
          ..write('isDense: $isDense, ')
          ..write('isLiquid: $isLiquid, ')
          ..write('unitsJson: $unitsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, nameLocal, category, kcal100, protein100, carbs100, fat100, isDense, isLiquid, unitsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Food &&
          other.id == this.id &&
          other.name == this.name &&
          other.nameLocal == this.nameLocal &&
          other.category == this.category &&
          other.kcal100 == this.kcal100 &&
          other.protein100 == this.protein100 &&
          other.carbs100 == this.carbs100 &&
          other.fat100 == this.fat100 &&
          other.isDense == this.isDense &&
          other.isLiquid == this.isLiquid &&
          other.unitsJson == this.unitsJson);
}

class FoodsCompanion extends UpdateCompanion<Food> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> nameLocal;
  final Value<String?> category;
  final Value<double> kcal100;
  final Value<double> protein100;
  final Value<double> carbs100;
  final Value<double> fat100;
  final Value<bool> isDense;
  final Value<bool> isLiquid;
  final Value<String> unitsJson;
  final Value<int> rowid;
  const FoodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nameLocal = const Value.absent(),
    this.category = const Value.absent(),
    this.kcal100 = const Value.absent(),
    this.protein100 = const Value.absent(),
    this.carbs100 = const Value.absent(),
    this.fat100 = const Value.absent(),
    this.isDense = const Value.absent(),
    this.isLiquid = const Value.absent(),
    this.unitsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodsCompanion.insert({
    required String id,
    required String name,
    this.nameLocal = const Value.absent(),
    this.category = const Value.absent(),
    required double kcal100,
    required double protein100,
    required double carbs100,
    required double fat100,
    this.isDense = const Value.absent(),
    this.isLiquid = const Value.absent(),
    this.unitsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kcal100 = Value(kcal100),
       protein100 = Value(protein100),
       carbs100 = Value(carbs100),
       fat100 = Value(fat100);
  static Insertable<Food> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nameLocal,
    Expression<String>? category,
    Expression<double>? kcal100,
    Expression<double>? protein100,
    Expression<double>? carbs100,
    Expression<double>? fat100,
    Expression<bool>? isDense,
    Expression<bool>? isLiquid,
    Expression<String>? unitsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nameLocal != null) 'name_local': nameLocal,
      if (category != null) 'category': category,
      if (kcal100 != null) 'kcal100': kcal100,
      if (protein100 != null) 'protein100': protein100,
      if (carbs100 != null) 'carbs100': carbs100,
      if (fat100 != null) 'fat100': fat100,
      if (isDense != null) 'is_dense': isDense,
      if (isLiquid != null) 'is_liquid': isLiquid,
      if (unitsJson != null) 'units_json': unitsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? nameLocal,
    Value<String?>? category,
    Value<double>? kcal100,
    Value<double>? protein100,
    Value<double>? carbs100,
    Value<double>? fat100,
    Value<bool>? isDense,
    Value<bool>? isLiquid,
    Value<String>? unitsJson,
    Value<int>? rowid,
  }) {
    return FoodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nameLocal: nameLocal ?? this.nameLocal,
      category: category ?? this.category,
      kcal100: kcal100 ?? this.kcal100,
      protein100: protein100 ?? this.protein100,
      carbs100: carbs100 ?? this.carbs100,
      fat100: fat100 ?? this.fat100,
      isDense: isDense ?? this.isDense,
      isLiquid: isLiquid ?? this.isLiquid,
      unitsJson: unitsJson ?? this.unitsJson,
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
    if (nameLocal.present) {
      map['name_local'] = Variable<String>(nameLocal.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (kcal100.present) {
      map['kcal100'] = Variable<double>(kcal100.value);
    }
    if (protein100.present) {
      map['protein100'] = Variable<double>(protein100.value);
    }
    if (carbs100.present) {
      map['carbs100'] = Variable<double>(carbs100.value);
    }
    if (fat100.present) {
      map['fat100'] = Variable<double>(fat100.value);
    }
    if (isDense.present) {
      map['is_dense'] = Variable<bool>(isDense.value);
    }
    if (isLiquid.present) {
      map['is_liquid'] = Variable<bool>(isLiquid.value);
    }
    if (unitsJson.present) {
      map['units_json'] = Variable<String>(unitsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameLocal: $nameLocal, ')
          ..write('category: $category, ')
          ..write('kcal100: $kcal100, ')
          ..write('protein100: $protein100, ')
          ..write('carbs100: $carbs100, ')
          ..write('fat100: $fat100, ')
          ..write('isDense: $isDense, ')
          ..write('isLiquid: $isLiquid, ')
          ..write('unitsJson: $unitsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SlotsTable extends Slots with TableInfo<$SlotsTable, Slot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SlotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _timeHhmmMeta = const VerificationMeta('timeHhmm');
  @override
  late final GeneratedColumn<String> timeHhmm = GeneratedColumn<String>(
    'time_hhmm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, timeHhmm, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'slots';
  @override
  VerificationContext validateIntegrity(Insertable<Slot> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('time_hhmm')) {
      context.handle(_timeHhmmMeta, timeHhmm.isAcceptableOrUnknown(data['time_hhmm']!, _timeHhmmMeta));
    } else if (isInserting) {
      context.missing(_timeHhmmMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Slot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Slot(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      timeHhmm: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}time_hhmm'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $SlotsTable createAlias(String alias) {
    return $SlotsTable(attachedDatabase, alias);
  }
}

class Slot extends DataClass implements Insertable<Slot> {
  final String id;
  final String name;
  final String timeHhmm;
  final int sortOrder;
  const Slot({required this.id, required this.name, required this.timeHhmm, required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['time_hhmm'] = Variable<String>(timeHhmm);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SlotsCompanion toCompanion(bool nullToAbsent) {
    return SlotsCompanion(id: Value(id), name: Value(name), timeHhmm: Value(timeHhmm), sortOrder: Value(sortOrder));
  }

  factory Slot.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Slot(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      timeHhmm: serializer.fromJson<String>(json['timeHhmm']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'timeHhmm': serializer.toJson<String>(timeHhmm),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Slot copyWith({String? id, String? name, String? timeHhmm, int? sortOrder}) => Slot(
    id: id ?? this.id,
    name: name ?? this.name,
    timeHhmm: timeHhmm ?? this.timeHhmm,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Slot copyWithCompanion(SlotsCompanion data) {
    return Slot(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      timeHhmm: data.timeHhmm.present ? data.timeHhmm.value : this.timeHhmm,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Slot(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeHhmm: $timeHhmm, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, timeHhmm, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Slot &&
          other.id == this.id &&
          other.name == this.name &&
          other.timeHhmm == this.timeHhmm &&
          other.sortOrder == this.sortOrder);
}

class SlotsCompanion extends UpdateCompanion<Slot> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> timeHhmm;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SlotsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.timeHhmm = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SlotsCompanion.insert({
    required String id,
    required String name,
    required String timeHhmm,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       timeHhmm = Value(timeHhmm),
       sortOrder = Value(sortOrder);
  static Insertable<Slot> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? timeHhmm,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (timeHhmm != null) 'time_hhmm': timeHhmm,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SlotsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? timeHhmm,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SlotsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      timeHhmm: timeHhmm ?? this.timeHhmm,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (timeHhmm.present) {
      map['time_hhmm'] = Variable<String>(timeHhmm.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SlotsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeHhmm: $timeHhmm, ')
          ..write('sortOrder: $sortOrder, ')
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
  static const VerificationMeta _clientIdMeta = const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta('logDate');
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodNameMeta = const VerificationMeta('foodName');
  @override
  late final GeneratedColumn<String> foodName = GeneratedColumn<String>(
    'food_name',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta('protein');
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientId,
    logDate,
    slotId,
    foodId,
    foodName,
    unit,
    qty,
    grams,
    kcal,
    protein,
    carbs,
    fat,
    updatedAt,
    dirty,
    deleted,
    syncError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_logs';
  @override
  VerificationContext validateIntegrity(Insertable<MealLog> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta, clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('log_date')) {
      context.handle(_logDateMeta, logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta));
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(_slotIdMeta, slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(_foodIdMeta, foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta));
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('food_name')) {
      context.handle(_foodNameMeta, foodName.isAcceptableOrUnknown(data['food_name']!, _foodNameMeta));
    } else if (isInserting) {
      context.missing(_foodNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(_unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    }
    if (data.containsKey('qty')) {
      context.handle(_qtyMeta, qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta));
    }
    if (data.containsKey('grams')) {
      context.handle(_gramsMeta, grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta));
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(_kcalMeta, kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta));
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein')) {
      context.handle(_proteinMeta, protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta));
    } else if (isInserting) {
      context.missing(_proteinMeta);
    }
    if (data.containsKey('carbs')) {
      context.handle(_carbsMeta, carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta));
    } else if (isInserting) {
      context.missing(_carbsMeta);
    }
    if (data.containsKey('fat')) {
      context.handle(_fatMeta, fat.isAcceptableOrUnknown(data['fat']!, _fatMeta));
    } else if (isInserting) {
      context.missing(_fatMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(_dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta, syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  MealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLog(
      clientId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      logDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}log_date'])!,
      slotId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}slot_id']),
      foodId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}food_id'])!,
      foodName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}food_name'])!,
      unit: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}unit']),
      qty: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}qty']),
      grams: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}grams'])!,
      kcal: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}kcal'])!,
      protein: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}protein'])!,
      carbs: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}carbs'])!,
      fat: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}fat'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      syncError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final String clientId;
  final String logDate;
  final String? slotId;
  final String foodId;
  final String foodName;
  final String? unit;
  final double? qty;
  final double grams;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final String updatedAt;
  final bool dirty;
  final bool deleted;
  final String? syncError;
  const MealLog({
    required this.clientId,
    required this.logDate,
    this.slotId,
    required this.foodId,
    required this.foodName,
    this.unit,
    this.qty,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.updatedAt,
    required this.dirty,
    required this.deleted,
    this.syncError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['log_date'] = Variable<String>(logDate);
    if (!nullToAbsent || slotId != null) {
      map['slot_id'] = Variable<String>(slotId);
    }
    map['food_id'] = Variable<String>(foodId);
    map['food_name'] = Variable<String>(foodName);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<double>(qty);
    }
    map['grams'] = Variable<double>(grams);
    map['kcal'] = Variable<double>(kcal);
    map['protein'] = Variable<double>(protein);
    map['carbs'] = Variable<double>(carbs);
    map['fat'] = Variable<double>(fat);
    map['updated_at'] = Variable<String>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      clientId: Value(clientId),
      logDate: Value(logDate),
      slotId: slotId == null && nullToAbsent ? const Value.absent() : Value(slotId),
      foodId: Value(foodId),
      foodName: Value(foodName),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      grams: Value(grams),
      kcal: Value(kcal),
      protein: Value(protein),
      carbs: Value(carbs),
      fat: Value(fat),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
      deleted: Value(deleted),
      syncError: syncError == null && nullToAbsent ? const Value.absent() : Value(syncError),
    );
  }

  factory MealLog.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      clientId: serializer.fromJson<String>(json['clientId']),
      logDate: serializer.fromJson<String>(json['logDate']),
      slotId: serializer.fromJson<String?>(json['slotId']),
      foodId: serializer.fromJson<String>(json['foodId']),
      foodName: serializer.fromJson<String>(json['foodName']),
      unit: serializer.fromJson<String?>(json['unit']),
      qty: serializer.fromJson<double?>(json['qty']),
      grams: serializer.fromJson<double>(json['grams']),
      kcal: serializer.fromJson<double>(json['kcal']),
      protein: serializer.fromJson<double>(json['protein']),
      carbs: serializer.fromJson<double>(json['carbs']),
      fat: serializer.fromJson<double>(json['fat']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'logDate': serializer.toJson<String>(logDate),
      'slotId': serializer.toJson<String?>(slotId),
      'foodId': serializer.toJson<String>(foodId),
      'foodName': serializer.toJson<String>(foodName),
      'unit': serializer.toJson<String?>(unit),
      'qty': serializer.toJson<double?>(qty),
      'grams': serializer.toJson<double>(grams),
      'kcal': serializer.toJson<double>(kcal),
      'protein': serializer.toJson<double>(protein),
      'carbs': serializer.toJson<double>(carbs),
      'fat': serializer.toJson<double>(fat),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'deleted': serializer.toJson<bool>(deleted),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  MealLog copyWith({
    String? clientId,
    String? logDate,
    Value<String?> slotId = const Value.absent(),
    String? foodId,
    String? foodName,
    Value<String?> unit = const Value.absent(),
    Value<double?> qty = const Value.absent(),
    double? grams,
    double? kcal,
    double? protein,
    double? carbs,
    double? fat,
    String? updatedAt,
    bool? dirty,
    bool? deleted,
    Value<String?> syncError = const Value.absent(),
  }) => MealLog(
    clientId: clientId ?? this.clientId,
    logDate: logDate ?? this.logDate,
    slotId: slotId.present ? slotId.value : this.slotId,
    foodId: foodId ?? this.foodId,
    foodName: foodName ?? this.foodName,
    unit: unit.present ? unit.value : this.unit,
    qty: qty.present ? qty.value : this.qty,
    grams: grams ?? this.grams,
    kcal: kcal ?? this.kcal,
    protein: protein ?? this.protein,
    carbs: carbs ?? this.carbs,
    fat: fat ?? this.fat,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
    deleted: deleted ?? this.deleted,
    syncError: syncError.present ? syncError.value : this.syncError,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      foodName: data.foodName.present ? data.foodName.value : this.foodName,
      unit: data.unit.present ? data.unit.value : this.unit,
      qty: data.qty.present ? data.qty.value : this.qty,
      grams: data.grams.present ? data.grams.value : this.grams,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('clientId: $clientId, ')
          ..write('logDate: $logDate, ')
          ..write('slotId: $slotId, ')
          ..write('foodId: $foodId, ')
          ..write('foodName: $foodName, ')
          ..write('unit: $unit, ')
          ..write('qty: $qty, ')
          ..write('grams: $grams, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientId,
    logDate,
    slotId,
    foodId,
    foodName,
    unit,
    qty,
    grams,
    kcal,
    protein,
    carbs,
    fat,
    updatedAt,
    dirty,
    deleted,
    syncError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.clientId == this.clientId &&
          other.logDate == this.logDate &&
          other.slotId == this.slotId &&
          other.foodId == this.foodId &&
          other.foodName == this.foodName &&
          other.unit == this.unit &&
          other.qty == this.qty &&
          other.grams == this.grams &&
          other.kcal == this.kcal &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty &&
          other.deleted == this.deleted &&
          other.syncError == this.syncError);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<String> clientId;
  final Value<String> logDate;
  final Value<String?> slotId;
  final Value<String> foodId;
  final Value<String> foodName;
  final Value<String?> unit;
  final Value<double?> qty;
  final Value<double> grams;
  final Value<double> kcal;
  final Value<double> protein;
  final Value<double> carbs;
  final Value<double> fat;
  final Value<String> updatedAt;
  final Value<bool> dirty;
  final Value<bool> deleted;
  final Value<String?> syncError;
  final Value<int> rowid;
  const MealLogsCompanion({
    this.clientId = const Value.absent(),
    this.logDate = const Value.absent(),
    this.slotId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.foodName = const Value.absent(),
    this.unit = const Value.absent(),
    this.qty = const Value.absent(),
    this.grams = const Value.absent(),
    this.kcal = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealLogsCompanion.insert({
    required String clientId,
    required String logDate,
    this.slotId = const Value.absent(),
    required String foodId,
    required String foodName,
    this.unit = const Value.absent(),
    this.qty = const Value.absent(),
    required double grams,
    required double kcal,
    required double protein,
    required double carbs,
    required double fat,
    required String updatedAt,
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       logDate = Value(logDate),
       foodId = Value(foodId),
       foodName = Value(foodName),
       grams = Value(grams),
       kcal = Value(kcal),
       protein = Value(protein),
       carbs = Value(carbs),
       fat = Value(fat),
       updatedAt = Value(updatedAt);
  static Insertable<MealLog> custom({
    Expression<String>? clientId,
    Expression<String>? logDate,
    Expression<String>? slotId,
    Expression<String>? foodId,
    Expression<String>? foodName,
    Expression<String>? unit,
    Expression<double>? qty,
    Expression<double>? grams,
    Expression<double>? kcal,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fat,
    Expression<String>? updatedAt,
    Expression<bool>? dirty,
    Expression<bool>? deleted,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (logDate != null) 'log_date': logDate,
      if (slotId != null) 'slot_id': slotId,
      if (foodId != null) 'food_id': foodId,
      if (foodName != null) 'food_name': foodName,
      if (unit != null) 'unit': unit,
      if (qty != null) 'qty': qty,
      if (grams != null) 'grams': grams,
      if (kcal != null) 'kcal': kcal,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (deleted != null) 'deleted': deleted,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealLogsCompanion copyWith({
    Value<String>? clientId,
    Value<String>? logDate,
    Value<String?>? slotId,
    Value<String>? foodId,
    Value<String>? foodName,
    Value<String?>? unit,
    Value<double?>? qty,
    Value<double>? grams,
    Value<double>? kcal,
    Value<double>? protein,
    Value<double>? carbs,
    Value<double>? fat,
    Value<String>? updatedAt,
    Value<bool>? dirty,
    Value<bool>? deleted,
    Value<String?>? syncError,
    Value<int>? rowid,
  }) {
    return MealLogsCompanion(
      clientId: clientId ?? this.clientId,
      logDate: logDate ?? this.logDate,
      slotId: slotId ?? this.slotId,
      foodId: foodId ?? this.foodId,
      foodName: foodName ?? this.foodName,
      unit: unit ?? this.unit,
      qty: qty ?? this.qty,
      grams: grams ?? this.grams,
      kcal: kcal ?? this.kcal,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      deleted: deleted ?? this.deleted,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (foodName.present) {
      map['food_name'] = Variable<String>(foodName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('logDate: $logDate, ')
          ..write('slotId: $slotId, ')
          ..write('foodId: $foodId, ')
          ..write('foodName: $foodName, ')
          ..write('unit: $unit, ')
          ..write('qty: $qty, ')
          ..write('grams: $grams, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvTable extends Kv with TableInfo<$KvTable, KvData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(Insertable<KvData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvData(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $KvTable createAlias(String alias) {
    return $KvTable(attachedDatabase, alias);
  }
}

class KvData extends DataClass implements Insertable<KvData> {
  final String key;
  final String value;
  const KvData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvData(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  KvData copyWith({String? key, String? value}) => KvData(key: key ?? this.key, value: value ?? this.value);
  KvData copyWithCompanion(KvCompanion data) {
    return KvData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is KvData && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<KvData> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return KvCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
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
    return (StringBuffer('KvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTable extends Exercises with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta('equipment');
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, muscleGroup, equipment];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(Insertable<Exercise> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(_muscleGroupMeta, muscleGroup.isAcceptableOrUnknown(data['muscle_group']!, _muscleGroupMeta));
    }
    if (data.containsKey('equipment')) {
      context.handle(_equipmentMeta, equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      muscleGroup: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      equipment: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}equipment']),
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }
}

class Exercise extends DataClass implements Insertable<Exercise> {
  final String id;
  final String name;
  final String muscleGroup;
  final String? equipment;
  const Exercise({required this.id, required this.name, required this.muscleGroup, this.equipment});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['muscle_group'] = Variable<String>(muscleGroup);
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      name: Value(name),
      muscleGroup: Value(muscleGroup),
      equipment: equipment == null && nullToAbsent ? const Value.absent() : Value(equipment),
    );
  }

  factory Exercise.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exercise(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      equipment: serializer.fromJson<String?>(json['equipment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'equipment': serializer.toJson<String?>(equipment),
    };
  }

  Exercise copyWith({String? id, String? name, String? muscleGroup, Value<String?> equipment = const Value.absent()}) =>
      Exercise(
        id: id ?? this.id,
        name: name ?? this.name,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        equipment: equipment.present ? equipment.value : this.equipment,
      );
  Exercise copyWithCompanion(ExercisesCompanion data) {
    return Exercise(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      muscleGroup: data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exercise(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('equipment: $equipment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, muscleGroup, equipment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exercise &&
          other.id == this.id &&
          other.name == this.name &&
          other.muscleGroup == this.muscleGroup &&
          other.equipment == this.equipment);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> muscleGroup;
  final Value<String?> equipment;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.equipment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    required String id,
    required String name,
    this.muscleGroup = const Value.absent(),
    this.equipment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Exercise> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? muscleGroup,
    Expression<String>? equipment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (equipment != null) 'equipment': equipment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? muscleGroup,
    Value<String?>? equipment,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      equipment: equipment ?? this.equipment,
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
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('equipment: $equipment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta = const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [clientId, startedAt, endedAt, notes, rev, dirty, deleted];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<WorkoutSession> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta, clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('rev')) {
      context.handle(_revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(_dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      clientId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ended_at']),
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes']),
      rev: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      dirty: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final String clientId;
  final String startedAt;
  final String? endedAt;
  final String? notes;
  final int rev;
  final bool dirty;
  final bool deleted;
  const WorkoutSession({
    required this.clientId,
    required this.startedAt,
    this.endedAt,
    this.notes,
    required this.rev,
    required this.dirty,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(endedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['rev'] = Variable<int>(rev);
    map['dirty'] = Variable<bool>(dirty);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      clientId: Value(clientId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent ? const Value.absent() : Value(endedAt),
      notes: notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      rev: Value(rev),
      dirty: Value(dirty),
      deleted: Value(deleted),
    );
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      clientId: serializer.fromJson<String>(json['clientId']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String?>(json['endedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      rev: serializer.fromJson<int>(json['rev']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String?>(endedAt),
      'notes': serializer.toJson<String?>(notes),
      'rev': serializer.toJson<int>(rev),
      'dirty': serializer.toJson<bool>(dirty),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  WorkoutSession copyWith({
    String? clientId,
    String? startedAt,
    Value<String?> endedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? rev,
    bool? dirty,
    bool? deleted,
  }) => WorkoutSession(
    clientId: clientId ?? this.clientId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    notes: notes.present ? notes.value : this.notes,
    rev: rev ?? this.rev,
    dirty: dirty ?? this.dirty,
    deleted: deleted ?? this.deleted,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      rev: data.rev.present ? data.rev.value : this.rev,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('clientId: $clientId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clientId, startedAt, endedAt, notes, rev, dirty, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.clientId == this.clientId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.notes == this.notes &&
          other.rev == this.rev &&
          other.dirty == this.dirty &&
          other.deleted == this.deleted);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<String> clientId;
  final Value<String> startedAt;
  final Value<String?> endedAt;
  final Value<String?> notes;
  final Value<int> rev;
  final Value<bool> dirty;
  final Value<bool> deleted;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.clientId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    required String clientId,
    required String startedAt,
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSession> custom({
    Expression<String>? clientId,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<String>? notes,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (notes != null) 'notes': notes,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String>? clientId,
    Value<String>? startedAt,
    Value<String?>? endedAt,
    Value<String?>? notes,
    Value<int>? rev,
    Value<bool>? dirty,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      clientId: clientId ?? this.clientId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      notes: notes ?? this.notes,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta = const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionClientIdMeta = const VerificationMeta('sessionClientId');
  @override
  late final GeneratedColumn<String> sessionClientId = GeneratedColumn<String>(
    'session_client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta('exerciseId');
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseNameMeta = const VerificationMeta('exerciseName');
  @override
  late final GeneratedColumn<String> exerciseName = GeneratedColumn<String>(
    'exercise_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNoMeta = const VerificationMeta('setNo');
  @override
  late final GeneratedColumn<int> setNo = GeneratedColumn<int>(
    'set_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setTypeMeta = const VerificationMeta('setType');
  @override
  late final GeneratedColumn<String> setType = GeneratedColumn<String>(
    'set_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientId,
    sessionClientId,
    exerciseId,
    exerciseName,
    setNo,
    reps,
    weightKg,
    setType,
    seq,
    rev,
    dirty,
    deleted,
    syncError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(Insertable<WorkoutSet> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta, clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('session_client_id')) {
      context.handle(
        _sessionClientIdMeta,
        sessionClientId.isAcceptableOrUnknown(data['session_client_id']!, _sessionClientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionClientIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(_exerciseIdMeta, exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta));
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('exercise_name')) {
      context.handle(_exerciseNameMeta, exerciseName.isAcceptableOrUnknown(data['exercise_name']!, _exerciseNameMeta));
    } else if (isInserting) {
      context.missing(_exerciseNameMeta);
    }
    if (data.containsKey('set_no')) {
      context.handle(_setNoMeta, setNo.isAcceptableOrUnknown(data['set_no']!, _setNoMeta));
    } else if (isInserting) {
      context.missing(_setNoMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(_repsMeta, reps.isAcceptableOrUnknown(data['reps']!, _repsMeta));
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta, weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('set_type')) {
      context.handle(_setTypeMeta, setType.isAcceptableOrUnknown(data['set_type']!, _setTypeMeta));
    }
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(_revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(_dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta, syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
      clientId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      sessionClientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_client_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}exercise_id'])!,
      exerciseName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}exercise_name'])!,
      setNo: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}set_no'])!,
      reps: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reps'])!,
      weightKg: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
      setType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}set_type'])!,
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      rev: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      dirty: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      syncError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final String clientId;
  final String sessionClientId;
  final String exerciseId;
  final String exerciseName;
  final int setNo;
  final int reps;
  final double weightKg;
  final String setType;

  /// Logging order within the session (microseconds since epoch).
  final int seq;
  final int rev;
  final bool dirty;
  final bool deleted;
  final String? syncError;
  const WorkoutSet({
    required this.clientId,
    required this.sessionClientId,
    required this.exerciseId,
    required this.exerciseName,
    required this.setNo,
    required this.reps,
    required this.weightKg,
    required this.setType,
    required this.seq,
    required this.rev,
    required this.dirty,
    required this.deleted,
    this.syncError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['session_client_id'] = Variable<String>(sessionClientId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['exercise_name'] = Variable<String>(exerciseName);
    map['set_no'] = Variable<int>(setNo);
    map['reps'] = Variable<int>(reps);
    map['weight_kg'] = Variable<double>(weightKg);
    map['set_type'] = Variable<String>(setType);
    map['seq'] = Variable<int>(seq);
    map['rev'] = Variable<int>(rev);
    map['dirty'] = Variable<bool>(dirty);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      clientId: Value(clientId),
      sessionClientId: Value(sessionClientId),
      exerciseId: Value(exerciseId),
      exerciseName: Value(exerciseName),
      setNo: Value(setNo),
      reps: Value(reps),
      weightKg: Value(weightKg),
      setType: Value(setType),
      seq: Value(seq),
      rev: Value(rev),
      dirty: Value(dirty),
      deleted: Value(deleted),
      syncError: syncError == null && nullToAbsent ? const Value.absent() : Value(syncError),
    );
  }

  factory WorkoutSet.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      clientId: serializer.fromJson<String>(json['clientId']),
      sessionClientId: serializer.fromJson<String>(json['sessionClientId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      exerciseName: serializer.fromJson<String>(json['exerciseName']),
      setNo: serializer.fromJson<int>(json['setNo']),
      reps: serializer.fromJson<int>(json['reps']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      setType: serializer.fromJson<String>(json['setType']),
      seq: serializer.fromJson<int>(json['seq']),
      rev: serializer.fromJson<int>(json['rev']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'sessionClientId': serializer.toJson<String>(sessionClientId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'exerciseName': serializer.toJson<String>(exerciseName),
      'setNo': serializer.toJson<int>(setNo),
      'reps': serializer.toJson<int>(reps),
      'weightKg': serializer.toJson<double>(weightKg),
      'setType': serializer.toJson<String>(setType),
      'seq': serializer.toJson<int>(seq),
      'rev': serializer.toJson<int>(rev),
      'dirty': serializer.toJson<bool>(dirty),
      'deleted': serializer.toJson<bool>(deleted),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  WorkoutSet copyWith({
    String? clientId,
    String? sessionClientId,
    String? exerciseId,
    String? exerciseName,
    int? setNo,
    int? reps,
    double? weightKg,
    String? setType,
    int? seq,
    int? rev,
    bool? dirty,
    bool? deleted,
    Value<String?> syncError = const Value.absent(),
  }) => WorkoutSet(
    clientId: clientId ?? this.clientId,
    sessionClientId: sessionClientId ?? this.sessionClientId,
    exerciseId: exerciseId ?? this.exerciseId,
    exerciseName: exerciseName ?? this.exerciseName,
    setNo: setNo ?? this.setNo,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
    setType: setType ?? this.setType,
    seq: seq ?? this.seq,
    rev: rev ?? this.rev,
    dirty: dirty ?? this.dirty,
    deleted: deleted ?? this.deleted,
    syncError: syncError.present ? syncError.value : this.syncError,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      sessionClientId: data.sessionClientId.present ? data.sessionClientId.value : this.sessionClientId,
      exerciseId: data.exerciseId.present ? data.exerciseId.value : this.exerciseId,
      exerciseName: data.exerciseName.present ? data.exerciseName.value : this.exerciseName,
      setNo: data.setNo.present ? data.setNo.value : this.setNo,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      setType: data.setType.present ? data.setType.value : this.setType,
      seq: data.seq.present ? data.seq.value : this.seq,
      rev: data.rev.present ? data.rev.value : this.rev,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('clientId: $clientId, ')
          ..write('sessionClientId: $sessionClientId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('setNo: $setNo, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('setType: $setType, ')
          ..write('seq: $seq, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientId,
    sessionClientId,
    exerciseId,
    exerciseName,
    setNo,
    reps,
    weightKg,
    setType,
    seq,
    rev,
    dirty,
    deleted,
    syncError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.clientId == this.clientId &&
          other.sessionClientId == this.sessionClientId &&
          other.exerciseId == this.exerciseId &&
          other.exerciseName == this.exerciseName &&
          other.setNo == this.setNo &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.setType == this.setType &&
          other.seq == this.seq &&
          other.rev == this.rev &&
          other.dirty == this.dirty &&
          other.deleted == this.deleted &&
          other.syncError == this.syncError);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<String> clientId;
  final Value<String> sessionClientId;
  final Value<String> exerciseId;
  final Value<String> exerciseName;
  final Value<int> setNo;
  final Value<int> reps;
  final Value<double> weightKg;
  final Value<String> setType;
  final Value<int> seq;
  final Value<int> rev;
  final Value<bool> dirty;
  final Value<bool> deleted;
  final Value<String?> syncError;
  final Value<int> rowid;
  const WorkoutSetsCompanion({
    this.clientId = const Value.absent(),
    this.sessionClientId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.exerciseName = const Value.absent(),
    this.setNo = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.setType = const Value.absent(),
    this.seq = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    required String clientId,
    required String sessionClientId,
    required String exerciseId,
    required String exerciseName,
    required int setNo,
    required int reps,
    required double weightKg,
    this.setType = const Value.absent(),
    required int seq,
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.deleted = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       sessionClientId = Value(sessionClientId),
       exerciseId = Value(exerciseId),
       exerciseName = Value(exerciseName),
       setNo = Value(setNo),
       reps = Value(reps),
       weightKg = Value(weightKg),
       seq = Value(seq);
  static Insertable<WorkoutSet> custom({
    Expression<String>? clientId,
    Expression<String>? sessionClientId,
    Expression<String>? exerciseId,
    Expression<String>? exerciseName,
    Expression<int>? setNo,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<String>? setType,
    Expression<int>? seq,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<bool>? deleted,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (sessionClientId != null) 'session_client_id': sessionClientId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (exerciseName != null) 'exercise_name': exerciseName,
      if (setNo != null) 'set_no': setNo,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (setType != null) 'set_type': setType,
      if (seq != null) 'seq': seq,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (deleted != null) 'deleted': deleted,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<String>? clientId,
    Value<String>? sessionClientId,
    Value<String>? exerciseId,
    Value<String>? exerciseName,
    Value<int>? setNo,
    Value<int>? reps,
    Value<double>? weightKg,
    Value<String>? setType,
    Value<int>? seq,
    Value<int>? rev,
    Value<bool>? dirty,
    Value<bool>? deleted,
    Value<String?>? syncError,
    Value<int>? rowid,
  }) {
    return WorkoutSetsCompanion(
      clientId: clientId ?? this.clientId,
      sessionClientId: sessionClientId ?? this.sessionClientId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      setNo: setNo ?? this.setNo,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      setType: setType ?? this.setType,
      seq: seq ?? this.seq,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      deleted: deleted ?? this.deleted,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (sessionClientId.present) {
      map['session_client_id'] = Variable<String>(sessionClientId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (exerciseName.present) {
      map['exercise_name'] = Variable<String>(exerciseName.value);
    }
    if (setNo.present) {
      map['set_no'] = Variable<int>(setNo.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(setType.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('sessionClientId: $sessionClientId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('setNo: $setNo, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('setType: $setType, ')
          ..write('seq: $seq, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('deleted: $deleted, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckinsTable extends Checkins with TableInfo<$CheckinsTable, Checkin> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckinsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta = const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta('weekStart');
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta('waistCm');
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _photoTypeMeta = const VerificationMeta('photoType');
  @override
  late final GeneratedColumn<String> photoType = GeneratedColumn<String>(
    'photo_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta('photoPath');
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta('photoKey');
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoStateMeta = const VerificationMeta('photoState');
  @override
  late final GeneratedColumn<String> photoState = GeneratedColumn<String>(
    'photo_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientId,
    weekStart,
    weightKg,
    waistCm,
    note,
    rev,
    dirty,
    photoType,
    photoPath,
    photoKey,
    photoState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checkins';
  @override
  VerificationContext validateIntegrity(Insertable<Checkin> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta, clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(_weekStartMeta, weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta));
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta, weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('waist_cm')) {
      context.handle(_waistCmMeta, waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('rev')) {
      context.handle(_revMeta, rev.isAcceptableOrUnknown(data['rev']!, _revMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(_dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    if (data.containsKey('photo_type')) {
      context.handle(_photoTypeMeta, photoType.isAcceptableOrUnknown(data['photo_type']!, _photoTypeMeta));
    }
    if (data.containsKey('photo_path')) {
      context.handle(_photoPathMeta, photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta));
    }
    if (data.containsKey('photo_key')) {
      context.handle(_photoKeyMeta, photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta));
    }
    if (data.containsKey('photo_state')) {
      context.handle(_photoStateMeta, photoState.isAcceptableOrUnknown(data['photo_state']!, _photoStateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  Checkin map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Checkin(
      clientId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      weekStart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}week_start'])!,
      weightKg: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
      waistCm: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}waist_cm']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
      rev: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rev'])!,
      dirty: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
      photoType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_type']),
      photoPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_path']),
      photoKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_key']),
      photoState: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_state'])!,
    );
  }

  @override
  $CheckinsTable createAlias(String alias) {
    return $CheckinsTable(attachedDatabase, alias);
  }
}

class Checkin extends DataClass implements Insertable<Checkin> {
  final String clientId;
  final String weekStart;
  final double weightKg;
  final double? waistCm;
  final String? note;
  final int rev;
  final bool dirty;

  /// 'front' | 'vein_forearm'. The picture itself is a file on the phone (`photoPath`) until it is
  /// uploaded; then `photoKey` is its place in the cloud bucket. `photoState`: none | pending | uploaded.
  final String? photoType;
  final String? photoPath;
  final String? photoKey;
  final String photoState;
  const Checkin({
    required this.clientId,
    required this.weekStart,
    required this.weightKg,
    this.waistCm,
    this.note,
    required this.rev,
    required this.dirty,
    this.photoType,
    this.photoPath,
    this.photoKey,
    required this.photoState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['week_start'] = Variable<String>(weekStart);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['rev'] = Variable<int>(rev);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || photoType != null) {
      map['photo_type'] = Variable<String>(photoType);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    map['photo_state'] = Variable<String>(photoState);
    return map;
  }

  CheckinsCompanion toCompanion(bool nullToAbsent) {
    return CheckinsCompanion(
      clientId: Value(clientId),
      weekStart: Value(weekStart),
      weightKg: Value(weightKg),
      waistCm: waistCm == null && nullToAbsent ? const Value.absent() : Value(waistCm),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      rev: Value(rev),
      dirty: Value(dirty),
      photoType: photoType == null && nullToAbsent ? const Value.absent() : Value(photoType),
      photoPath: photoPath == null && nullToAbsent ? const Value.absent() : Value(photoPath),
      photoKey: photoKey == null && nullToAbsent ? const Value.absent() : Value(photoKey),
      photoState: Value(photoState),
    );
  }

  factory Checkin.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Checkin(
      clientId: serializer.fromJson<String>(json['clientId']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      note: serializer.fromJson<String?>(json['note']),
      rev: serializer.fromJson<int>(json['rev']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      photoType: serializer.fromJson<String?>(json['photoType']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      photoState: serializer.fromJson<String>(json['photoState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'weekStart': serializer.toJson<String>(weekStart),
      'weightKg': serializer.toJson<double>(weightKg),
      'waistCm': serializer.toJson<double?>(waistCm),
      'note': serializer.toJson<String?>(note),
      'rev': serializer.toJson<int>(rev),
      'dirty': serializer.toJson<bool>(dirty),
      'photoType': serializer.toJson<String?>(photoType),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoKey': serializer.toJson<String?>(photoKey),
      'photoState': serializer.toJson<String>(photoState),
    };
  }

  Checkin copyWith({
    String? clientId,
    String? weekStart,
    double? weightKg,
    Value<double?> waistCm = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? rev,
    bool? dirty,
    Value<String?> photoType = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoKey = const Value.absent(),
    String? photoState,
  }) => Checkin(
    clientId: clientId ?? this.clientId,
    weekStart: weekStart ?? this.weekStart,
    weightKg: weightKg ?? this.weightKg,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    note: note.present ? note.value : this.note,
    rev: rev ?? this.rev,
    dirty: dirty ?? this.dirty,
    photoType: photoType.present ? photoType.value : this.photoType,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    photoState: photoState ?? this.photoState,
  );
  Checkin copyWithCompanion(CheckinsCompanion data) {
    return Checkin(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      note: data.note.present ? data.note.value : this.note,
      rev: data.rev.present ? data.rev.value : this.rev,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      photoType: data.photoType.present ? data.photoType.value : this.photoType,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      photoState: data.photoState.present ? data.photoState.value : this.photoState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Checkin(')
          ..write('clientId: $clientId, ')
          ..write('weekStart: $weekStart, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('note: $note, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('photoType: $photoType, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoKey: $photoKey, ')
          ..write('photoState: $photoState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientId, weekStart, weightKg, waistCm, note, rev, dirty, photoType, photoPath, photoKey, photoState);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Checkin &&
          other.clientId == this.clientId &&
          other.weekStart == this.weekStart &&
          other.weightKg == this.weightKg &&
          other.waistCm == this.waistCm &&
          other.note == this.note &&
          other.rev == this.rev &&
          other.dirty == this.dirty &&
          other.photoType == this.photoType &&
          other.photoPath == this.photoPath &&
          other.photoKey == this.photoKey &&
          other.photoState == this.photoState);
}

class CheckinsCompanion extends UpdateCompanion<Checkin> {
  final Value<String> clientId;
  final Value<String> weekStart;
  final Value<double> weightKg;
  final Value<double?> waistCm;
  final Value<String?> note;
  final Value<int> rev;
  final Value<bool> dirty;
  final Value<String?> photoType;
  final Value<String?> photoPath;
  final Value<String?> photoKey;
  final Value<String> photoState;
  final Value<int> rowid;
  const CheckinsCompanion({
    this.clientId = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.note = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.photoType = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.photoState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckinsCompanion.insert({
    required String clientId,
    required String weekStart,
    required double weightKg,
    this.waistCm = const Value.absent(),
    this.note = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.photoType = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.photoState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       weekStart = Value(weekStart),
       weightKg = Value(weightKg);
  static Insertable<Checkin> custom({
    Expression<String>? clientId,
    Expression<String>? weekStart,
    Expression<double>? weightKg,
    Expression<double>? waistCm,
    Expression<String>? note,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<String>? photoType,
    Expression<String>? photoPath,
    Expression<String>? photoKey,
    Expression<String>? photoState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (weekStart != null) 'week_start': weekStart,
      if (weightKg != null) 'weight_kg': weightKg,
      if (waistCm != null) 'waist_cm': waistCm,
      if (note != null) 'note': note,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (photoType != null) 'photo_type': photoType,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoKey != null) 'photo_key': photoKey,
      if (photoState != null) 'photo_state': photoState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckinsCompanion copyWith({
    Value<String>? clientId,
    Value<String>? weekStart,
    Value<double>? weightKg,
    Value<double?>? waistCm,
    Value<String?>? note,
    Value<int>? rev,
    Value<bool>? dirty,
    Value<String?>? photoType,
    Value<String?>? photoPath,
    Value<String?>? photoKey,
    Value<String>? photoState,
    Value<int>? rowid,
  }) {
    return CheckinsCompanion(
      clientId: clientId ?? this.clientId,
      weekStart: weekStart ?? this.weekStart,
      weightKg: weightKg ?? this.weightKg,
      waistCm: waistCm ?? this.waistCm,
      note: note ?? this.note,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      photoType: photoType ?? this.photoType,
      photoPath: photoPath ?? this.photoPath,
      photoKey: photoKey ?? this.photoKey,
      photoState: photoState ?? this.photoState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (photoType.present) {
      map['photo_type'] = Variable<String>(photoType.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (photoState.present) {
      map['photo_state'] = Variable<String>(photoState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckinsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('weekStart: $weekStart, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('note: $note, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('photoType: $photoType, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoKey: $photoKey, ')
          ..write('photoState: $photoState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealTemplatesTable extends MealTemplates with TableInfo<$MealTemplatesTable, MealTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _itemsJsonMeta = const VerificationMeta('itemsJson');
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
    'items_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, itemsJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_templates';
  @override
  VerificationContext validateIntegrity(Insertable<MealTemplate> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('items_json')) {
      context.handle(_itemsJsonMeta, itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta));
    } else if (isInserting) {
      context.missing(_itemsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealTemplate(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      itemsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}items_json'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MealTemplatesTable createAlias(String alias) {
    return $MealTemplatesTable(attachedDatabase, alias);
  }
}

class MealTemplate extends DataClass implements Insertable<MealTemplate> {
  final String id;
  final String name;
  final String itemsJson;
  final String createdAt;
  const MealTemplate({required this.id, required this.name, required this.itemsJson, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['items_json'] = Variable<String>(itemsJson);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  MealTemplatesCompanion toCompanion(bool nullToAbsent) {
    return MealTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      itemsJson: Value(itemsJson),
      createdAt: Value(createdAt),
    );
  }

  factory MealTemplate.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealTemplate(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      itemsJson: serializer.fromJson<String>(json['itemsJson']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'itemsJson': serializer.toJson<String>(itemsJson),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  MealTemplate copyWith({String? id, String? name, String? itemsJson, String? createdAt}) => MealTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    itemsJson: itemsJson ?? this.itemsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  MealTemplate copyWithCompanion(MealTemplatesCompanion data) {
    return MealTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, itemsJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.itemsJson == this.itemsJson &&
          other.createdAt == this.createdAt);
}

class MealTemplatesCompanion extends UpdateCompanion<MealTemplate> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> itemsJson;
  final Value<String> createdAt;
  final Value<int> rowid;
  const MealTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealTemplatesCompanion.insert({
    required String id,
    required String name,
    required String itemsJson,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       itemsJson = Value(itemsJson),
       createdAt = Value(createdAt);
  static Insertable<MealTemplate> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? itemsJson,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (itemsJson != null) 'items_json': itemsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? itemsJson,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return MealTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      itemsJson: itemsJson ?? this.itemsJson,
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
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $FoodsTable foods = $FoodsTable(this);
  late final $SlotsTable slots = $SlotsTable(this);
  late final $MealLogsTable mealLogs = $MealLogsTable(this);
  late final $KvTable kv = $KvTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(this);
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $CheckinsTable checkins = $CheckinsTable(this);
  late final $MealTemplatesTable mealTemplates = $MealTemplatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    foods,
    slots,
    mealLogs,
    kv,
    exercises,
    workoutSessions,
    workoutSets,
    checkins,
    mealTemplates,
  ];
}

typedef $$FoodsTableCreateCompanionBuilder = FoodsCompanion Function({
  required String id,
  required String name,
  Value<String?> nameLocal,
  Value<String?> category,
  required double kcal100,
  required double protein100,
  required double carbs100,
  required double fat100,
  Value<bool> isDense,
  Value<bool> isLiquid,
  Value<String> unitsJson,
  Value<int> rowid,
});
typedef $$FoodsTableUpdateCompanionBuilder = FoodsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> nameLocal,
  Value<String?> category,
  Value<double> kcal100,
  Value<double> protein100,
  Value<double> carbs100,
  Value<double> fat100,
  Value<bool> isDense,
  Value<bool> isLiquid,
  Value<String> unitsJson,
  Value<int> rowid,
});

class $$FoodsTableFilterComposer extends Composer<_$AppDb, $FoodsTable> {
  $$FoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameLocal =>
      $composableBuilder(column: $table.nameLocal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get kcal100 =>
      $composableBuilder(column: $table.kcal100, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get protein100 =>
      $composableBuilder(column: $table.protein100, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carbs100 =>
      $composableBuilder(column: $table.carbs100, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fat100 =>
      $composableBuilder(column: $table.fat100, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDense =>
      $composableBuilder(column: $table.isDense, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLiquid =>
      $composableBuilder(column: $table.isLiquid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitsJson =>
      $composableBuilder(column: $table.unitsJson, builder: (column) => ColumnFilters(column));
}

class $$FoodsTableOrderingComposer extends Composer<_$AppDb, $FoodsTable> {
  $$FoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameLocal =>
      $composableBuilder(column: $table.nameLocal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get kcal100 =>
      $composableBuilder(column: $table.kcal100, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get protein100 =>
      $composableBuilder(column: $table.protein100, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carbs100 =>
      $composableBuilder(column: $table.carbs100, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fat100 =>
      $composableBuilder(column: $table.fat100, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDense =>
      $composableBuilder(column: $table.isDense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLiquid =>
      $composableBuilder(column: $table.isLiquid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitsJson =>
      $composableBuilder(column: $table.unitsJson, builder: (column) => ColumnOrderings(column));
}

class $$FoodsTableAnnotationComposer extends Composer<_$AppDb, $FoodsTable> {
  $$FoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameLocal => $composableBuilder(column: $table.nameLocal, builder: (column) => column);

  GeneratedColumn<String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get kcal100 => $composableBuilder(column: $table.kcal100, builder: (column) => column);

  GeneratedColumn<double> get protein100 => $composableBuilder(column: $table.protein100, builder: (column) => column);

  GeneratedColumn<double> get carbs100 => $composableBuilder(column: $table.carbs100, builder: (column) => column);

  GeneratedColumn<double> get fat100 => $composableBuilder(column: $table.fat100, builder: (column) => column);

  GeneratedColumn<bool> get isDense => $composableBuilder(column: $table.isDense, builder: (column) => column);

  GeneratedColumn<bool> get isLiquid => $composableBuilder(column: $table.isLiquid, builder: (column) => column);

  GeneratedColumn<String> get unitsJson => $composableBuilder(column: $table.unitsJson, builder: (column) => column);
}

class $$FoodsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $FoodsTable,
          Food,
          $$FoodsTableFilterComposer,
          $$FoodsTableOrderingComposer,
          $$FoodsTableAnnotationComposer,
          $$FoodsTableCreateCompanionBuilder,
          $$FoodsTableUpdateCompanionBuilder,
          (Food, BaseReferences<_$AppDb, $FoodsTable, Food>),
          Food,
          PrefetchHooks Function()
        > {
  $$FoodsTableTableManager(_$AppDb db, $FoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nameLocal = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<double> kcal100 = const Value.absent(),
                Value<double> protein100 = const Value.absent(),
                Value<double> carbs100 = const Value.absent(),
                Value<double> fat100 = const Value.absent(),
                Value<bool> isDense = const Value.absent(),
                Value<bool> isLiquid = const Value.absent(),
                Value<String> unitsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion(
                id: id,
                name: name,
                nameLocal: nameLocal,
                category: category,
                kcal100: kcal100,
                protein100: protein100,
                carbs100: carbs100,
                fat100: fat100,
                isDense: isDense,
                isLiquid: isLiquid,
                unitsJson: unitsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> nameLocal = const Value.absent(),
                Value<String?> category = const Value.absent(),
                required double kcal100,
                required double protein100,
                required double carbs100,
                required double fat100,
                Value<bool> isDense = const Value.absent(),
                Value<bool> isLiquid = const Value.absent(),
                Value<String> unitsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion.insert(
                id: id,
                name: name,
                nameLocal: nameLocal,
                category: category,
                kcal100: kcal100,
                protein100: protein100,
                carbs100: carbs100,
                fat100: fat100,
                isDense: isDense,
                isLiquid: isLiquid,
                unitsJson: unitsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$FoodsTable, Food>(table), BaseReferences<_$AppDb, $FoodsTable, Food>(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $FoodsTable,
      Food,
      $$FoodsTableFilterComposer,
      $$FoodsTableOrderingComposer,
      $$FoodsTableAnnotationComposer,
      $$FoodsTableCreateCompanionBuilder,
      $$FoodsTableUpdateCompanionBuilder,
      (Food, BaseReferences<_$AppDb, $FoodsTable, Food>),
      Food,
      PrefetchHooks Function()
    >;
typedef $$SlotsTableCreateCompanionBuilder = SlotsCompanion Function({
  required String id,
  required String name,
  required String timeHhmm,
  required int sortOrder,
  Value<int> rowid,
});
typedef $$SlotsTableUpdateCompanionBuilder = SlotsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> timeHhmm,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$SlotsTableFilterComposer extends Composer<_$AppDb, $SlotsTable> {
  $$SlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timeHhmm =>
      $composableBuilder(column: $table.timeHhmm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$SlotsTableOrderingComposer extends Composer<_$AppDb, $SlotsTable> {
  $$SlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timeHhmm =>
      $composableBuilder(column: $table.timeHhmm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$SlotsTableAnnotationComposer extends Composer<_$AppDb, $SlotsTable> {
  $$SlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get timeHhmm => $composableBuilder(column: $table.timeHhmm, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$SlotsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SlotsTable,
          Slot,
          $$SlotsTableFilterComposer,
          $$SlotsTableOrderingComposer,
          $$SlotsTableAnnotationComposer,
          $$SlotsTableCreateCompanionBuilder,
          $$SlotsTableUpdateCompanionBuilder,
          (Slot, BaseReferences<_$AppDb, $SlotsTable, Slot>),
          Slot,
          PrefetchHooks Function()
        > {
  $$SlotsTableTableManager(_$AppDb db, $SlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> timeHhmm = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SlotsCompanion(id: id, name: name, timeHhmm: timeHhmm, sortOrder: sortOrder, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String timeHhmm,
            required int sortOrder,
            Value<int> rowid = const Value.absent(),
          }) => SlotsCompanion.insert(id: id, name: name, timeHhmm: timeHhmm, sortOrder: sortOrder, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$SlotsTable, Slot>(table), BaseReferences<_$AppDb, $SlotsTable, Slot>(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SlotsTable,
      Slot,
      $$SlotsTableFilterComposer,
      $$SlotsTableOrderingComposer,
      $$SlotsTableAnnotationComposer,
      $$SlotsTableCreateCompanionBuilder,
      $$SlotsTableUpdateCompanionBuilder,
      (Slot, BaseReferences<_$AppDb, $SlotsTable, Slot>),
      Slot,
      PrefetchHooks Function()
    >;
typedef $$MealLogsTableCreateCompanionBuilder = MealLogsCompanion Function({
  required String clientId,
  required String logDate,
  Value<String?> slotId,
  required String foodId,
  required String foodName,
  Value<String?> unit,
  Value<double?> qty,
  required double grams,
  required double kcal,
  required double protein,
  required double carbs,
  required double fat,
  required String updatedAt,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$MealLogsTableUpdateCompanionBuilder = MealLogsCompanion Function({
  Value<String> clientId,
  Value<String> logDate,
  Value<String?> slotId,
  Value<String> foodId,
  Value<String> foodName,
  Value<String?> unit,
  Value<double?> qty,
  Value<double> grams,
  Value<double> kcal,
  Value<double> protein,
  Value<double> carbs,
  Value<double> fat,
  Value<String> updatedAt,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$MealLogsTableFilterComposer extends Composer<_$AppDb, $MealLogsTable> {
  $$MealLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get foodName =>
      $composableBuilder(column: $table.foodName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get qty => $composableBuilder(column: $table.qty, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get kcal => $composableBuilder(column: $table.kcal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fat => $composableBuilder(column: $table.fat, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$MealLogsTableOrderingComposer extends Composer<_$AppDb, $MealLogsTable> {
  $$MealLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get foodName =>
      $composableBuilder(column: $table.foodName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$MealLogsTableAnnotationComposer extends Composer<_$AppDb, $MealLogsTable> {
  $$MealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId => $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get logDate => $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<String> get slotId => $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<String> get foodId => $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<String> get foodName => $composableBuilder(column: $table.foodName, builder: (column) => column);

  GeneratedColumn<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get qty => $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<double> get grams => $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<double> get kcal => $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get protein => $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs => $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fat => $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get syncError => $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$MealLogsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $MealLogsTable,
          MealLog,
          $$MealLogsTableFilterComposer,
          $$MealLogsTableOrderingComposer,
          $$MealLogsTableAnnotationComposer,
          $$MealLogsTableCreateCompanionBuilder,
          $$MealLogsTableUpdateCompanionBuilder,
          (MealLog, BaseReferences<_$AppDb, $MealLogsTable, MealLog>),
          MealLog,
          PrefetchHooks Function()
        > {
  $$MealLogsTableTableManager(_$AppDb db, $MealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<String?> slotId = const Value.absent(),
                Value<String> foodId = const Value.absent(),
                Value<String> foodName = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<double> kcal = const Value.absent(),
                Value<double> protein = const Value.absent(),
                Value<double> carbs = const Value.absent(),
                Value<double> fat = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion(
                clientId: clientId,
                logDate: logDate,
                slotId: slotId,
                foodId: foodId,
                foodName: foodName,
                unit: unit,
                qty: qty,
                grams: grams,
                kcal: kcal,
                protein: protein,
                carbs: carbs,
                fat: fat,
                updatedAt: updatedAt,
                dirty: dirty,
                deleted: deleted,
                syncError: syncError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String logDate,
                Value<String?> slotId = const Value.absent(),
                required String foodId,
                required String foodName,
                Value<String?> unit = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                required double grams,
                required double kcal,
                required double protein,
                required double carbs,
                required double fat,
                required String updatedAt,
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion.insert(
                clientId: clientId,
                logDate: logDate,
                slotId: slotId,
                foodId: foodId,
                foodName: foodName,
                unit: unit,
                qty: qty,
                grams: grams,
                kcal: kcal,
                protein: protein,
                carbs: carbs,
                fat: fat,
                updatedAt: updatedAt,
                dirty: dirty,
                deleted: deleted,
                syncError: syncError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealLogsTable, MealLog>(table),
                  BaseReferences<_$AppDb, $MealLogsTable, MealLog>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $MealLogsTable,
      MealLog,
      $$MealLogsTableFilterComposer,
      $$MealLogsTableOrderingComposer,
      $$MealLogsTableAnnotationComposer,
      $$MealLogsTableCreateCompanionBuilder,
      $$MealLogsTableUpdateCompanionBuilder,
      (MealLog, BaseReferences<_$AppDb, $MealLogsTable, MealLog>),
      MealLog,
      PrefetchHooks Function()
    >;
typedef $$KvTableCreateCompanionBuilder = KvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KvTableUpdateCompanionBuilder = KvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KvTableFilterComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$KvTableOrderingComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$KvTableAnnotationComposer extends Composer<_$AppDb, $KvTable> {
  $$KvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KvTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $KvTable,
          KvData,
          $$KvTableFilterComposer,
          $$KvTableOrderingComposer,
          $$KvTableAnnotationComposer,
          $$KvTableCreateCompanionBuilder,
          $$KvTableUpdateCompanionBuilder,
          (KvData, BaseReferences<_$AppDb, $KvTable, KvData>),
          KvData,
          PrefetchHooks Function()
        > {
  $$KvTableTableManager(_$AppDb db, $KvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$KvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$KvTable, KvData>(table), BaseReferences<_$AppDb, $KvTable, KvData>(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $KvTable,
      KvData,
      $$KvTableFilterComposer,
      $$KvTableOrderingComposer,
      $$KvTableAnnotationComposer,
      $$KvTableCreateCompanionBuilder,
      $$KvTableUpdateCompanionBuilder,
      (KvData, BaseReferences<_$AppDb, $KvTable, KvData>),
      KvData,
      PrefetchHooks Function()
    >;
typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  required String id,
  required String name,
  Value<String> muscleGroup,
  Value<String?> equipment,
  Value<int> rowid,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> muscleGroup,
  Value<String?> equipment,
  Value<int> rowid,
});

class $$ExercisesTableFilterComposer extends Composer<_$AppDb, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroup =>
      $composableBuilder(column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => ColumnFilters(column));
}

class $$ExercisesTableOrderingComposer extends Composer<_$AppDb, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroup =>
      $composableBuilder(column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => ColumnOrderings(column));
}

class $$ExercisesTableAnnotationComposer extends Composer<_$AppDb, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup =>
      $composableBuilder(column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<String> get equipment => $composableBuilder(column: $table.equipment, builder: (column) => column);
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ExercisesTable,
          Exercise,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Exercise, BaseReferences<_$AppDb, $ExercisesTable, Exercise>),
          Exercise,
          PrefetchHooks Function()
        > {
  $$ExercisesTableTableManager(_$AppDb db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> muscleGroup = const Value.absent(),
            Value<String?> equipment = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ExercisesCompanion(id: id, name: name, muscleGroup: muscleGroup, equipment: equipment, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> muscleGroup = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                name: name,
                muscleGroup: muscleGroup,
                equipment: equipment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Exercise>(table),
                  BaseReferences<_$AppDb, $ExercisesTable, Exercise>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ExercisesTable,
      Exercise,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Exercise, BaseReferences<_$AppDb, $ExercisesTable, Exercise>),
      Exercise,
      PrefetchHooks Function()
    >;
typedef $$WorkoutSessionsTableCreateCompanionBuilder = WorkoutSessionsCompanion Function({
  required String clientId,
  required String startedAt,
  Value<String?> endedAt,
  Value<String?> notes,
  Value<int> rev,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$WorkoutSessionsTableUpdateCompanionBuilder = WorkoutSessionsCompanion Function({
  Value<String> clientId,
  Value<String> startedAt,
  Value<String?> endedAt,
  Value<String?> notes,
  Value<int> rev,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<int> rowid,
});

class $$WorkoutSessionsTableFilterComposer extends Composer<_$AppDb, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));
}

class $$WorkoutSessionsTableOrderingComposer extends Composer<_$AppDb, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutSessionsTableAnnotationComposer extends Composer<_$AppDb, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId => $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSession, BaseReferences<_$AppDb, $WorkoutSessionsTable, WorkoutSession>),
          WorkoutSession,
          PrefetchHooks Function()
        > {
  $$WorkoutSessionsTableTableManager(_$AppDb db, $WorkoutSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String?> endedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                clientId: clientId,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                rev: rev,
                dirty: dirty,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String startedAt,
                Value<String?> endedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                clientId: clientId,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                rev: rev,
                dirty: dirty,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  BaseReferences<_$AppDb, $WorkoutSessionsTable, WorkoutSession>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSession, BaseReferences<_$AppDb, $WorkoutSessionsTable, WorkoutSession>),
      WorkoutSession,
      PrefetchHooks Function()
    >;
typedef $$WorkoutSetsTableCreateCompanionBuilder = WorkoutSetsCompanion Function({
  required String clientId,
  required String sessionClientId,
  required String exerciseId,
  required String exerciseName,
  required int setNo,
  required int reps,
  required double weightKg,
  Value<String> setType,
  required int seq,
  Value<int> rev,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$WorkoutSetsTableUpdateCompanionBuilder = WorkoutSetsCompanion Function({
  Value<String> clientId,
  Value<String> sessionClientId,
  Value<String> exerciseId,
  Value<String> exerciseName,
  Value<int> setNo,
  Value<int> reps,
  Value<double> weightKg,
  Value<String> setType,
  Value<int> seq,
  Value<int> rev,
  Value<bool> dirty,
  Value<bool> deleted,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$WorkoutSetsTableFilterComposer extends Composer<_$AppDb, $WorkoutSetsTable> {
  $$WorkoutSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionClientId =>
      $composableBuilder(column: $table.sessionClientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseId =>
      $composableBuilder(column: $table.exerciseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseName =>
      $composableBuilder(column: $table.exerciseName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get setNo => $composableBuilder(column: $table.setNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reps => $composableBuilder(column: $table.reps, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$WorkoutSetsTableOrderingComposer extends Composer<_$AppDb, $WorkoutSetsTable> {
  $$WorkoutSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionClientId =>
      $composableBuilder(column: $table.sessionClientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseId =>
      $composableBuilder(column: $table.exerciseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseName =>
      $composableBuilder(column: $table.exerciseName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get setNo =>
      $composableBuilder(column: $table.setNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutSetsTableAnnotationComposer extends Composer<_$AppDb, $WorkoutSetsTable> {
  $$WorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId => $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get sessionClientId =>
      $composableBuilder(column: $table.sessionClientId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(column: $table.exerciseId, builder: (column) => column);

  GeneratedColumn<String> get exerciseName =>
      $composableBuilder(column: $table.exerciseName, builder: (column) => column);

  GeneratedColumn<int> get setNo => $composableBuilder(column: $table.setNo, builder: (column) => column);

  GeneratedColumn<int> get reps => $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg => $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get setType => $composableBuilder(column: $table.setType, builder: (column) => column);

  GeneratedColumn<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get syncError => $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$WorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $WorkoutSetsTable,
          WorkoutSet,
          $$WorkoutSetsTableFilterComposer,
          $$WorkoutSetsTableOrderingComposer,
          $$WorkoutSetsTableAnnotationComposer,
          $$WorkoutSetsTableCreateCompanionBuilder,
          $$WorkoutSetsTableUpdateCompanionBuilder,
          (WorkoutSet, BaseReferences<_$AppDb, $WorkoutSetsTable, WorkoutSet>),
          WorkoutSet,
          PrefetchHooks Function()
        > {
  $$WorkoutSetsTableTableManager(_$AppDb db, $WorkoutSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> sessionClientId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> exerciseName = const Value.absent(),
                Value<int> setNo = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String> setType = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion(
                clientId: clientId,
                sessionClientId: sessionClientId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                setNo: setNo,
                reps: reps,
                weightKg: weightKg,
                setType: setType,
                seq: seq,
                rev: rev,
                dirty: dirty,
                deleted: deleted,
                syncError: syncError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String sessionClientId,
                required String exerciseId,
                required String exerciseName,
                required int setNo,
                required int reps,
                required double weightKg,
                Value<String> setType = const Value.absent(),
                required int seq,
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion.insert(
                clientId: clientId,
                sessionClientId: sessionClientId,
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                setNo: setNo,
                reps: reps,
                weightKg: weightKg,
                setType: setType,
                seq: seq,
                rev: rev,
                dirty: dirty,
                deleted: deleted,
                syncError: syncError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetsTable, WorkoutSet>(table),
                  BaseReferences<_$AppDb, $WorkoutSetsTable, WorkoutSet>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $WorkoutSetsTable,
      WorkoutSet,
      $$WorkoutSetsTableFilterComposer,
      $$WorkoutSetsTableOrderingComposer,
      $$WorkoutSetsTableAnnotationComposer,
      $$WorkoutSetsTableCreateCompanionBuilder,
      $$WorkoutSetsTableUpdateCompanionBuilder,
      (WorkoutSet, BaseReferences<_$AppDb, $WorkoutSetsTable, WorkoutSet>),
      WorkoutSet,
      PrefetchHooks Function()
    >;
typedef $$CheckinsTableCreateCompanionBuilder = CheckinsCompanion Function({
  required String clientId,
  required String weekStart,
  required double weightKg,
  Value<double?> waistCm,
  Value<String?> note,
  Value<int> rev,
  Value<bool> dirty,
  Value<String?> photoType,
  Value<String?> photoPath,
  Value<String?> photoKey,
  Value<String> photoState,
  Value<int> rowid,
});
typedef $$CheckinsTableUpdateCompanionBuilder = CheckinsCompanion Function({
  Value<String> clientId,
  Value<String> weekStart,
  Value<double> weightKg,
  Value<double?> waistCm,
  Value<String?> note,
  Value<int> rev,
  Value<bool> dirty,
  Value<String?> photoType,
  Value<String?> photoPath,
  Value<String?> photoKey,
  Value<String> photoState,
  Value<int> rowid,
});

class $$CheckinsTableFilterComposer extends Composer<_$AppDb, $CheckinsTable> {
  $$CheckinsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoType =>
      $composableBuilder(column: $table.photoType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoState =>
      $composableBuilder(column: $table.photoState, builder: (column) => ColumnFilters(column));
}

class $$CheckinsTableOrderingComposer extends Composer<_$AppDb, $CheckinsTable> {
  $$CheckinsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoType =>
      $composableBuilder(column: $table.photoType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoState =>
      $composableBuilder(column: $table.photoState, builder: (column) => ColumnOrderings(column));
}

class $$CheckinsTableAnnotationComposer extends Composer<_$AppDb, $CheckinsTable> {
  $$CheckinsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId => $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get weekStart => $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<double> get weightKg => $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get waistCm => $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get rev => $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<bool> get dirty => $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get photoType => $composableBuilder(column: $table.photoType, builder: (column) => column);

  GeneratedColumn<String> get photoPath => $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoKey => $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<String> get photoState => $composableBuilder(column: $table.photoState, builder: (column) => column);
}

class $$CheckinsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CheckinsTable,
          Checkin,
          $$CheckinsTableFilterComposer,
          $$CheckinsTableOrderingComposer,
          $$CheckinsTableAnnotationComposer,
          $$CheckinsTableCreateCompanionBuilder,
          $$CheckinsTableUpdateCompanionBuilder,
          (Checkin, BaseReferences<_$AppDb, $CheckinsTable, Checkin>),
          Checkin,
          PrefetchHooks Function()
        > {
  $$CheckinsTableTableManager(_$AppDb db, $CheckinsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CheckinsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CheckinsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CheckinsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> photoType = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String> photoState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckinsCompanion(
                clientId: clientId,
                weekStart: weekStart,
                weightKg: weightKg,
                waistCm: waistCm,
                note: note,
                rev: rev,
                dirty: dirty,
                photoType: photoType,
                photoPath: photoPath,
                photoKey: photoKey,
                photoState: photoState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String weekStart,
                required double weightKg,
                Value<double?> waistCm = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> photoType = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String> photoState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckinsCompanion.insert(
                clientId: clientId,
                weekStart: weekStart,
                weightKg: weightKg,
                waistCm: waistCm,
                note: note,
                rev: rev,
                dirty: dirty,
                photoType: photoType,
                photoPath: photoPath,
                photoKey: photoKey,
                photoState: photoState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckinsTable, Checkin>(table),
                  BaseReferences<_$AppDb, $CheckinsTable, Checkin>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CheckinsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CheckinsTable,
      Checkin,
      $$CheckinsTableFilterComposer,
      $$CheckinsTableOrderingComposer,
      $$CheckinsTableAnnotationComposer,
      $$CheckinsTableCreateCompanionBuilder,
      $$CheckinsTableUpdateCompanionBuilder,
      (Checkin, BaseReferences<_$AppDb, $CheckinsTable, Checkin>),
      Checkin,
      PrefetchHooks Function()
    >;
typedef $$MealTemplatesTableCreateCompanionBuilder = MealTemplatesCompanion Function({
  required String id,
  required String name,
  required String itemsJson,
  required String createdAt,
  Value<int> rowid,
});
typedef $$MealTemplatesTableUpdateCompanionBuilder = MealTemplatesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> itemsJson,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$MealTemplatesTableFilterComposer extends Composer<_$AppDb, $MealTemplatesTable> {
  $$MealTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$MealTemplatesTableOrderingComposer extends Composer<_$AppDb, $MealTemplatesTable> {
  $$MealTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$MealTemplatesTableAnnotationComposer extends Composer<_$AppDb, $MealTemplatesTable> {
  $$MealTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get itemsJson => $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<String> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MealTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $MealTemplatesTable,
          MealTemplate,
          $$MealTemplatesTableFilterComposer,
          $$MealTemplatesTableOrderingComposer,
          $$MealTemplatesTableAnnotationComposer,
          $$MealTemplatesTableCreateCompanionBuilder,
          $$MealTemplatesTableUpdateCompanionBuilder,
          (MealTemplate, BaseReferences<_$AppDb, $MealTemplatesTable, MealTemplate>),
          MealTemplate,
          PrefetchHooks Function()
        > {
  $$MealTemplatesTableTableManager(_$AppDb db, $MealTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MealTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MealTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MealTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MealTemplatesCompanion(id: id, name: name, itemsJson: itemsJson, createdAt: createdAt, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String itemsJson,
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MealTemplatesCompanion.insert(
                id: id,
                name: name,
                itemsJson: itemsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealTemplatesTable, MealTemplate>(table),
                  BaseReferences<_$AppDb, $MealTemplatesTable, MealTemplate>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $MealTemplatesTable,
      MealTemplate,
      $$MealTemplatesTableFilterComposer,
      $$MealTemplatesTableOrderingComposer,
      $$MealTemplatesTableAnnotationComposer,
      $$MealTemplatesTableCreateCompanionBuilder,
      $$MealTemplatesTableUpdateCompanionBuilder,
      (MealTemplate, BaseReferences<_$AppDb, $MealTemplatesTable, MealTemplate>),
      MealTemplate,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$FoodsTableTableManager get foods => $$FoodsTableTableManager(_db, _db.foods);
  $$SlotsTableTableManager get slots => $$SlotsTableTableManager(_db, _db.slots);
  $$MealLogsTableTableManager get mealLogs => $$MealLogsTableTableManager(_db, _db.mealLogs);
  $$KvTableTableManager get kv => $$KvTableTableManager(_db, _db.kv);
  $$ExercisesTableTableManager get exercises => $$ExercisesTableTableManager(_db, _db.exercises);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$WorkoutSetsTableTableManager get workoutSets => $$WorkoutSetsTableTableManager(_db, _db.workoutSets);
  $$CheckinsTableTableManager get checkins => $$CheckinsTableTableManager(_db, _db.checkins);
  $$MealTemplatesTableTableManager get mealTemplates => $$MealTemplatesTableTableManager(_db, _db.mealTemplates);
}
