// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedIngredientsTable extends CachedIngredients
    with TableInfo<$CachedIngredientsTable, CachedIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
      'name_ar', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _defaultUnitMeta =
      const VerificationMeta('defaultUnit');
  @override
  late final GeneratedColumn<String> defaultUnit = GeneratedColumn<String>(
      'default_unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _avgPricePerUnitMeta =
      const VerificationMeta('avgPricePerUnit');
  @override
  late final GeneratedColumn<double> avgPricePerUnit = GeneratedColumn<double>(
      'avg_price_per_unit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, nameAr, category, defaultUnit, avgPricePerUnit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_ingredients';
  @override
  VerificationContext validateIntegrity(Insertable<CachedIngredient> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(_nameArMeta,
          nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta));
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('default_unit')) {
      context.handle(
          _defaultUnitMeta,
          defaultUnit.isAcceptableOrUnknown(
              data['default_unit']!, _defaultUnitMeta));
    } else if (isInserting) {
      context.missing(_defaultUnitMeta);
    }
    if (data.containsKey('avg_price_per_unit')) {
      context.handle(
          _avgPricePerUnitMeta,
          avgPricePerUnit.isAcceptableOrUnknown(
              data['avg_price_per_unit']!, _avgPricePerUnitMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedIngredient(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nameAr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_ar'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      defaultUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_unit'])!,
      avgPricePerUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}avg_price_per_unit'])!,
    );
  }

  @override
  $CachedIngredientsTable createAlias(String alias) {
    return $CachedIngredientsTable(attachedDatabase, alias);
  }
}

class CachedIngredient extends DataClass
    implements Insertable<CachedIngredient> {
  final String id;
  final String nameAr;
  final String category;
  final String defaultUnit;
  final double avgPricePerUnit;
  const CachedIngredient(
      {required this.id,
      required this.nameAr,
      required this.category,
      required this.defaultUnit,
      required this.avgPricePerUnit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name_ar'] = Variable<String>(nameAr);
    map['category'] = Variable<String>(category);
    map['default_unit'] = Variable<String>(defaultUnit);
    map['avg_price_per_unit'] = Variable<double>(avgPricePerUnit);
    return map;
  }

  CachedIngredientsCompanion toCompanion(bool nullToAbsent) {
    return CachedIngredientsCompanion(
      id: Value(id),
      nameAr: Value(nameAr),
      category: Value(category),
      defaultUnit: Value(defaultUnit),
      avgPricePerUnit: Value(avgPricePerUnit),
    );
  }

  factory CachedIngredient.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedIngredient(
      id: serializer.fromJson<String>(json['id']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      category: serializer.fromJson<String>(json['category']),
      defaultUnit: serializer.fromJson<String>(json['defaultUnit']),
      avgPricePerUnit: serializer.fromJson<double>(json['avgPricePerUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nameAr': serializer.toJson<String>(nameAr),
      'category': serializer.toJson<String>(category),
      'defaultUnit': serializer.toJson<String>(defaultUnit),
      'avgPricePerUnit': serializer.toJson<double>(avgPricePerUnit),
    };
  }

  CachedIngredient copyWith(
          {String? id,
          String? nameAr,
          String? category,
          String? defaultUnit,
          double? avgPricePerUnit}) =>
      CachedIngredient(
        id: id ?? this.id,
        nameAr: nameAr ?? this.nameAr,
        category: category ?? this.category,
        defaultUnit: defaultUnit ?? this.defaultUnit,
        avgPricePerUnit: avgPricePerUnit ?? this.avgPricePerUnit,
      );
  CachedIngredient copyWithCompanion(CachedIngredientsCompanion data) {
    return CachedIngredient(
      id: data.id.present ? data.id.value : this.id,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      category: data.category.present ? data.category.value : this.category,
      defaultUnit:
          data.defaultUnit.present ? data.defaultUnit.value : this.defaultUnit,
      avgPricePerUnit: data.avgPricePerUnit.present
          ? data.avgPricePerUnit.value
          : this.avgPricePerUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedIngredient(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('category: $category, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('avgPricePerUnit: $avgPricePerUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nameAr, category, defaultUnit, avgPricePerUnit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedIngredient &&
          other.id == this.id &&
          other.nameAr == this.nameAr &&
          other.category == this.category &&
          other.defaultUnit == this.defaultUnit &&
          other.avgPricePerUnit == this.avgPricePerUnit);
}

class CachedIngredientsCompanion extends UpdateCompanion<CachedIngredient> {
  final Value<String> id;
  final Value<String> nameAr;
  final Value<String> category;
  final Value<String> defaultUnit;
  final Value<double> avgPricePerUnit;
  final Value<int> rowid;
  const CachedIngredientsCompanion({
    this.id = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.category = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.avgPricePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedIngredientsCompanion.insert({
    required String id,
    required String nameAr,
    required String category,
    required String defaultUnit,
    this.avgPricePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nameAr = Value(nameAr),
        category = Value(category),
        defaultUnit = Value(defaultUnit);
  static Insertable<CachedIngredient> custom({
    Expression<String>? id,
    Expression<String>? nameAr,
    Expression<String>? category,
    Expression<String>? defaultUnit,
    Expression<double>? avgPricePerUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAr != null) 'name_ar': nameAr,
      if (category != null) 'category': category,
      if (defaultUnit != null) 'default_unit': defaultUnit,
      if (avgPricePerUnit != null) 'avg_price_per_unit': avgPricePerUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedIngredientsCompanion copyWith(
      {Value<String>? id,
      Value<String>? nameAr,
      Value<String>? category,
      Value<String>? defaultUnit,
      Value<double>? avgPricePerUnit,
      Value<int>? rowid}) {
    return CachedIngredientsCompanion(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      category: category ?? this.category,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      avgPricePerUnit: avgPricePerUnit ?? this.avgPricePerUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (defaultUnit.present) {
      map['default_unit'] = Variable<String>(defaultUnit.value);
    }
    if (avgPricePerUnit.present) {
      map['avg_price_per_unit'] = Variable<double>(avgPricePerUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('category: $category, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('avgPricePerUnit: $avgPricePerUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPantryItemsTable extends CachedPantryItems
    with TableInfo<$CachedPantryItemsTable, CachedPantryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPantryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _householdIdMeta =
      const VerificationMeta('householdId');
  @override
  late final GeneratedColumn<String> householdId = GeneratedColumn<String>(
      'household_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ingredientIdMeta =
      const VerificationMeta('ingredientId');
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
      'ingredient_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _customNameMeta =
      const VerificationMeta('customName');
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
      'custom_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _storageLocationMeta =
      const VerificationMeta('storageLocation');
  @override
  late final GeneratedColumn<String> storageLocation = GeneratedColumn<String>(
      'storage_location', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiryDateMeta =
      const VerificationMeta('expiryDate');
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
      'expiry_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _addedAtMeta =
      const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
      'added_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _ingredientNameArMeta =
      const VerificationMeta('ingredientNameAr');
  @override
  late final GeneratedColumn<String> ingredientNameAr = GeneratedColumn<String>(
      'ingredient_name_ar', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ingredientCategoryMeta =
      const VerificationMeta('ingredientCategory');
  @override
  late final GeneratedColumn<String> ingredientCategory =
      GeneratedColumn<String>('ingredient_category', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ingredientAvgPricePerUnitMeta =
      const VerificationMeta('ingredientAvgPricePerUnit');
  @override
  late final GeneratedColumn<double> ingredientAvgPricePerUnit =
      GeneratedColumn<double>(
          'ingredient_avg_price_per_unit', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        householdId,
        ingredientId,
        customName,
        quantity,
        unit,
        storageLocation,
        expiryDate,
        addedAt,
        ingredientNameAr,
        ingredientCategory,
        ingredientAvgPricePerUnit
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_pantry_items';
  @override
  VerificationContext validateIntegrity(Insertable<CachedPantryItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_id')) {
      context.handle(
          _householdIdMeta,
          householdId.isAcceptableOrUnknown(
              data['household_id']!, _householdIdMeta));
    } else if (isInserting) {
      context.missing(_householdIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
          _ingredientIdMeta,
          ingredientId.isAcceptableOrUnknown(
              data['ingredient_id']!, _ingredientIdMeta));
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
          _customNameMeta,
          customName.isAcceptableOrUnknown(
              data['custom_name']!, _customNameMeta));
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('storage_location')) {
      context.handle(
          _storageLocationMeta,
          storageLocation.isAcceptableOrUnknown(
              data['storage_location']!, _storageLocationMeta));
    } else if (isInserting) {
      context.missing(_storageLocationMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
          _expiryDateMeta,
          expiryDate.isAcceptableOrUnknown(
              data['expiry_date']!, _expiryDateMeta));
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta,
          addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    }
    if (data.containsKey('ingredient_name_ar')) {
      context.handle(
          _ingredientNameArMeta,
          ingredientNameAr.isAcceptableOrUnknown(
              data['ingredient_name_ar']!, _ingredientNameArMeta));
    }
    if (data.containsKey('ingredient_category')) {
      context.handle(
          _ingredientCategoryMeta,
          ingredientCategory.isAcceptableOrUnknown(
              data['ingredient_category']!, _ingredientCategoryMeta));
    }
    if (data.containsKey('ingredient_avg_price_per_unit')) {
      context.handle(
          _ingredientAvgPricePerUnitMeta,
          ingredientAvgPricePerUnit.isAcceptableOrUnknown(
              data['ingredient_avg_price_per_unit']!,
              _ingredientAvgPricePerUnitMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedPantryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPantryItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      householdId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}household_id'])!,
      ingredientId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ingredient_id'])!,
      customName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}custom_name']),
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      storageLocation: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}storage_location'])!,
      expiryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expiry_date']),
      addedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
      ingredientNameAr: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}ingredient_name_ar']),
      ingredientCategory: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}ingredient_category']),
      ingredientAvgPricePerUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}ingredient_avg_price_per_unit'])!,
    );
  }

  @override
  $CachedPantryItemsTable createAlias(String alias) {
    return $CachedPantryItemsTable(attachedDatabase, alias);
  }
}

class CachedPantryItem extends DataClass
    implements Insertable<CachedPantryItem> {
  final String id;
  final String householdId;
  final String ingredientId;
  final String? customName;
  final double quantity;
  final String unit;
  final String storageLocation;
  final DateTime? expiryDate;
  final DateTime addedAt;
  final String? ingredientNameAr;
  final String? ingredientCategory;
  final double ingredientAvgPricePerUnit;
  const CachedPantryItem(
      {required this.id,
      required this.householdId,
      required this.ingredientId,
      this.customName,
      required this.quantity,
      required this.unit,
      required this.storageLocation,
      this.expiryDate,
      required this.addedAt,
      this.ingredientNameAr,
      this.ingredientCategory,
      required this.ingredientAvgPricePerUnit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_id'] = Variable<String>(householdId);
    map['ingredient_id'] = Variable<String>(ingredientId);
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['quantity'] = Variable<double>(quantity);
    map['unit'] = Variable<String>(unit);
    map['storage_location'] = Variable<String>(storageLocation);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || ingredientNameAr != null) {
      map['ingredient_name_ar'] = Variable<String>(ingredientNameAr);
    }
    if (!nullToAbsent || ingredientCategory != null) {
      map['ingredient_category'] = Variable<String>(ingredientCategory);
    }
    map['ingredient_avg_price_per_unit'] =
        Variable<double>(ingredientAvgPricePerUnit);
    return map;
  }

  CachedPantryItemsCompanion toCompanion(bool nullToAbsent) {
    return CachedPantryItemsCompanion(
      id: Value(id),
      householdId: Value(householdId),
      ingredientId: Value(ingredientId),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      quantity: Value(quantity),
      unit: Value(unit),
      storageLocation: Value(storageLocation),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      addedAt: Value(addedAt),
      ingredientNameAr: ingredientNameAr == null && nullToAbsent
          ? const Value.absent()
          : Value(ingredientNameAr),
      ingredientCategory: ingredientCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(ingredientCategory),
      ingredientAvgPricePerUnit: Value(ingredientAvgPricePerUnit),
    );
  }

  factory CachedPantryItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPantryItem(
      id: serializer.fromJson<String>(json['id']),
      householdId: serializer.fromJson<String>(json['householdId']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      customName: serializer.fromJson<String?>(json['customName']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      storageLocation: serializer.fromJson<String>(json['storageLocation']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      ingredientNameAr: serializer.fromJson<String?>(json['ingredientNameAr']),
      ingredientCategory:
          serializer.fromJson<String?>(json['ingredientCategory']),
      ingredientAvgPricePerUnit:
          serializer.fromJson<double>(json['ingredientAvgPricePerUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdId': serializer.toJson<String>(householdId),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'customName': serializer.toJson<String?>(customName),
      'quantity': serializer.toJson<double>(quantity),
      'unit': serializer.toJson<String>(unit),
      'storageLocation': serializer.toJson<String>(storageLocation),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'ingredientNameAr': serializer.toJson<String?>(ingredientNameAr),
      'ingredientCategory': serializer.toJson<String?>(ingredientCategory),
      'ingredientAvgPricePerUnit':
          serializer.toJson<double>(ingredientAvgPricePerUnit),
    };
  }

  CachedPantryItem copyWith(
          {String? id,
          String? householdId,
          String? ingredientId,
          Value<String?> customName = const Value.absent(),
          double? quantity,
          String? unit,
          String? storageLocation,
          Value<DateTime?> expiryDate = const Value.absent(),
          DateTime? addedAt,
          Value<String?> ingredientNameAr = const Value.absent(),
          Value<String?> ingredientCategory = const Value.absent(),
          double? ingredientAvgPricePerUnit}) =>
      CachedPantryItem(
        id: id ?? this.id,
        householdId: householdId ?? this.householdId,
        ingredientId: ingredientId ?? this.ingredientId,
        customName: customName.present ? customName.value : this.customName,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        storageLocation: storageLocation ?? this.storageLocation,
        expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
        addedAt: addedAt ?? this.addedAt,
        ingredientNameAr: ingredientNameAr.present
            ? ingredientNameAr.value
            : this.ingredientNameAr,
        ingredientCategory: ingredientCategory.present
            ? ingredientCategory.value
            : this.ingredientCategory,
        ingredientAvgPricePerUnit:
            ingredientAvgPricePerUnit ?? this.ingredientAvgPricePerUnit,
      );
  CachedPantryItem copyWithCompanion(CachedPantryItemsCompanion data) {
    return CachedPantryItem(
      id: data.id.present ? data.id.value : this.id,
      householdId:
          data.householdId.present ? data.householdId.value : this.householdId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      customName:
          data.customName.present ? data.customName.value : this.customName,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      storageLocation: data.storageLocation.present
          ? data.storageLocation.value
          : this.storageLocation,
      expiryDate:
          data.expiryDate.present ? data.expiryDate.value : this.expiryDate,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      ingredientNameAr: data.ingredientNameAr.present
          ? data.ingredientNameAr.value
          : this.ingredientNameAr,
      ingredientCategory: data.ingredientCategory.present
          ? data.ingredientCategory.value
          : this.ingredientCategory,
      ingredientAvgPricePerUnit: data.ingredientAvgPricePerUnit.present
          ? data.ingredientAvgPricePerUnit.value
          : this.ingredientAvgPricePerUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPantryItem(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('customName: $customName, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('storageLocation: $storageLocation, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('ingredientNameAr: $ingredientNameAr, ')
          ..write('ingredientCategory: $ingredientCategory, ')
          ..write('ingredientAvgPricePerUnit: $ingredientAvgPricePerUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      householdId,
      ingredientId,
      customName,
      quantity,
      unit,
      storageLocation,
      expiryDate,
      addedAt,
      ingredientNameAr,
      ingredientCategory,
      ingredientAvgPricePerUnit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPantryItem &&
          other.id == this.id &&
          other.householdId == this.householdId &&
          other.ingredientId == this.ingredientId &&
          other.customName == this.customName &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.storageLocation == this.storageLocation &&
          other.expiryDate == this.expiryDate &&
          other.addedAt == this.addedAt &&
          other.ingredientNameAr == this.ingredientNameAr &&
          other.ingredientCategory == this.ingredientCategory &&
          other.ingredientAvgPricePerUnit == this.ingredientAvgPricePerUnit);
}

class CachedPantryItemsCompanion extends UpdateCompanion<CachedPantryItem> {
  final Value<String> id;
  final Value<String> householdId;
  final Value<String> ingredientId;
  final Value<String?> customName;
  final Value<double> quantity;
  final Value<String> unit;
  final Value<String> storageLocation;
  final Value<DateTime?> expiryDate;
  final Value<DateTime> addedAt;
  final Value<String?> ingredientNameAr;
  final Value<String?> ingredientCategory;
  final Value<double> ingredientAvgPricePerUnit;
  final Value<int> rowid;
  const CachedPantryItemsCompanion({
    this.id = const Value.absent(),
    this.householdId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.customName = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.storageLocation = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.ingredientNameAr = const Value.absent(),
    this.ingredientCategory = const Value.absent(),
    this.ingredientAvgPricePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPantryItemsCompanion.insert({
    required String id,
    required String householdId,
    required String ingredientId,
    this.customName = const Value.absent(),
    required double quantity,
    required String unit,
    required String storageLocation,
    this.expiryDate = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.ingredientNameAr = const Value.absent(),
    this.ingredientCategory = const Value.absent(),
    this.ingredientAvgPricePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        householdId = Value(householdId),
        ingredientId = Value(ingredientId),
        quantity = Value(quantity),
        unit = Value(unit),
        storageLocation = Value(storageLocation);
  static Insertable<CachedPantryItem> custom({
    Expression<String>? id,
    Expression<String>? householdId,
    Expression<String>? ingredientId,
    Expression<String>? customName,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<String>? storageLocation,
    Expression<DateTime>? expiryDate,
    Expression<DateTime>? addedAt,
    Expression<String>? ingredientNameAr,
    Expression<String>? ingredientCategory,
    Expression<double>? ingredientAvgPricePerUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdId != null) 'household_id': householdId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (customName != null) 'custom_name': customName,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (storageLocation != null) 'storage_location': storageLocation,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (addedAt != null) 'added_at': addedAt,
      if (ingredientNameAr != null) 'ingredient_name_ar': ingredientNameAr,
      if (ingredientCategory != null) 'ingredient_category': ingredientCategory,
      if (ingredientAvgPricePerUnit != null)
        'ingredient_avg_price_per_unit': ingredientAvgPricePerUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPantryItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? householdId,
      Value<String>? ingredientId,
      Value<String?>? customName,
      Value<double>? quantity,
      Value<String>? unit,
      Value<String>? storageLocation,
      Value<DateTime?>? expiryDate,
      Value<DateTime>? addedAt,
      Value<String?>? ingredientNameAr,
      Value<String?>? ingredientCategory,
      Value<double>? ingredientAvgPricePerUnit,
      Value<int>? rowid}) {
    return CachedPantryItemsCompanion(
      id: id ?? this.id,
      householdId: householdId ?? this.householdId,
      ingredientId: ingredientId ?? this.ingredientId,
      customName: customName ?? this.customName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      storageLocation: storageLocation ?? this.storageLocation,
      expiryDate: expiryDate ?? this.expiryDate,
      addedAt: addedAt ?? this.addedAt,
      ingredientNameAr: ingredientNameAr ?? this.ingredientNameAr,
      ingredientCategory: ingredientCategory ?? this.ingredientCategory,
      ingredientAvgPricePerUnit:
          ingredientAvgPricePerUnit ?? this.ingredientAvgPricePerUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (householdId.present) {
      map['household_id'] = Variable<String>(householdId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (storageLocation.present) {
      map['storage_location'] = Variable<String>(storageLocation.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (ingredientNameAr.present) {
      map['ingredient_name_ar'] = Variable<String>(ingredientNameAr.value);
    }
    if (ingredientCategory.present) {
      map['ingredient_category'] = Variable<String>(ingredientCategory.value);
    }
    if (ingredientAvgPricePerUnit.present) {
      map['ingredient_avg_price_per_unit'] =
          Variable<double>(ingredientAvgPricePerUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedPantryItemsCompanion(')
          ..write('id: $id, ')
          ..write('householdId: $householdId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('customName: $customName, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('storageLocation: $storageLocation, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('addedAt: $addedAt, ')
          ..write('ingredientNameAr: $ingredientNameAr, ')
          ..write('ingredientCategory: $ingredientCategory, ')
          ..write('ingredientAvgPricePerUnit: $ingredientAvgPricePerUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _targetTableMeta =
      const VerificationMeta('targetTable');
  @override
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
      'target_table', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recordIdMeta =
      const VerificationMeta('recordId');
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
      'record_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, targetTable, operation, recordId, payload, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_table')) {
      context.handle(
          _targetTableMeta,
          targetTable.isAcceptableOrUnknown(
              data['target_table']!, _targetTableMeta));
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(_recordIdMeta,
          recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta));
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      targetTable: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_table'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      recordId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_id'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final int id;
  final String targetTable;
  final String operation;
  final String recordId;
  final String? payload;
  final DateTime createdAt;
  const SyncQueueData(
      {required this.id,
      required this.targetTable,
      required this.operation,
      required this.recordId,
      this.payload,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_table'] = Variable<String>(targetTable);
    map['operation'] = Variable<String>(operation);
    map['record_id'] = Variable<String>(recordId);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      targetTable: Value(targetTable),
      operation: Value(operation),
      recordId: Value(recordId),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      id: serializer.fromJson<int>(json['id']),
      targetTable: serializer.fromJson<String>(json['targetTable']),
      operation: serializer.fromJson<String>(json['operation']),
      recordId: serializer.fromJson<String>(json['recordId']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetTable': serializer.toJson<String>(targetTable),
      'operation': serializer.toJson<String>(operation),
      'recordId': serializer.toJson<String>(recordId),
      'payload': serializer.toJson<String?>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueData copyWith(
          {int? id,
          String? targetTable,
          String? operation,
          String? recordId,
          Value<String?> payload = const Value.absent(),
          DateTime? createdAt}) =>
      SyncQueueData(
        id: id ?? this.id,
        targetTable: targetTable ?? this.targetTable,
        operation: operation ?? this.operation,
        recordId: recordId ?? this.recordId,
        payload: payload.present ? payload.value : this.payload,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      id: data.id.present ? data.id.value : this.id,
      targetTable:
          data.targetTable.present ? data.targetTable.value : this.targetTable,
      operation: data.operation.present ? data.operation.value : this.operation,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, targetTable, operation, recordId, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.id == this.id &&
          other.targetTable == this.targetTable &&
          other.operation == this.operation &&
          other.recordId == this.recordId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<int> id;
  final Value<String> targetTable;
  final Value<String> operation;
  final Value<String> recordId;
  final Value<String?> payload;
  final Value<DateTime> createdAt;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.targetTable = const Value.absent(),
    this.operation = const Value.absent(),
    this.recordId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String targetTable,
    required String operation,
    required String recordId,
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : targetTable = Value(targetTable),
        operation = Value(operation),
        recordId = Value(recordId);
  static Insertable<SyncQueueData> custom({
    Expression<int>? id,
    Expression<String>? targetTable,
    Expression<String>? operation,
    Expression<String>? recordId,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetTable != null) 'target_table': targetTable,
      if (operation != null) 'operation': operation,
      if (recordId != null) 'record_id': recordId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? targetTable,
      Value<String>? operation,
      Value<String>? recordId,
      Value<String?>? payload,
      Value<DateTime>? createdAt}) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      targetTable: targetTable ?? this.targetTable,
      operation: operation ?? this.operation,
      recordId: recordId ?? this.recordId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetTable.present) {
      map['target_table'] = Variable<String>(targetTable.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CachedFavoritesTable extends CachedFavorites
    with TableInfo<$CachedFavoritesTable, CachedFavorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recipeIdMeta =
      const VerificationMeta('recipeId');
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
      'recipe_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recipeJsonMeta =
      const VerificationMeta('recipeJson');
  @override
  late final GeneratedColumn<String> recipeJson = GeneratedColumn<String>(
      'recipe_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _savedAtMeta =
      const VerificationMeta('savedAt');
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
      'saved_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [recipeId, recipeJson, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_favorites';
  @override
  VerificationContext validateIntegrity(Insertable<CachedFavorite> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recipe_id')) {
      context.handle(_recipeIdMeta,
          recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta));
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('recipe_json')) {
      context.handle(
          _recipeJsonMeta,
          recipeJson.isAcceptableOrUnknown(
              data['recipe_json']!, _recipeJsonMeta));
    } else if (isInserting) {
      context.missing(_recipeJsonMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(_savedAtMeta,
          savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recipeId};
  @override
  CachedFavorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFavorite(
      recipeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recipe_id'])!,
      recipeJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recipe_json'])!,
      savedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}saved_at'])!,
    );
  }

  @override
  $CachedFavoritesTable createAlias(String alias) {
    return $CachedFavoritesTable(attachedDatabase, alias);
  }
}

class CachedFavorite extends DataClass implements Insertable<CachedFavorite> {
  final String recipeId;
  final String recipeJson;
  final DateTime savedAt;
  const CachedFavorite(
      {required this.recipeId,
      required this.recipeJson,
      required this.savedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recipe_id'] = Variable<String>(recipeId);
    map['recipe_json'] = Variable<String>(recipeJson);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  CachedFavoritesCompanion toCompanion(bool nullToAbsent) {
    return CachedFavoritesCompanion(
      recipeId: Value(recipeId),
      recipeJson: Value(recipeJson),
      savedAt: Value(savedAt),
    );
  }

  factory CachedFavorite.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFavorite(
      recipeId: serializer.fromJson<String>(json['recipeId']),
      recipeJson: serializer.fromJson<String>(json['recipeJson']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recipeId': serializer.toJson<String>(recipeId),
      'recipeJson': serializer.toJson<String>(recipeJson),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  CachedFavorite copyWith(
          {String? recipeId, String? recipeJson, DateTime? savedAt}) =>
      CachedFavorite(
        recipeId: recipeId ?? this.recipeId,
        recipeJson: recipeJson ?? this.recipeJson,
        savedAt: savedAt ?? this.savedAt,
      );
  CachedFavorite copyWithCompanion(CachedFavoritesCompanion data) {
    return CachedFavorite(
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      recipeJson:
          data.recipeJson.present ? data.recipeJson.value : this.recipeJson,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFavorite(')
          ..write('recipeId: $recipeId, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recipeId, recipeJson, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFavorite &&
          other.recipeId == this.recipeId &&
          other.recipeJson == this.recipeJson &&
          other.savedAt == this.savedAt);
}

class CachedFavoritesCompanion extends UpdateCompanion<CachedFavorite> {
  final Value<String> recipeId;
  final Value<String> recipeJson;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const CachedFavoritesCompanion({
    this.recipeId = const Value.absent(),
    this.recipeJson = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFavoritesCompanion.insert({
    required String recipeId,
    required String recipeJson,
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : recipeId = Value(recipeId),
        recipeJson = Value(recipeJson);
  static Insertable<CachedFavorite> custom({
    Expression<String>? recipeId,
    Expression<String>? recipeJson,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recipeId != null) 'recipe_id': recipeId,
      if (recipeJson != null) 'recipe_json': recipeJson,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFavoritesCompanion copyWith(
      {Value<String>? recipeId,
      Value<String>? recipeJson,
      Value<DateTime>? savedAt,
      Value<int>? rowid}) {
    return CachedFavoritesCompanion(
      recipeId: recipeId ?? this.recipeId,
      recipeJson: recipeJson ?? this.recipeJson,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (recipeJson.present) {
      map['recipe_json'] = Variable<String>(recipeJson.value);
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
    return (StringBuffer('CachedFavoritesCompanion(')
          ..write('recipeId: $recipeId, ')
          ..write('recipeJson: $recipeJson, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedHouseholdsTable extends CachedHouseholds
    with TableInfo<$CachedHouseholdsTable, CachedHousehold> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedHouseholdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _householdJsonMeta =
      const VerificationMeta('householdJson');
  @override
  late final GeneratedColumn<String> householdJson = GeneratedColumn<String>(
      'household_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, householdJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_households';
  @override
  VerificationContext validateIntegrity(Insertable<CachedHousehold> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('household_json')) {
      context.handle(
          _householdJsonMeta,
          householdJson.isAcceptableOrUnknown(
              data['household_json']!, _householdJsonMeta));
    } else if (isInserting) {
      context.missing(_householdJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedHousehold map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedHousehold(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      householdJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}household_json'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CachedHouseholdsTable createAlias(String alias) {
    return $CachedHouseholdsTable(attachedDatabase, alias);
  }
}

class CachedHousehold extends DataClass implements Insertable<CachedHousehold> {
  final String id;
  final String householdJson;
  final DateTime updatedAt;
  const CachedHousehold(
      {required this.id, required this.householdJson, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['household_json'] = Variable<String>(householdJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedHouseholdsCompanion toCompanion(bool nullToAbsent) {
    return CachedHouseholdsCompanion(
      id: Value(id),
      householdJson: Value(householdJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedHousehold.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedHousehold(
      id: serializer.fromJson<String>(json['id']),
      householdJson: serializer.fromJson<String>(json['householdJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'householdJson': serializer.toJson<String>(householdJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedHousehold copyWith(
          {String? id, String? householdJson, DateTime? updatedAt}) =>
      CachedHousehold(
        id: id ?? this.id,
        householdJson: householdJson ?? this.householdJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CachedHousehold copyWithCompanion(CachedHouseholdsCompanion data) {
    return CachedHousehold(
      id: data.id.present ? data.id.value : this.id,
      householdJson: data.householdJson.present
          ? data.householdJson.value
          : this.householdJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedHousehold(')
          ..write('id: $id, ')
          ..write('householdJson: $householdJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, householdJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedHousehold &&
          other.id == this.id &&
          other.householdJson == this.householdJson &&
          other.updatedAt == this.updatedAt);
}

class CachedHouseholdsCompanion extends UpdateCompanion<CachedHousehold> {
  final Value<String> id;
  final Value<String> householdJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedHouseholdsCompanion({
    this.id = const Value.absent(),
    this.householdJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedHouseholdsCompanion.insert({
    required String id,
    required String householdJson,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        householdJson = Value(householdJson);
  static Insertable<CachedHousehold> custom({
    Expression<String>? id,
    Expression<String>? householdJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (householdJson != null) 'household_json': householdJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedHouseholdsCompanion copyWith(
      {Value<String>? id,
      Value<String>? householdJson,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return CachedHouseholdsCompanion(
      id: id ?? this.id,
      householdJson: householdJson ?? this.householdJson,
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
    if (householdJson.present) {
      map['household_json'] = Variable<String>(householdJson.value);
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
    return (StringBuffer('CachedHouseholdsCompanion(')
          ..write('id: $id, ')
          ..write('householdJson: $householdJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedIngredientsTable cachedIngredients =
      $CachedIngredientsTable(this);
  late final $CachedPantryItemsTable cachedPantryItems =
      $CachedPantryItemsTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $CachedFavoritesTable cachedFavorites =
      $CachedFavoritesTable(this);
  late final $CachedHouseholdsTable cachedHouseholds =
      $CachedHouseholdsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        cachedIngredients,
        cachedPantryItems,
        syncQueue,
        cachedFavorites,
        cachedHouseholds
      ];
}

typedef $$CachedIngredientsTableCreateCompanionBuilder
    = CachedIngredientsCompanion Function({
  required String id,
  required String nameAr,
  required String category,
  required String defaultUnit,
  Value<double> avgPricePerUnit,
  Value<int> rowid,
});
typedef $$CachedIngredientsTableUpdateCompanionBuilder
    = CachedIngredientsCompanion Function({
  Value<String> id,
  Value<String> nameAr,
  Value<String> category,
  Value<String> defaultUnit,
  Value<double> avgPricePerUnit,
  Value<int> rowid,
});

class $$CachedIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedIngredientsTable> {
  $$CachedIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultUnit => $composableBuilder(
      column: $table.defaultUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get avgPricePerUnit => $composableBuilder(
      column: $table.avgPricePerUnit,
      builder: (column) => ColumnFilters(column));
}

class $$CachedIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedIngredientsTable> {
  $$CachedIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultUnit => $composableBuilder(
      column: $table.defaultUnit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get avgPricePerUnit => $composableBuilder(
      column: $table.avgPricePerUnit,
      builder: (column) => ColumnOrderings(column));
}

class $$CachedIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedIngredientsTable> {
  $$CachedIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get defaultUnit => $composableBuilder(
      column: $table.defaultUnit, builder: (column) => column);

  GeneratedColumn<double> get avgPricePerUnit => $composableBuilder(
      column: $table.avgPricePerUnit, builder: (column) => column);
}

class $$CachedIngredientsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedIngredientsTable,
    CachedIngredient,
    $$CachedIngredientsTableFilterComposer,
    $$CachedIngredientsTableOrderingComposer,
    $$CachedIngredientsTableAnnotationComposer,
    $$CachedIngredientsTableCreateCompanionBuilder,
    $$CachedIngredientsTableUpdateCompanionBuilder,
    (
      CachedIngredient,
      BaseReferences<_$AppDatabase, $CachedIngredientsTable, CachedIngredient>
    ),
    CachedIngredient,
    PrefetchHooks Function()> {
  $$CachedIngredientsTableTableManager(
      _$AppDatabase db, $CachedIngredientsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedIngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedIngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedIngredientsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nameAr = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> defaultUnit = const Value.absent(),
            Value<double> avgPricePerUnit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedIngredientsCompanion(
            id: id,
            nameAr: nameAr,
            category: category,
            defaultUnit: defaultUnit,
            avgPricePerUnit: avgPricePerUnit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nameAr,
            required String category,
            required String defaultUnit,
            Value<double> avgPricePerUnit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedIngredientsCompanion.insert(
            id: id,
            nameAr: nameAr,
            category: category,
            defaultUnit: defaultUnit,
            avgPricePerUnit: avgPricePerUnit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedIngredientsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedIngredientsTable,
    CachedIngredient,
    $$CachedIngredientsTableFilterComposer,
    $$CachedIngredientsTableOrderingComposer,
    $$CachedIngredientsTableAnnotationComposer,
    $$CachedIngredientsTableCreateCompanionBuilder,
    $$CachedIngredientsTableUpdateCompanionBuilder,
    (
      CachedIngredient,
      BaseReferences<_$AppDatabase, $CachedIngredientsTable, CachedIngredient>
    ),
    CachedIngredient,
    PrefetchHooks Function()>;
typedef $$CachedPantryItemsTableCreateCompanionBuilder
    = CachedPantryItemsCompanion Function({
  required String id,
  required String householdId,
  required String ingredientId,
  Value<String?> customName,
  required double quantity,
  required String unit,
  required String storageLocation,
  Value<DateTime?> expiryDate,
  Value<DateTime> addedAt,
  Value<String?> ingredientNameAr,
  Value<String?> ingredientCategory,
  Value<double> ingredientAvgPricePerUnit,
  Value<int> rowid,
});
typedef $$CachedPantryItemsTableUpdateCompanionBuilder
    = CachedPantryItemsCompanion Function({
  Value<String> id,
  Value<String> householdId,
  Value<String> ingredientId,
  Value<String?> customName,
  Value<double> quantity,
  Value<String> unit,
  Value<String> storageLocation,
  Value<DateTime?> expiryDate,
  Value<DateTime> addedAt,
  Value<String?> ingredientNameAr,
  Value<String?> ingredientCategory,
  Value<double> ingredientAvgPricePerUnit,
  Value<int> rowid,
});

class $$CachedPantryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPantryItemsTable> {
  $$CachedPantryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get householdId => $composableBuilder(
      column: $table.householdId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ingredientId => $composableBuilder(
      column: $table.ingredientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storageLocation => $composableBuilder(
      column: $table.storageLocation,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ingredientNameAr => $composableBuilder(
      column: $table.ingredientNameAr,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ingredientCategory => $composableBuilder(
      column: $table.ingredientCategory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ingredientAvgPricePerUnit => $composableBuilder(
      column: $table.ingredientAvgPricePerUnit,
      builder: (column) => ColumnFilters(column));
}

class $$CachedPantryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPantryItemsTable> {
  $$CachedPantryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get householdId => $composableBuilder(
      column: $table.householdId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ingredientId => $composableBuilder(
      column: $table.ingredientId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storageLocation => $composableBuilder(
      column: $table.storageLocation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ingredientNameAr => $composableBuilder(
      column: $table.ingredientNameAr,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ingredientCategory => $composableBuilder(
      column: $table.ingredientCategory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ingredientAvgPricePerUnit => $composableBuilder(
      column: $table.ingredientAvgPricePerUnit,
      builder: (column) => ColumnOrderings(column));
}

class $$CachedPantryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPantryItemsTable> {
  $$CachedPantryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdId => $composableBuilder(
      column: $table.householdId, builder: (column) => column);

  GeneratedColumn<String> get ingredientId => $composableBuilder(
      column: $table.ingredientId, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get storageLocation => $composableBuilder(
      column: $table.storageLocation, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
      column: $table.expiryDate, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get ingredientNameAr => $composableBuilder(
      column: $table.ingredientNameAr, builder: (column) => column);

  GeneratedColumn<String> get ingredientCategory => $composableBuilder(
      column: $table.ingredientCategory, builder: (column) => column);

  GeneratedColumn<double> get ingredientAvgPricePerUnit => $composableBuilder(
      column: $table.ingredientAvgPricePerUnit, builder: (column) => column);
}

class $$CachedPantryItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedPantryItemsTable,
    CachedPantryItem,
    $$CachedPantryItemsTableFilterComposer,
    $$CachedPantryItemsTableOrderingComposer,
    $$CachedPantryItemsTableAnnotationComposer,
    $$CachedPantryItemsTableCreateCompanionBuilder,
    $$CachedPantryItemsTableUpdateCompanionBuilder,
    (
      CachedPantryItem,
      BaseReferences<_$AppDatabase, $CachedPantryItemsTable, CachedPantryItem>
    ),
    CachedPantryItem,
    PrefetchHooks Function()> {
  $$CachedPantryItemsTableTableManager(
      _$AppDatabase db, $CachedPantryItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPantryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPantryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPantryItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> householdId = const Value.absent(),
            Value<String> ingredientId = const Value.absent(),
            Value<String?> customName = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unit = const Value.absent(),
            Value<String> storageLocation = const Value.absent(),
            Value<DateTime?> expiryDate = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
            Value<String?> ingredientNameAr = const Value.absent(),
            Value<String?> ingredientCategory = const Value.absent(),
            Value<double> ingredientAvgPricePerUnit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedPantryItemsCompanion(
            id: id,
            householdId: householdId,
            ingredientId: ingredientId,
            customName: customName,
            quantity: quantity,
            unit: unit,
            storageLocation: storageLocation,
            expiryDate: expiryDate,
            addedAt: addedAt,
            ingredientNameAr: ingredientNameAr,
            ingredientCategory: ingredientCategory,
            ingredientAvgPricePerUnit: ingredientAvgPricePerUnit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String householdId,
            required String ingredientId,
            Value<String?> customName = const Value.absent(),
            required double quantity,
            required String unit,
            required String storageLocation,
            Value<DateTime?> expiryDate = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
            Value<String?> ingredientNameAr = const Value.absent(),
            Value<String?> ingredientCategory = const Value.absent(),
            Value<double> ingredientAvgPricePerUnit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedPantryItemsCompanion.insert(
            id: id,
            householdId: householdId,
            ingredientId: ingredientId,
            customName: customName,
            quantity: quantity,
            unit: unit,
            storageLocation: storageLocation,
            expiryDate: expiryDate,
            addedAt: addedAt,
            ingredientNameAr: ingredientNameAr,
            ingredientCategory: ingredientCategory,
            ingredientAvgPricePerUnit: ingredientAvgPricePerUnit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedPantryItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedPantryItemsTable,
    CachedPantryItem,
    $$CachedPantryItemsTableFilterComposer,
    $$CachedPantryItemsTableOrderingComposer,
    $$CachedPantryItemsTableAnnotationComposer,
    $$CachedPantryItemsTableCreateCompanionBuilder,
    $$CachedPantryItemsTableUpdateCompanionBuilder,
    (
      CachedPantryItem,
      BaseReferences<_$AppDatabase, $CachedPantryItemsTable, CachedPantryItem>
    ),
    CachedPantryItem,
    PrefetchHooks Function()>;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  required String targetTable,
  required String operation,
  required String recordId,
  Value<String?> payload,
  Value<DateTime> createdAt,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  Value<String> targetTable,
  Value<String> operation,
  Value<String> recordId,
  Value<String?> payload,
  Value<DateTime> createdAt,
});

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()> {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> targetTable = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> recordId = const Value.absent(),
            Value<String?> payload = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SyncQueueCompanion(
            id: id,
            targetTable: targetTable,
            operation: operation,
            recordId: recordId,
            payload: payload,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String targetTable,
            required String operation,
            required String recordId,
            Value<String?> payload = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SyncQueueCompanion.insert(
            id: id,
            targetTable: targetTable,
            operation: operation,
            recordId: recordId,
            payload: payload,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()>;
typedef $$CachedFavoritesTableCreateCompanionBuilder = CachedFavoritesCompanion
    Function({
  required String recipeId,
  required String recipeJson,
  Value<DateTime> savedAt,
  Value<int> rowid,
});
typedef $$CachedFavoritesTableUpdateCompanionBuilder = CachedFavoritesCompanion
    Function({
  Value<String> recipeId,
  Value<String> recipeJson,
  Value<DateTime> savedAt,
  Value<int> rowid,
});

class $$CachedFavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFavoritesTable> {
  $$CachedFavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recipeId => $composableBuilder(
      column: $table.recipeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipeJson => $composableBuilder(
      column: $table.recipeJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
      column: $table.savedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedFavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFavoritesTable> {
  $$CachedFavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recipeId => $composableBuilder(
      column: $table.recipeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipeJson => $composableBuilder(
      column: $table.recipeJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
      column: $table.savedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedFavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFavoritesTable> {
  $$CachedFavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recipeId =>
      $composableBuilder(column: $table.recipeId, builder: (column) => column);

  GeneratedColumn<String> get recipeJson => $composableBuilder(
      column: $table.recipeJson, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedFavoritesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedFavoritesTable,
    CachedFavorite,
    $$CachedFavoritesTableFilterComposer,
    $$CachedFavoritesTableOrderingComposer,
    $$CachedFavoritesTableAnnotationComposer,
    $$CachedFavoritesTableCreateCompanionBuilder,
    $$CachedFavoritesTableUpdateCompanionBuilder,
    (
      CachedFavorite,
      BaseReferences<_$AppDatabase, $CachedFavoritesTable, CachedFavorite>
    ),
    CachedFavorite,
    PrefetchHooks Function()> {
  $$CachedFavoritesTableTableManager(
      _$AppDatabase db, $CachedFavoritesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedFavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> recipeId = const Value.absent(),
            Value<String> recipeJson = const Value.absent(),
            Value<DateTime> savedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedFavoritesCompanion(
            recipeId: recipeId,
            recipeJson: recipeJson,
            savedAt: savedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String recipeId,
            required String recipeJson,
            Value<DateTime> savedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedFavoritesCompanion.insert(
            recipeId: recipeId,
            recipeJson: recipeJson,
            savedAt: savedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedFavoritesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedFavoritesTable,
    CachedFavorite,
    $$CachedFavoritesTableFilterComposer,
    $$CachedFavoritesTableOrderingComposer,
    $$CachedFavoritesTableAnnotationComposer,
    $$CachedFavoritesTableCreateCompanionBuilder,
    $$CachedFavoritesTableUpdateCompanionBuilder,
    (
      CachedFavorite,
      BaseReferences<_$AppDatabase, $CachedFavoritesTable, CachedFavorite>
    ),
    CachedFavorite,
    PrefetchHooks Function()>;
typedef $$CachedHouseholdsTableCreateCompanionBuilder
    = CachedHouseholdsCompanion Function({
  required String id,
  required String householdJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$CachedHouseholdsTableUpdateCompanionBuilder
    = CachedHouseholdsCompanion Function({
  Value<String> id,
  Value<String> householdJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CachedHouseholdsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedHouseholdsTable> {
  $$CachedHouseholdsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get householdJson => $composableBuilder(
      column: $table.householdJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedHouseholdsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedHouseholdsTable> {
  $$CachedHouseholdsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get householdJson => $composableBuilder(
      column: $table.householdJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedHouseholdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedHouseholdsTable> {
  $$CachedHouseholdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get householdJson => $composableBuilder(
      column: $table.householdJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedHouseholdsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedHouseholdsTable,
    CachedHousehold,
    $$CachedHouseholdsTableFilterComposer,
    $$CachedHouseholdsTableOrderingComposer,
    $$CachedHouseholdsTableAnnotationComposer,
    $$CachedHouseholdsTableCreateCompanionBuilder,
    $$CachedHouseholdsTableUpdateCompanionBuilder,
    (
      CachedHousehold,
      BaseReferences<_$AppDatabase, $CachedHouseholdsTable, CachedHousehold>
    ),
    CachedHousehold,
    PrefetchHooks Function()> {
  $$CachedHouseholdsTableTableManager(
      _$AppDatabase db, $CachedHouseholdsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedHouseholdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedHouseholdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedHouseholdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> householdJson = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedHouseholdsCompanion(
            id: id,
            householdJson: householdJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String householdJson,
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedHouseholdsCompanion.insert(
            id: id,
            householdJson: householdJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedHouseholdsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedHouseholdsTable,
    CachedHousehold,
    $$CachedHouseholdsTableFilterComposer,
    $$CachedHouseholdsTableOrderingComposer,
    $$CachedHouseholdsTableAnnotationComposer,
    $$CachedHouseholdsTableCreateCompanionBuilder,
    $$CachedHouseholdsTableUpdateCompanionBuilder,
    (
      CachedHousehold,
      BaseReferences<_$AppDatabase, $CachedHouseholdsTable, CachedHousehold>
    ),
    CachedHousehold,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedIngredientsTableTableManager get cachedIngredients =>
      $$CachedIngredientsTableTableManager(_db, _db.cachedIngredients);
  $$CachedPantryItemsTableTableManager get cachedPantryItems =>
      $$CachedPantryItemsTableTableManager(_db, _db.cachedPantryItems);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$CachedFavoritesTableTableManager get cachedFavorites =>
      $$CachedFavoritesTableTableManager(_db, _db.cachedFavorites);
  $$CachedHouseholdsTableTableManager get cachedHouseholds =>
      $$CachedHouseholdsTableTableManager(_db, _db.cachedHouseholds);
}
