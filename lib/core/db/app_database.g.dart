// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoryTemplatesTable extends CategoryTemplates
    with TableInfo<$CategoryTemplatesTable, CategoryTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inDailyBudgetMeta = const VerificationMeta(
    'inDailyBudget',
  );
  @override
  late final GeneratedColumn<bool> inDailyBudget = GeneratedColumn<bool>(
    'in_daily_budget',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_daily_budget" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _secondaryMeta = const VerificationMeta(
    'secondary',
  );
  @override
  late final GeneratedColumn<bool> secondary = GeneratedColumn<bool>(
    'secondary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("secondary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _toneMeta = const VerificationMeta('tone');
  @override
  late final GeneratedColumn<int> tone = GeneratedColumn<int>(
    'tone',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconKey,
    kind,
    role,
    sortOrder,
    inDailyBudget,
    hidden,
    secondary,
    tone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryTemplateRow> instance, {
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
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('in_daily_budget')) {
      context.handle(
        _inDailyBudgetMeta,
        inDailyBudget.isAcceptableOrUnknown(
          data['in_daily_budget']!,
          _inDailyBudgetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inDailyBudgetMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('secondary')) {
      context.handle(
        _secondaryMeta,
        secondary.isAcceptableOrUnknown(data['secondary']!, _secondaryMeta),
      );
    }
    if (data.containsKey('tone')) {
      context.handle(
        _toneMeta,
        tone.isAcceptableOrUnknown(data['tone']!, _toneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      inDailyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_daily_budget'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      secondary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}secondary'],
      )!,
      tone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tone'],
      ),
    );
  }

  @override
  $CategoryTemplatesTable createAlias(String alias) {
    return $CategoryTemplatesTable(attachedDatabase, alias);
  }
}

class CategoryTemplateRow extends DataClass
    implements Insertable<CategoryTemplateRow> {
  final String id;
  final String name;
  final String iconKey;
  final String kind;
  final String role;
  final int sortOrder;
  final bool inDailyBudget;

  /// Hidden from pickers; past transactions keep their snapshot (v2).
  final bool hidden;

  /// In the Secondary section rather than Main (v26).
  final bool secondary;

  /// A `CategoryTones` index or an ARGB colour the user picked; null follows the icon (v4).
  final int? tone;
  const CategoryTemplateRow({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.kind,
    required this.role,
    required this.sortOrder,
    required this.inDailyBudget,
    required this.hidden,
    required this.secondary,
    this.tone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['kind'] = Variable<String>(kind);
    map['role'] = Variable<String>(role);
    map['sort_order'] = Variable<int>(sortOrder);
    map['in_daily_budget'] = Variable<bool>(inDailyBudget);
    map['hidden'] = Variable<bool>(hidden);
    map['secondary'] = Variable<bool>(secondary);
    if (!nullToAbsent || tone != null) {
      map['tone'] = Variable<int>(tone);
    }
    return map;
  }

  CategoryTemplatesCompanion toCompanion(bool nullToAbsent) {
    return CategoryTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      kind: Value(kind),
      role: Value(role),
      sortOrder: Value(sortOrder),
      inDailyBudget: Value(inDailyBudget),
      hidden: Value(hidden),
      secondary: Value(secondary),
      tone: tone == null && nullToAbsent ? const Value.absent() : Value(tone),
    );
  }

  factory CategoryTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryTemplateRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      kind: serializer.fromJson<String>(json['kind']),
      role: serializer.fromJson<String>(json['role']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      inDailyBudget: serializer.fromJson<bool>(json['inDailyBudget']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      secondary: serializer.fromJson<bool>(json['secondary']),
      tone: serializer.fromJson<int?>(json['tone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'kind': serializer.toJson<String>(kind),
      'role': serializer.toJson<String>(role),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'inDailyBudget': serializer.toJson<bool>(inDailyBudget),
      'hidden': serializer.toJson<bool>(hidden),
      'secondary': serializer.toJson<bool>(secondary),
      'tone': serializer.toJson<int?>(tone),
    };
  }

  CategoryTemplateRow copyWith({
    String? id,
    String? name,
    String? iconKey,
    String? kind,
    String? role,
    int? sortOrder,
    bool? inDailyBudget,
    bool? hidden,
    bool? secondary,
    Value<int?> tone = const Value.absent(),
  }) => CategoryTemplateRow(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    kind: kind ?? this.kind,
    role: role ?? this.role,
    sortOrder: sortOrder ?? this.sortOrder,
    inDailyBudget: inDailyBudget ?? this.inDailyBudget,
    hidden: hidden ?? this.hidden,
    secondary: secondary ?? this.secondary,
    tone: tone.present ? tone.value : this.tone,
  );
  CategoryTemplateRow copyWithCompanion(CategoryTemplatesCompanion data) {
    return CategoryTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      role: data.role.present ? data.role.value : this.role,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      inDailyBudget: data.inDailyBudget.present
          ? data.inDailyBudget.value
          : this.inDailyBudget,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      secondary: data.secondary.present ? data.secondary.value : this.secondary,
      tone: data.tone.present ? data.tone.value : this.tone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('kind: $kind, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('inDailyBudget: $inDailyBudget, ')
          ..write('hidden: $hidden, ')
          ..write('secondary: $secondary, ')
          ..write('tone: $tone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    iconKey,
    kind,
    role,
    sortOrder,
    inDailyBudget,
    hidden,
    secondary,
    tone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryTemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.kind == this.kind &&
          other.role == this.role &&
          other.sortOrder == this.sortOrder &&
          other.inDailyBudget == this.inDailyBudget &&
          other.hidden == this.hidden &&
          other.secondary == this.secondary &&
          other.tone == this.tone);
}

class CategoryTemplatesCompanion extends UpdateCompanion<CategoryTemplateRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<String> kind;
  final Value<String> role;
  final Value<int> sortOrder;
  final Value<bool> inDailyBudget;
  final Value<bool> hidden;
  final Value<bool> secondary;
  final Value<int?> tone;
  final Value<int> rowid;
  const CategoryTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.role = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.inDailyBudget = const Value.absent(),
    this.hidden = const Value.absent(),
    this.secondary = const Value.absent(),
    this.tone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryTemplatesCompanion.insert({
    required String id,
    required String name,
    required String iconKey,
    required String kind,
    required String role,
    required int sortOrder,
    required bool inDailyBudget,
    this.hidden = const Value.absent(),
    this.secondary = const Value.absent(),
    this.tone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey),
       kind = Value(kind),
       role = Value(role),
       sortOrder = Value(sortOrder),
       inDailyBudget = Value(inDailyBudget);
  static Insertable<CategoryTemplateRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<String>? kind,
    Expression<String>? role,
    Expression<int>? sortOrder,
    Expression<bool>? inDailyBudget,
    Expression<bool>? hidden,
    Expression<bool>? secondary,
    Expression<int>? tone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (kind != null) 'kind': kind,
      if (role != null) 'role': role,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (inDailyBudget != null) 'in_daily_budget': inDailyBudget,
      if (hidden != null) 'hidden': hidden,
      if (secondary != null) 'secondary': secondary,
      if (tone != null) 'tone': tone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconKey,
    Value<String>? kind,
    Value<String>? role,
    Value<int>? sortOrder,
    Value<bool>? inDailyBudget,
    Value<bool>? hidden,
    Value<bool>? secondary,
    Value<int?>? tone,
    Value<int>? rowid,
  }) {
    return CategoryTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      kind: kind ?? this.kind,
      role: role ?? this.role,
      sortOrder: sortOrder ?? this.sortOrder,
      inDailyBudget: inDailyBudget ?? this.inDailyBudget,
      hidden: hidden ?? this.hidden,
      secondary: secondary ?? this.secondary,
      tone: tone ?? this.tone,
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
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (inDailyBudget.present) {
      map['in_daily_budget'] = Variable<bool>(inDailyBudget.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (secondary.present) {
      map['secondary'] = Variable<bool>(secondary.value);
    }
    if (tone.present) {
      map['tone'] = Variable<int>(tone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('kind: $kind, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('inDailyBudget: $inDailyBudget, ')
          ..write('hidden: $hidden, ')
          ..write('secondary: $secondary, ')
          ..write('tone: $tone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthCategoriesTable extends MonthCategories
    with TableInfo<$MonthCategoriesTable, MonthCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<String> monthKey = GeneratedColumn<String>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inDailyBudgetMeta = const VerificationMeta(
    'inDailyBudget',
  );
  @override
  late final GeneratedColumn<bool> inDailyBudget = GeneratedColumn<bool>(
    'in_daily_budget',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_daily_budget" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _secondaryMeta = const VerificationMeta(
    'secondary',
  );
  @override
  late final GeneratedColumn<bool> secondary = GeneratedColumn<bool>(
    'secondary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("secondary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _toneMeta = const VerificationMeta('tone');
  @override
  late final GeneratedColumn<int> tone = GeneratedColumn<int>(
    'tone',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    monthKey,
    id,
    name,
    iconKey,
    kind,
    role,
    sortOrder,
    inDailyBudget,
    hidden,
    secondary,
    tone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'month_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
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
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('in_daily_budget')) {
      context.handle(
        _inDailyBudgetMeta,
        inDailyBudget.isAcceptableOrUnknown(
          data['in_daily_budget']!,
          _inDailyBudgetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inDailyBudgetMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('secondary')) {
      context.handle(
        _secondaryMeta,
        secondary.isAcceptableOrUnknown(data['secondary']!, _secondaryMeta),
      );
    }
    if (data.containsKey('tone')) {
      context.handle(
        _toneMeta,
        tone.isAcceptableOrUnknown(data['tone']!, _toneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthKey, id};
  @override
  MonthCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthCategoryRow(
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_key'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      inDailyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_daily_budget'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      secondary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}secondary'],
      )!,
      tone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tone'],
      ),
    );
  }

  @override
  $MonthCategoriesTable createAlias(String alias) {
    return $MonthCategoriesTable(attachedDatabase, alias);
  }
}

class MonthCategoryRow extends DataClass
    implements Insertable<MonthCategoryRow> {
  final String monthKey;
  final String id;
  final String name;
  final String iconKey;
  final String kind;
  final String role;
  final int sortOrder;
  final bool inDailyBudget;

  /// Hidden from pickers; past transactions keep their snapshot (v2).
  final bool hidden;

  /// In the Secondary section rather than Main (v26).
  final bool secondary;

  /// A `CategoryTones` index or an ARGB colour the user picked; null follows the icon (v4).
  final int? tone;
  const MonthCategoryRow({
    required this.monthKey,
    required this.id,
    required this.name,
    required this.iconKey,
    required this.kind,
    required this.role,
    required this.sortOrder,
    required this.inDailyBudget,
    required this.hidden,
    required this.secondary,
    this.tone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_key'] = Variable<String>(monthKey);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['kind'] = Variable<String>(kind);
    map['role'] = Variable<String>(role);
    map['sort_order'] = Variable<int>(sortOrder);
    map['in_daily_budget'] = Variable<bool>(inDailyBudget);
    map['hidden'] = Variable<bool>(hidden);
    map['secondary'] = Variable<bool>(secondary);
    if (!nullToAbsent || tone != null) {
      map['tone'] = Variable<int>(tone);
    }
    return map;
  }

  MonthCategoriesCompanion toCompanion(bool nullToAbsent) {
    return MonthCategoriesCompanion(
      monthKey: Value(monthKey),
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      kind: Value(kind),
      role: Value(role),
      sortOrder: Value(sortOrder),
      inDailyBudget: Value(inDailyBudget),
      hidden: Value(hidden),
      secondary: Value(secondary),
      tone: tone == null && nullToAbsent ? const Value.absent() : Value(tone),
    );
  }

  factory MonthCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthCategoryRow(
      monthKey: serializer.fromJson<String>(json['monthKey']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      kind: serializer.fromJson<String>(json['kind']),
      role: serializer.fromJson<String>(json['role']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      inDailyBudget: serializer.fromJson<bool>(json['inDailyBudget']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      secondary: serializer.fromJson<bool>(json['secondary']),
      tone: serializer.fromJson<int?>(json['tone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthKey': serializer.toJson<String>(monthKey),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'kind': serializer.toJson<String>(kind),
      'role': serializer.toJson<String>(role),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'inDailyBudget': serializer.toJson<bool>(inDailyBudget),
      'hidden': serializer.toJson<bool>(hidden),
      'secondary': serializer.toJson<bool>(secondary),
      'tone': serializer.toJson<int?>(tone),
    };
  }

  MonthCategoryRow copyWith({
    String? monthKey,
    String? id,
    String? name,
    String? iconKey,
    String? kind,
    String? role,
    int? sortOrder,
    bool? inDailyBudget,
    bool? hidden,
    bool? secondary,
    Value<int?> tone = const Value.absent(),
  }) => MonthCategoryRow(
    monthKey: monthKey ?? this.monthKey,
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    kind: kind ?? this.kind,
    role: role ?? this.role,
    sortOrder: sortOrder ?? this.sortOrder,
    inDailyBudget: inDailyBudget ?? this.inDailyBudget,
    hidden: hidden ?? this.hidden,
    secondary: secondary ?? this.secondary,
    tone: tone.present ? tone.value : this.tone,
  );
  MonthCategoryRow copyWithCompanion(MonthCategoriesCompanion data) {
    return MonthCategoryRow(
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      role: data.role.present ? data.role.value : this.role,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      inDailyBudget: data.inDailyBudget.present
          ? data.inDailyBudget.value
          : this.inDailyBudget,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      secondary: data.secondary.present ? data.secondary.value : this.secondary,
      tone: data.tone.present ? data.tone.value : this.tone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthCategoryRow(')
          ..write('monthKey: $monthKey, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('kind: $kind, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('inDailyBudget: $inDailyBudget, ')
          ..write('hidden: $hidden, ')
          ..write('secondary: $secondary, ')
          ..write('tone: $tone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    monthKey,
    id,
    name,
    iconKey,
    kind,
    role,
    sortOrder,
    inDailyBudget,
    hidden,
    secondary,
    tone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthCategoryRow &&
          other.monthKey == this.monthKey &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.kind == this.kind &&
          other.role == this.role &&
          other.sortOrder == this.sortOrder &&
          other.inDailyBudget == this.inDailyBudget &&
          other.hidden == this.hidden &&
          other.secondary == this.secondary &&
          other.tone == this.tone);
}

class MonthCategoriesCompanion extends UpdateCompanion<MonthCategoryRow> {
  final Value<String> monthKey;
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<String> kind;
  final Value<String> role;
  final Value<int> sortOrder;
  final Value<bool> inDailyBudget;
  final Value<bool> hidden;
  final Value<bool> secondary;
  final Value<int?> tone;
  final Value<int> rowid;
  const MonthCategoriesCompanion({
    this.monthKey = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.role = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.inDailyBudget = const Value.absent(),
    this.hidden = const Value.absent(),
    this.secondary = const Value.absent(),
    this.tone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthCategoriesCompanion.insert({
    required String monthKey,
    required String id,
    required String name,
    required String iconKey,
    required String kind,
    required String role,
    required int sortOrder,
    required bool inDailyBudget,
    this.hidden = const Value.absent(),
    this.secondary = const Value.absent(),
    this.tone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : monthKey = Value(monthKey),
       id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey),
       kind = Value(kind),
       role = Value(role),
       sortOrder = Value(sortOrder),
       inDailyBudget = Value(inDailyBudget);
  static Insertable<MonthCategoryRow> custom({
    Expression<String>? monthKey,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<String>? kind,
    Expression<String>? role,
    Expression<int>? sortOrder,
    Expression<bool>? inDailyBudget,
    Expression<bool>? hidden,
    Expression<bool>? secondary,
    Expression<int>? tone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthKey != null) 'month_key': monthKey,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (kind != null) 'kind': kind,
      if (role != null) 'role': role,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (inDailyBudget != null) 'in_daily_budget': inDailyBudget,
      if (hidden != null) 'hidden': hidden,
      if (secondary != null) 'secondary': secondary,
      if (tone != null) 'tone': tone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthCategoriesCompanion copyWith({
    Value<String>? monthKey,
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconKey,
    Value<String>? kind,
    Value<String>? role,
    Value<int>? sortOrder,
    Value<bool>? inDailyBudget,
    Value<bool>? hidden,
    Value<bool>? secondary,
    Value<int?>? tone,
    Value<int>? rowid,
  }) {
    return MonthCategoriesCompanion(
      monthKey: monthKey ?? this.monthKey,
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      kind: kind ?? this.kind,
      role: role ?? this.role,
      sortOrder: sortOrder ?? this.sortOrder,
      inDailyBudget: inDailyBudget ?? this.inDailyBudget,
      hidden: hidden ?? this.hidden,
      secondary: secondary ?? this.secondary,
      tone: tone ?? this.tone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthKey.present) {
      map['month_key'] = Variable<String>(monthKey.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (inDailyBudget.present) {
      map['in_daily_budget'] = Variable<bool>(inDailyBudget.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (secondary.present) {
      map['secondary'] = Variable<bool>(secondary.value);
    }
    if (tone.present) {
      map['tone'] = Variable<int>(tone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthCategoriesCompanion(')
          ..write('monthKey: $monthKey, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('kind: $kind, ')
          ..write('role: $role, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('inDailyBudget: $inDailyBudget, ')
          ..write('hidden: $hidden, ')
          ..write('secondary: $secondary, ')
          ..write('tone: $tone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthsTable extends Months with TableInfo<$MonthsTable, MonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<String> monthKey = GeneratedColumn<String>(
    'month_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initializedAtMeta = const VerificationMeta(
    'initializedAt',
  );
  @override
  late final GeneratedColumn<DateTime> initializedAt =
      GeneratedColumn<DateTime>(
        'initialized_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [monthKey, initializedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'months';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('initialized_at')) {
      context.handle(
        _initializedAtMeta,
        initializedAt.isAcceptableOrUnknown(
          data['initialized_at']!,
          _initializedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initializedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthKey};
  @override
  MonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthRow(
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_key'],
      )!,
      initializedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}initialized_at'],
      )!,
    );
  }

  @override
  $MonthsTable createAlias(String alias) {
    return $MonthsTable(attachedDatabase, alias);
  }
}

class MonthRow extends DataClass implements Insertable<MonthRow> {
  final String monthKey;
  final DateTime initializedAt;
  const MonthRow({required this.monthKey, required this.initializedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_key'] = Variable<String>(monthKey);
    map['initialized_at'] = Variable<DateTime>(initializedAt);
    return map;
  }

  MonthsCompanion toCompanion(bool nullToAbsent) {
    return MonthsCompanion(
      monthKey: Value(monthKey),
      initializedAt: Value(initializedAt),
    );
  }

  factory MonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthRow(
      monthKey: serializer.fromJson<String>(json['monthKey']),
      initializedAt: serializer.fromJson<DateTime>(json['initializedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthKey': serializer.toJson<String>(monthKey),
      'initializedAt': serializer.toJson<DateTime>(initializedAt),
    };
  }

  MonthRow copyWith({String? monthKey, DateTime? initializedAt}) => MonthRow(
    monthKey: monthKey ?? this.monthKey,
    initializedAt: initializedAt ?? this.initializedAt,
  );
  MonthRow copyWithCompanion(MonthsCompanion data) {
    return MonthRow(
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      initializedAt: data.initializedAt.present
          ? data.initializedAt.value
          : this.initializedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthRow(')
          ..write('monthKey: $monthKey, ')
          ..write('initializedAt: $initializedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthKey, initializedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthRow &&
          other.monthKey == this.monthKey &&
          other.initializedAt == this.initializedAt);
}

class MonthsCompanion extends UpdateCompanion<MonthRow> {
  final Value<String> monthKey;
  final Value<DateTime> initializedAt;
  final Value<int> rowid;
  const MonthsCompanion({
    this.monthKey = const Value.absent(),
    this.initializedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthsCompanion.insert({
    required String monthKey,
    required DateTime initializedAt,
    this.rowid = const Value.absent(),
  }) : monthKey = Value(monthKey),
       initializedAt = Value(initializedAt);
  static Insertable<MonthRow> custom({
    Expression<String>? monthKey,
    Expression<DateTime>? initializedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthKey != null) 'month_key': monthKey,
      if (initializedAt != null) 'initialized_at': initializedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthsCompanion copyWith({
    Value<String>? monthKey,
    Value<DateTime>? initializedAt,
    Value<int>? rowid,
  }) {
    return MonthsCompanion(
      monthKey: monthKey ?? this.monthKey,
      initializedAt: initializedAt ?? this.initializedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthKey.present) {
      map['month_key'] = Variable<String>(monthKey.value);
    }
    if (initializedAt.present) {
      map['initialized_at'] = Variable<DateTime>(initializedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthsCompanion(')
          ..write('monthKey: $monthKey, ')
          ..write('initializedAt: $initializedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerTransactionsTable extends LedgerTransactions
    with TableInfo<$LedgerTransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthKeyMeta = const VerificationMeta(
    'monthKey',
  );
  @override
  late final GeneratedColumn<String> monthKey = GeneratedColumn<String>(
    'month_key',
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIconMeta = const VerificationMeta(
    'categoryIcon',
  );
  @override
  late final GeneratedColumn<String> categoryIcon = GeneratedColumn<String>(
    'category_icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryRoleMeta = const VerificationMeta(
    'categoryRole',
  );
  @override
  late final GeneratedColumn<String> categoryRole = GeneratedColumn<String>(
    'category_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryToneMeta = const VerificationMeta(
    'categoryTone',
  );
  @override
  late final GeneratedColumn<int> categoryTone = GeneratedColumn<int>(
    'category_tone',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  @override
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('paid'),
  );
  static const VerificationMeta _savedQrIdMeta = const VerificationMeta(
    'savedQrId',
  );
  @override
  late final GeneratedColumn<String> savedQrId = GeneratedColumn<String>(
    'saved_qr_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billPhotoPathMeta = const VerificationMeta(
    'billPhotoPath',
  );
  @override
  late final GeneratedColumn<String> billPhotoPath = GeneratedColumn<String>(
    'bill_photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billThumbPathMeta = const VerificationMeta(
    'billThumbPath',
  );
  @override
  late final GeneratedColumn<String> billThumbPath = GeneratedColumn<String>(
    'bill_thumb_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platformIdMeta = const VerificationMeta(
    'platformId',
  );
  @override
  late final GeneratedColumn<String> platformId = GeneratedColumn<String>(
    'platform_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeNameMeta = const VerificationMeta(
    'placeName',
  );
  @override
  late final GeneratedColumn<String> placeName = GeneratedColumn<String>(
    'place_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthKey,
    kind,
    amount,
    categoryId,
    categoryName,
    categoryIcon,
    categoryRole,
    categoryTone,
    walletId,
    note,
    title,
    occurredAt,
    createdAt,
    updatedAt,
    status,
    savedQrId,
    billPhotoPath,
    billThumbPath,
    platformId,
    placeName,
    latitude,
    longitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month_key')) {
      context.handle(
        _monthKeyMeta,
        monthKey.isAcceptableOrUnknown(data['month_key']!, _monthKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryNameMeta);
    }
    if (data.containsKey('category_icon')) {
      context.handle(
        _categoryIconMeta,
        categoryIcon.isAcceptableOrUnknown(
          data['category_icon']!,
          _categoryIconMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryIconMeta);
    }
    if (data.containsKey('category_role')) {
      context.handle(
        _categoryRoleMeta,
        categoryRole.isAcceptableOrUnknown(
          data['category_role']!,
          _categoryRoleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryRoleMeta);
    }
    if (data.containsKey('category_tone')) {
      context.handle(
        _categoryToneMeta,
        categoryTone.isAcceptableOrUnknown(
          data['category_tone']!,
          _categoryToneMeta,
        ),
      );
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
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
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('saved_qr_id')) {
      context.handle(
        _savedQrIdMeta,
        savedQrId.isAcceptableOrUnknown(data['saved_qr_id']!, _savedQrIdMeta),
      );
    }
    if (data.containsKey('bill_photo_path')) {
      context.handle(
        _billPhotoPathMeta,
        billPhotoPath.isAcceptableOrUnknown(
          data['bill_photo_path']!,
          _billPhotoPathMeta,
        ),
      );
    }
    if (data.containsKey('bill_thumb_path')) {
      context.handle(
        _billThumbPathMeta,
        billThumbPath.isAcceptableOrUnknown(
          data['bill_thumb_path']!,
          _billThumbPathMeta,
        ),
      );
    }
    if (data.containsKey('platform_id')) {
      context.handle(
        _platformIdMeta,
        platformId.isAcceptableOrUnknown(data['platform_id']!, _platformIdMeta),
      );
    }
    if (data.containsKey('place_name')) {
      context.handle(
        _placeNameMeta,
        placeName.isAcceptableOrUnknown(data['place_name']!, _placeNameMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      monthKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      categoryIcon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_icon'],
      )!,
      categoryRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_role'],
      )!,
      categoryTone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_tone'],
      ),
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      savedQrId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_qr_id'],
      ),
      billPhotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_photo_path'],
      ),
      billThumbPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_thumb_path'],
      ),
      platformId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_id'],
      ),
      placeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_name'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
    );
  }

  @override
  $LedgerTransactionsTable createAlias(String alias) {
    return $LedgerTransactionsTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String monthKey;
  final String kind;
  final int amount;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryRole;

  /// The category's picked colour at save time; null follows [categoryIcon] (v4).
  final int? categoryTone;
  final String walletId;

  /// The description under the title (named note before v11).
  final String note;

  /// What the user calls it; empty shows the category's name (v11).
  final String title;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// `paid`, or `pending` while a QR payment waits for the user's "did you pay?" (v2).
  final String status;

  /// The fixed bill this paid, if any (v2).
  final String? savedQrId;

  /// Bill photo and its thumbnail, relative to the app documents folder (v2).
  final String? billPhotoPath;
  final String? billThumbPath;

  /// The app it was bought on (Shopee, Grab...), by its id in TransactionPlatforms; null for none (v21).
  final String? platformId;

  /// Where it was spent: the place's name, and its coordinates when it came from the phone's location (v27).
  final String? placeName;
  final double? latitude;
  final double? longitude;
  const TransactionRow({
    required this.id,
    required this.monthKey,
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryRole,
    this.categoryTone,
    required this.walletId,
    required this.note,
    required this.title,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    this.savedQrId,
    this.billPhotoPath,
    this.billThumbPath,
    this.platformId,
    this.placeName,
    this.latitude,
    this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month_key'] = Variable<String>(monthKey);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<String>(categoryId);
    map['category_name'] = Variable<String>(categoryName);
    map['category_icon'] = Variable<String>(categoryIcon);
    map['category_role'] = Variable<String>(categoryRole);
    if (!nullToAbsent || categoryTone != null) {
      map['category_tone'] = Variable<int>(categoryTone);
    }
    map['wallet_id'] = Variable<String>(walletId);
    map['note'] = Variable<String>(note);
    map['title'] = Variable<String>(title);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || savedQrId != null) {
      map['saved_qr_id'] = Variable<String>(savedQrId);
    }
    if (!nullToAbsent || billPhotoPath != null) {
      map['bill_photo_path'] = Variable<String>(billPhotoPath);
    }
    if (!nullToAbsent || billThumbPath != null) {
      map['bill_thumb_path'] = Variable<String>(billThumbPath);
    }
    if (!nullToAbsent || platformId != null) {
      map['platform_id'] = Variable<String>(platformId);
    }
    if (!nullToAbsent || placeName != null) {
      map['place_name'] = Variable<String>(placeName);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    return map;
  }

  LedgerTransactionsCompanion toCompanion(bool nullToAbsent) {
    return LedgerTransactionsCompanion(
      id: Value(id),
      monthKey: Value(monthKey),
      kind: Value(kind),
      amount: Value(amount),
      categoryId: Value(categoryId),
      categoryName: Value(categoryName),
      categoryIcon: Value(categoryIcon),
      categoryRole: Value(categoryRole),
      categoryTone: categoryTone == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryTone),
      walletId: Value(walletId),
      note: Value(note),
      title: Value(title),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      status: Value(status),
      savedQrId: savedQrId == null && nullToAbsent
          ? const Value.absent()
          : Value(savedQrId),
      billPhotoPath: billPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(billPhotoPath),
      billThumbPath: billThumbPath == null && nullToAbsent
          ? const Value.absent()
          : Value(billThumbPath),
      platformId: platformId == null && nullToAbsent
          ? const Value.absent()
          : Value(platformId),
      placeName: placeName == null && nullToAbsent
          ? const Value.absent()
          : Value(placeName),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      monthKey: serializer.fromJson<String>(json['monthKey']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      categoryIcon: serializer.fromJson<String>(json['categoryIcon']),
      categoryRole: serializer.fromJson<String>(json['categoryRole']),
      categoryTone: serializer.fromJson<int?>(json['categoryTone']),
      walletId: serializer.fromJson<String>(json['walletId']),
      note: serializer.fromJson<String>(json['note']),
      title: serializer.fromJson<String>(json['title']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      status: serializer.fromJson<String>(json['status']),
      savedQrId: serializer.fromJson<String?>(json['savedQrId']),
      billPhotoPath: serializer.fromJson<String?>(json['billPhotoPath']),
      billThumbPath: serializer.fromJson<String?>(json['billThumbPath']),
      platformId: serializer.fromJson<String?>(json['platformId']),
      placeName: serializer.fromJson<String?>(json['placeName']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'monthKey': serializer.toJson<String>(monthKey),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'categoryIcon': serializer.toJson<String>(categoryIcon),
      'categoryRole': serializer.toJson<String>(categoryRole),
      'categoryTone': serializer.toJson<int?>(categoryTone),
      'walletId': serializer.toJson<String>(walletId),
      'note': serializer.toJson<String>(note),
      'title': serializer.toJson<String>(title),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'status': serializer.toJson<String>(status),
      'savedQrId': serializer.toJson<String?>(savedQrId),
      'billPhotoPath': serializer.toJson<String?>(billPhotoPath),
      'billThumbPath': serializer.toJson<String?>(billThumbPath),
      'platformId': serializer.toJson<String?>(platformId),
      'placeName': serializer.toJson<String?>(placeName),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? monthKey,
    String? kind,
    int? amount,
    String? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? categoryRole,
    Value<int?> categoryTone = const Value.absent(),
    String? walletId,
    String? note,
    String? title,
    DateTime? occurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? status,
    Value<String?> savedQrId = const Value.absent(),
    Value<String?> billPhotoPath = const Value.absent(),
    Value<String?> billThumbPath = const Value.absent(),
    Value<String?> platformId = const Value.absent(),
    Value<String?> placeName = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
  }) => TransactionRow(
    id: id ?? this.id,
    monthKey: monthKey ?? this.monthKey,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    categoryIcon: categoryIcon ?? this.categoryIcon,
    categoryRole: categoryRole ?? this.categoryRole,
    categoryTone: categoryTone.present ? categoryTone.value : this.categoryTone,
    walletId: walletId ?? this.walletId,
    note: note ?? this.note,
    title: title ?? this.title,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    status: status ?? this.status,
    savedQrId: savedQrId.present ? savedQrId.value : this.savedQrId,
    billPhotoPath: billPhotoPath.present
        ? billPhotoPath.value
        : this.billPhotoPath,
    billThumbPath: billThumbPath.present
        ? billThumbPath.value
        : this.billThumbPath,
    platformId: platformId.present ? platformId.value : this.platformId,
    placeName: placeName.present ? placeName.value : this.placeName,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
  );
  TransactionRow copyWithCompanion(LedgerTransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      monthKey: data.monthKey.present ? data.monthKey.value : this.monthKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      categoryIcon: data.categoryIcon.present
          ? data.categoryIcon.value
          : this.categoryIcon,
      categoryRole: data.categoryRole.present
          ? data.categoryRole.value
          : this.categoryRole,
      categoryTone: data.categoryTone.present
          ? data.categoryTone.value
          : this.categoryTone,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      note: data.note.present ? data.note.value : this.note,
      title: data.title.present ? data.title.value : this.title,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      status: data.status.present ? data.status.value : this.status,
      savedQrId: data.savedQrId.present ? data.savedQrId.value : this.savedQrId,
      billPhotoPath: data.billPhotoPath.present
          ? data.billPhotoPath.value
          : this.billPhotoPath,
      billThumbPath: data.billThumbPath.present
          ? data.billThumbPath.value
          : this.billThumbPath,
      platformId: data.platformId.present
          ? data.platformId.value
          : this.platformId,
      placeName: data.placeName.present ? data.placeName.value : this.placeName,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('categoryIcon: $categoryIcon, ')
          ..write('categoryRole: $categoryRole, ')
          ..write('categoryTone: $categoryTone, ')
          ..write('walletId: $walletId, ')
          ..write('note: $note, ')
          ..write('title: $title, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('status: $status, ')
          ..write('savedQrId: $savedQrId, ')
          ..write('billPhotoPath: $billPhotoPath, ')
          ..write('billThumbPath: $billThumbPath, ')
          ..write('platformId: $platformId, ')
          ..write('placeName: $placeName, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    monthKey,
    kind,
    amount,
    categoryId,
    categoryName,
    categoryIcon,
    categoryRole,
    categoryTone,
    walletId,
    note,
    title,
    occurredAt,
    createdAt,
    updatedAt,
    status,
    savedQrId,
    billPhotoPath,
    billThumbPath,
    platformId,
    placeName,
    latitude,
    longitude,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.monthKey == this.monthKey &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.categoryIcon == this.categoryIcon &&
          other.categoryRole == this.categoryRole &&
          other.categoryTone == this.categoryTone &&
          other.walletId == this.walletId &&
          other.note == this.note &&
          other.title == this.title &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.status == this.status &&
          other.savedQrId == this.savedQrId &&
          other.billPhotoPath == this.billPhotoPath &&
          other.billThumbPath == this.billThumbPath &&
          other.platformId == this.platformId &&
          other.placeName == this.placeName &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class LedgerTransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> monthKey;
  final Value<String> kind;
  final Value<int> amount;
  final Value<String> categoryId;
  final Value<String> categoryName;
  final Value<String> categoryIcon;
  final Value<String> categoryRole;
  final Value<int?> categoryTone;
  final Value<String> walletId;
  final Value<String> note;
  final Value<String> title;
  final Value<DateTime> occurredAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> status;
  final Value<String?> savedQrId;
  final Value<String?> billPhotoPath;
  final Value<String?> billThumbPath;
  final Value<String?> platformId;
  final Value<String?> placeName;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int> rowid;
  const LedgerTransactionsCompanion({
    this.id = const Value.absent(),
    this.monthKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.categoryIcon = const Value.absent(),
    this.categoryRole = const Value.absent(),
    this.categoryTone = const Value.absent(),
    this.walletId = const Value.absent(),
    this.note = const Value.absent(),
    this.title = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.savedQrId = const Value.absent(),
    this.billPhotoPath = const Value.absent(),
    this.billThumbPath = const Value.absent(),
    this.platformId = const Value.absent(),
    this.placeName = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerTransactionsCompanion.insert({
    required String id,
    required String monthKey,
    required String kind,
    required int amount,
    required String categoryId,
    required String categoryName,
    required String categoryIcon,
    required String categoryRole,
    this.categoryTone = const Value.absent(),
    required String walletId,
    this.note = const Value.absent(),
    this.title = const Value.absent(),
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.status = const Value.absent(),
    this.savedQrId = const Value.absent(),
    this.billPhotoPath = const Value.absent(),
    this.billThumbPath = const Value.absent(),
    this.platformId = const Value.absent(),
    this.placeName = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       monthKey = Value(monthKey),
       kind = Value(kind),
       amount = Value(amount),
       categoryId = Value(categoryId),
       categoryName = Value(categoryName),
       categoryIcon = Value(categoryIcon),
       categoryRole = Value(categoryRole),
       walletId = Value(walletId),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? monthKey,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? categoryId,
    Expression<String>? categoryName,
    Expression<String>? categoryIcon,
    Expression<String>? categoryRole,
    Expression<int>? categoryTone,
    Expression<String>? walletId,
    Expression<String>? note,
    Expression<String>? title,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? status,
    Expression<String>? savedQrId,
    Expression<String>? billPhotoPath,
    Expression<String>? billThumbPath,
    Expression<String>? platformId,
    Expression<String>? placeName,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthKey != null) 'month_key': monthKey,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (categoryIcon != null) 'category_icon': categoryIcon,
      if (categoryRole != null) 'category_role': categoryRole,
      if (categoryTone != null) 'category_tone': categoryTone,
      if (walletId != null) 'wallet_id': walletId,
      if (note != null) 'note': note,
      if (title != null) 'title': title,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (status != null) 'status': status,
      if (savedQrId != null) 'saved_qr_id': savedQrId,
      if (billPhotoPath != null) 'bill_photo_path': billPhotoPath,
      if (billThumbPath != null) 'bill_thumb_path': billThumbPath,
      if (platformId != null) 'platform_id': platformId,
      if (placeName != null) 'place_name': placeName,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? monthKey,
    Value<String>? kind,
    Value<int>? amount,
    Value<String>? categoryId,
    Value<String>? categoryName,
    Value<String>? categoryIcon,
    Value<String>? categoryRole,
    Value<int?>? categoryTone,
    Value<String>? walletId,
    Value<String>? note,
    Value<String>? title,
    Value<DateTime>? occurredAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? status,
    Value<String?>? savedQrId,
    Value<String?>? billPhotoPath,
    Value<String?>? billThumbPath,
    Value<String?>? platformId,
    Value<String?>? placeName,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int>? rowid,
  }) {
    return LedgerTransactionsCompanion(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryRole: categoryRole ?? this.categoryRole,
      categoryTone: categoryTone ?? this.categoryTone,
      walletId: walletId ?? this.walletId,
      note: note ?? this.note,
      title: title ?? this.title,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      savedQrId: savedQrId ?? this.savedQrId,
      billPhotoPath: billPhotoPath ?? this.billPhotoPath,
      billThumbPath: billThumbPath ?? this.billThumbPath,
      platformId: platformId ?? this.platformId,
      placeName: placeName ?? this.placeName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monthKey.present) {
      map['month_key'] = Variable<String>(monthKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (categoryIcon.present) {
      map['category_icon'] = Variable<String>(categoryIcon.value);
    }
    if (categoryRole.present) {
      map['category_role'] = Variable<String>(categoryRole.value);
    }
    if (categoryTone.present) {
      map['category_tone'] = Variable<int>(categoryTone.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (savedQrId.present) {
      map['saved_qr_id'] = Variable<String>(savedQrId.value);
    }
    if (billPhotoPath.present) {
      map['bill_photo_path'] = Variable<String>(billPhotoPath.value);
    }
    if (billThumbPath.present) {
      map['bill_thumb_path'] = Variable<String>(billThumbPath.value);
    }
    if (platformId.present) {
      map['platform_id'] = Variable<String>(platformId.value);
    }
    if (placeName.present) {
      map['place_name'] = Variable<String>(placeName.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('monthKey: $monthKey, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('categoryIcon: $categoryIcon, ')
          ..write('categoryRole: $categoryRole, ')
          ..write('categoryTone: $categoryTone, ')
          ..write('walletId: $walletId, ')
          ..write('note: $note, ')
          ..write('title: $title, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('status: $status, ')
          ..write('savedQrId: $savedQrId, ')
          ..write('billPhotoPath: $billPhotoPath, ')
          ..write('billThumbPath: $billThumbPath, ')
          ..write('platformId: $platformId, ')
          ..write('placeName: $placeName, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WalletsTable extends Wallets with TableInfo<$WalletsTable, WalletRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('standard'),
  );
  static const VerificationMeta _creditOwedMeta = const VerificationMeta(
    'creditOwed',
  );
  @override
  late final GeneratedColumn<int> creditOwed = GeneratedColumn<int>(
    'credit_owed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditOwedAtMeta = const VerificationMeta(
    'creditOwedAt',
  );
  @override
  late final GeneratedColumn<DateTime> creditOwedAt = GeneratedColumn<DateTime>(
    'credit_owed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sortOrder,
    kind,
    creditOwed,
    creditOwedAt,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletRow> instance, {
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
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('credit_owed')) {
      context.handle(
        _creditOwedMeta,
        creditOwed.isAcceptableOrUnknown(data['credit_owed']!, _creditOwedMeta),
      );
    }
    if (data.containsKey('credit_owed_at')) {
      context.handle(
        _creditOwedAtMeta,
        creditOwedAt.isAcceptableOrUnknown(
          data['credit_owed_at']!,
          _creditOwedAtMeta,
        ),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      creditOwed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_owed'],
      ),
      creditOwedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}credit_owed_at'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $WalletsTable createAlias(String alias) {
    return $WalletsTable(attachedDatabase, alias);
  }
}

class WalletRow extends DataClass implements Insertable<WalletRow> {
  final String id;
  final String name;
  final int sortOrder;

  /// `standard`, or `credit` for a credit card the user pays off (v8).
  final String kind;

  /// A credit card's debt as the user last set it; spending and payments after [creditOwedAt] move it (v8).
  final int? creditOwed;
  final DateTime? creditOwedAt;

  /// Left out of the pickers; it stays listed on Sources and on what already uses it (v14).
  final bool hidden;
  const WalletRow({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.kind,
    this.creditOwed,
    this.creditOwedAt,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || creditOwed != null) {
      map['credit_owed'] = Variable<int>(creditOwed);
    }
    if (!nullToAbsent || creditOwedAt != null) {
      map['credit_owed_at'] = Variable<DateTime>(creditOwedAt);
    }
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  WalletsCompanion toCompanion(bool nullToAbsent) {
    return WalletsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      kind: Value(kind),
      creditOwed: creditOwed == null && nullToAbsent
          ? const Value.absent()
          : Value(creditOwed),
      creditOwedAt: creditOwedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(creditOwedAt),
      hidden: Value(hidden),
    );
  }

  factory WalletRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      kind: serializer.fromJson<String>(json['kind']),
      creditOwed: serializer.fromJson<int?>(json['creditOwed']),
      creditOwedAt: serializer.fromJson<DateTime?>(json['creditOwedAt']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'kind': serializer.toJson<String>(kind),
      'creditOwed': serializer.toJson<int?>(creditOwed),
      'creditOwedAt': serializer.toJson<DateTime?>(creditOwedAt),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  WalletRow copyWith({
    String? id,
    String? name,
    int? sortOrder,
    String? kind,
    Value<int?> creditOwed = const Value.absent(),
    Value<DateTime?> creditOwedAt = const Value.absent(),
    bool? hidden,
  }) => WalletRow(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    kind: kind ?? this.kind,
    creditOwed: creditOwed.present ? creditOwed.value : this.creditOwed,
    creditOwedAt: creditOwedAt.present ? creditOwedAt.value : this.creditOwedAt,
    hidden: hidden ?? this.hidden,
  );
  WalletRow copyWithCompanion(WalletsCompanion data) {
    return WalletRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      kind: data.kind.present ? data.kind.value : this.kind,
      creditOwed: data.creditOwed.present
          ? data.creditOwed.value
          : this.creditOwed,
      creditOwedAt: data.creditOwedAt.present
          ? data.creditOwedAt.value
          : this.creditOwedAt,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('kind: $kind, ')
          ..write('creditOwed: $creditOwed, ')
          ..write('creditOwedAt: $creditOwedAt, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, sortOrder, kind, creditOwed, creditOwedAt, hidden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.kind == this.kind &&
          other.creditOwed == this.creditOwed &&
          other.creditOwedAt == this.creditOwedAt &&
          other.hidden == this.hidden);
}

class WalletsCompanion extends UpdateCompanion<WalletRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<String> kind;
  final Value<int?> creditOwed;
  final Value<DateTime?> creditOwedAt;
  final Value<bool> hidden;
  final Value<int> rowid;
  const WalletsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.kind = const Value.absent(),
    this.creditOwed = const Value.absent(),
    this.creditOwedAt = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletsCompanion.insert({
    required String id,
    required String name,
    required int sortOrder,
    this.kind = const Value.absent(),
    this.creditOwed = const Value.absent(),
    this.creditOwedAt = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<WalletRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<String>? kind,
    Expression<int>? creditOwed,
    Expression<DateTime>? creditOwedAt,
    Expression<bool>? hidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (kind != null) 'kind': kind,
      if (creditOwed != null) 'credit_owed': creditOwed,
      if (creditOwedAt != null) 'credit_owed_at': creditOwedAt,
      if (hidden != null) 'hidden': hidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<String>? kind,
    Value<int?>? creditOwed,
    Value<DateTime?>? creditOwedAt,
    Value<bool>? hidden,
    Value<int>? rowid,
  }) {
    return WalletsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      kind: kind ?? this.kind,
      creditOwed: creditOwed ?? this.creditOwed,
      creditOwedAt: creditOwedAt ?? this.creditOwedAt,
      hidden: hidden ?? this.hidden,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (creditOwed.present) {
      map['credit_owed'] = Variable<int>(creditOwed.value);
    }
    if (creditOwedAt.present) {
      map['credit_owed_at'] = Variable<DateTime>(creditOwedAt.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('kind: $kind, ')
          ..write('creditOwed: $creditOwed, ')
          ..write('creditOwedAt: $creditOwedAt, ')
          ..write('hidden: $hidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedQrsTable extends SavedQrs
    with TableInfo<$SavedQrsTable, SavedQrRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedQrsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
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
  static const VerificationMeta _payeeNameMeta = const VerificationMeta(
    'payeeName',
  );
  @override
  late final GeneratedColumn<String> payeeName = GeneratedColumn<String>(
    'payee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountModeMeta = const VerificationMeta(
    'amountMode',
  );
  @override
  late final GeneratedColumn<String> amountMode = GeneratedColumn<String>(
    'amount_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  @override
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindOnMeta = const VerificationMeta(
    'remindOn',
  );
  @override
  late final GeneratedColumn<bool> remindOn = GeneratedColumn<bool>(
    'remind_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("remind_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _remindOffsetsMeta = const VerificationMeta(
    'remindOffsets',
  );
  @override
  late final GeneratedColumn<String> remindOffsets = GeneratedColumn<String>(
    'remind_offsets',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1,0'),
  );
  static const VerificationMeta _remindMinutesMeta = const VerificationMeta(
    'remindMinutes',
  );
  @override
  late final GeneratedColumn<int> remindMinutes = GeneratedColumn<int>(
    'remind_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(540),
  );
  static const VerificationMeta _remindOverdueMeta = const VerificationMeta(
    'remindOverdue',
  );
  @override
  late final GeneratedColumn<bool> remindOverdue = GeneratedColumn<bool>(
    'remind_overdue',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("remind_overdue" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastPaidPeriodMeta = const VerificationMeta(
    'lastPaidPeriod',
  );
  @override
  late final GeneratedColumn<String> lastPaidPeriod = GeneratedColumn<String>(
    'last_paid_period',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _useCountMeta = const VerificationMeta(
    'useCount',
  );
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
    'use_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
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
    kind,
    name,
    description,
    iconKey,
    payload,
    payeeName,
    amountMode,
    amount,
    categoryId,
    walletId,
    repeat,
    dueDay,
    dueDate,
    remindOn,
    remindOffsets,
    remindMinutes,
    remindOverdue,
    lastPaidPeriod,
    useCount,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_qrs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedQrRow> instance, {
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
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('payee_name')) {
      context.handle(
        _payeeNameMeta,
        payeeName.isAcceptableOrUnknown(data['payee_name']!, _payeeNameMeta),
      );
    }
    if (data.containsKey('amount_mode')) {
      context.handle(
        _amountModeMeta,
        amountMode.isAcceptableOrUnknown(data['amount_mode']!, _amountModeMeta),
      );
    } else if (isInserting) {
      context.missing(_amountModeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('remind_on')) {
      context.handle(
        _remindOnMeta,
        remindOn.isAcceptableOrUnknown(data['remind_on']!, _remindOnMeta),
      );
    }
    if (data.containsKey('remind_offsets')) {
      context.handle(
        _remindOffsetsMeta,
        remindOffsets.isAcceptableOrUnknown(
          data['remind_offsets']!,
          _remindOffsetsMeta,
        ),
      );
    }
    if (data.containsKey('remind_minutes')) {
      context.handle(
        _remindMinutesMeta,
        remindMinutes.isAcceptableOrUnknown(
          data['remind_minutes']!,
          _remindMinutesMeta,
        ),
      );
    }
    if (data.containsKey('remind_overdue')) {
      context.handle(
        _remindOverdueMeta,
        remindOverdue.isAcceptableOrUnknown(
          data['remind_overdue']!,
          _remindOverdueMeta,
        ),
      );
    }
    if (data.containsKey('last_paid_period')) {
      context.handle(
        _lastPaidPeriodMeta,
        lastPaidPeriod.isAcceptableOrUnknown(
          data['last_paid_period']!,
          _lastPaidPeriodMeta,
        ),
      );
    }
    if (data.containsKey('use_count')) {
      context.handle(
        _useCountMeta,
        useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
  SavedQrRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedQrRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      payeeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_name'],
      )!,
      amountMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_mode'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      remindOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remind_on'],
      )!,
      remindOffsets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remind_offsets'],
      )!,
      remindMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_minutes'],
      )!,
      remindOverdue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remind_overdue'],
      )!,
      lastPaidPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_paid_period'],
      ),
      useCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_count'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavedQrsTable createAlias(String alias) {
    return $SavedQrsTable(attachedDatabase, alias);
  }
}

class SavedQrRow extends DataClass implements Insertable<SavedQrRow> {
  final String id;

  /// `expense` or `income`; added in v10, so older rows are expenses.
  final String kind;
  final String name;

  /// Optional; added in v13.
  final String description;
  final String iconKey;

  /// The raw code text, so the same code can be shown again; bank and account, if any, are read from it.
  final String payload;
  final String payeeName;

  /// `fixed`, `last` or `ask`.
  final String amountMode;
  final int? amount;
  final String categoryId;
  final String walletId;

  /// `monthly`, `quarterly`, `once` or `none`.
  final String repeat;
  final int? dueDay;
  final DateTime? dueDate;

  /// The master switch for this bill's reminders.
  final bool remindOn;

  /// Days before the due day, comma separated ("1,0").
  final String remindOffsets;

  /// Minutes after midnight; 540 is 09:00.
  final int remindMinutes;
  final bool remindOverdue;

  /// Period key (yyyy-MM of the due date) last marked paid.
  final String? lastPaidPeriod;
  final int useCount;

  /// Place in its kind's list once the user has reordered it; added in v22. Null rows follow, most used first.
  final int? sortOrder;
  final DateTime createdAt;
  const SavedQrRow({
    required this.id,
    required this.kind,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.payload,
    required this.payeeName,
    required this.amountMode,
    this.amount,
    required this.categoryId,
    required this.walletId,
    required this.repeat,
    this.dueDay,
    this.dueDate,
    required this.remindOn,
    required this.remindOffsets,
    required this.remindMinutes,
    required this.remindOverdue,
    this.lastPaidPeriod,
    required this.useCount,
    this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['icon_key'] = Variable<String>(iconKey);
    map['payload'] = Variable<String>(payload);
    map['payee_name'] = Variable<String>(payeeName);
    map['amount_mode'] = Variable<String>(amountMode);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    map['category_id'] = Variable<String>(categoryId);
    map['wallet_id'] = Variable<String>(walletId);
    map['repeat'] = Variable<String>(repeat);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['remind_on'] = Variable<bool>(remindOn);
    map['remind_offsets'] = Variable<String>(remindOffsets);
    map['remind_minutes'] = Variable<int>(remindMinutes);
    map['remind_overdue'] = Variable<bool>(remindOverdue);
    if (!nullToAbsent || lastPaidPeriod != null) {
      map['last_paid_period'] = Variable<String>(lastPaidPeriod);
    }
    map['use_count'] = Variable<int>(useCount);
    if (!nullToAbsent || sortOrder != null) {
      map['sort_order'] = Variable<int>(sortOrder);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedQrsCompanion toCompanion(bool nullToAbsent) {
    return SavedQrsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      description: Value(description),
      iconKey: Value(iconKey),
      payload: Value(payload),
      payeeName: Value(payeeName),
      amountMode: Value(amountMode),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      categoryId: Value(categoryId),
      walletId: Value(walletId),
      repeat: Value(repeat),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      remindOn: Value(remindOn),
      remindOffsets: Value(remindOffsets),
      remindMinutes: Value(remindMinutes),
      remindOverdue: Value(remindOverdue),
      lastPaidPeriod: lastPaidPeriod == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPaidPeriod),
      useCount: Value(useCount),
      sortOrder: sortOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory SavedQrRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedQrRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      payload: serializer.fromJson<String>(json['payload']),
      payeeName: serializer.fromJson<String>(json['payeeName']),
      amountMode: serializer.fromJson<String>(json['amountMode']),
      amount: serializer.fromJson<int?>(json['amount']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      walletId: serializer.fromJson<String>(json['walletId']),
      repeat: serializer.fromJson<String>(json['repeat']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      remindOn: serializer.fromJson<bool>(json['remindOn']),
      remindOffsets: serializer.fromJson<String>(json['remindOffsets']),
      remindMinutes: serializer.fromJson<int>(json['remindMinutes']),
      remindOverdue: serializer.fromJson<bool>(json['remindOverdue']),
      lastPaidPeriod: serializer.fromJson<String?>(json['lastPaidPeriod']),
      useCount: serializer.fromJson<int>(json['useCount']),
      sortOrder: serializer.fromJson<int?>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'iconKey': serializer.toJson<String>(iconKey),
      'payload': serializer.toJson<String>(payload),
      'payeeName': serializer.toJson<String>(payeeName),
      'amountMode': serializer.toJson<String>(amountMode),
      'amount': serializer.toJson<int?>(amount),
      'categoryId': serializer.toJson<String>(categoryId),
      'walletId': serializer.toJson<String>(walletId),
      'repeat': serializer.toJson<String>(repeat),
      'dueDay': serializer.toJson<int?>(dueDay),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'remindOn': serializer.toJson<bool>(remindOn),
      'remindOffsets': serializer.toJson<String>(remindOffsets),
      'remindMinutes': serializer.toJson<int>(remindMinutes),
      'remindOverdue': serializer.toJson<bool>(remindOverdue),
      'lastPaidPeriod': serializer.toJson<String?>(lastPaidPeriod),
      'useCount': serializer.toJson<int>(useCount),
      'sortOrder': serializer.toJson<int?>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedQrRow copyWith({
    String? id,
    String? kind,
    String? name,
    String? description,
    String? iconKey,
    String? payload,
    String? payeeName,
    String? amountMode,
    Value<int?> amount = const Value.absent(),
    String? categoryId,
    String? walletId,
    String? repeat,
    Value<int?> dueDay = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    bool? remindOn,
    String? remindOffsets,
    int? remindMinutes,
    bool? remindOverdue,
    Value<String?> lastPaidPeriod = const Value.absent(),
    int? useCount,
    Value<int?> sortOrder = const Value.absent(),
    DateTime? createdAt,
  }) => SavedQrRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    description: description ?? this.description,
    iconKey: iconKey ?? this.iconKey,
    payload: payload ?? this.payload,
    payeeName: payeeName ?? this.payeeName,
    amountMode: amountMode ?? this.amountMode,
    amount: amount.present ? amount.value : this.amount,
    categoryId: categoryId ?? this.categoryId,
    walletId: walletId ?? this.walletId,
    repeat: repeat ?? this.repeat,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    remindOn: remindOn ?? this.remindOn,
    remindOffsets: remindOffsets ?? this.remindOffsets,
    remindMinutes: remindMinutes ?? this.remindMinutes,
    remindOverdue: remindOverdue ?? this.remindOverdue,
    lastPaidPeriod: lastPaidPeriod.present
        ? lastPaidPeriod.value
        : this.lastPaidPeriod,
    useCount: useCount ?? this.useCount,
    sortOrder: sortOrder.present ? sortOrder.value : this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedQrRow copyWithCompanion(SavedQrsCompanion data) {
    return SavedQrRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      payeeName: data.payeeName.present ? data.payeeName.value : this.payeeName,
      amountMode: data.amountMode.present
          ? data.amountMode.value
          : this.amountMode,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      remindOn: data.remindOn.present ? data.remindOn.value : this.remindOn,
      remindOffsets: data.remindOffsets.present
          ? data.remindOffsets.value
          : this.remindOffsets,
      remindMinutes: data.remindMinutes.present
          ? data.remindMinutes.value
          : this.remindMinutes,
      remindOverdue: data.remindOverdue.present
          ? data.remindOverdue.value
          : this.remindOverdue,
      lastPaidPeriod: data.lastPaidPeriod.present
          ? data.lastPaidPeriod.value
          : this.lastPaidPeriod,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedQrRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('payload: $payload, ')
          ..write('payeeName: $payeeName, ')
          ..write('amountMode: $amountMode, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('walletId: $walletId, ')
          ..write('repeat: $repeat, ')
          ..write('dueDay: $dueDay, ')
          ..write('dueDate: $dueDate, ')
          ..write('remindOn: $remindOn, ')
          ..write('remindOffsets: $remindOffsets, ')
          ..write('remindMinutes: $remindMinutes, ')
          ..write('remindOverdue: $remindOverdue, ')
          ..write('lastPaidPeriod: $lastPaidPeriod, ')
          ..write('useCount: $useCount, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    kind,
    name,
    description,
    iconKey,
    payload,
    payeeName,
    amountMode,
    amount,
    categoryId,
    walletId,
    repeat,
    dueDay,
    dueDate,
    remindOn,
    remindOffsets,
    remindMinutes,
    remindOverdue,
    lastPaidPeriod,
    useCount,
    sortOrder,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedQrRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.description == this.description &&
          other.iconKey == this.iconKey &&
          other.payload == this.payload &&
          other.payeeName == this.payeeName &&
          other.amountMode == this.amountMode &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.walletId == this.walletId &&
          other.repeat == this.repeat &&
          other.dueDay == this.dueDay &&
          other.dueDate == this.dueDate &&
          other.remindOn == this.remindOn &&
          other.remindOffsets == this.remindOffsets &&
          other.remindMinutes == this.remindMinutes &&
          other.remindOverdue == this.remindOverdue &&
          other.lastPaidPeriod == this.lastPaidPeriod &&
          other.useCount == this.useCount &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class SavedQrsCompanion extends UpdateCompanion<SavedQrRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> description;
  final Value<String> iconKey;
  final Value<String> payload;
  final Value<String> payeeName;
  final Value<String> amountMode;
  final Value<int?> amount;
  final Value<String> categoryId;
  final Value<String> walletId;
  final Value<String> repeat;
  final Value<int?> dueDay;
  final Value<DateTime?> dueDate;
  final Value<bool> remindOn;
  final Value<String> remindOffsets;
  final Value<int> remindMinutes;
  final Value<bool> remindOverdue;
  final Value<String?> lastPaidPeriod;
  final Value<int> useCount;
  final Value<int?> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SavedQrsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.payeeName = const Value.absent(),
    this.amountMode = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.repeat = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.remindOn = const Value.absent(),
    this.remindOffsets = const Value.absent(),
    this.remindMinutes = const Value.absent(),
    this.remindOverdue = const Value.absent(),
    this.lastPaidPeriod = const Value.absent(),
    this.useCount = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedQrsCompanion.insert({
    required String id,
    this.kind = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    required String iconKey,
    required String payload,
    this.payeeName = const Value.absent(),
    required String amountMode,
    this.amount = const Value.absent(),
    required String categoryId,
    required String walletId,
    required String repeat,
    this.dueDay = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.remindOn = const Value.absent(),
    this.remindOffsets = const Value.absent(),
    this.remindMinutes = const Value.absent(),
    this.remindOverdue = const Value.absent(),
    this.lastPaidPeriod = const Value.absent(),
    this.useCount = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey),
       payload = Value(payload),
       amountMode = Value(amountMode),
       categoryId = Value(categoryId),
       walletId = Value(walletId),
       repeat = Value(repeat),
       createdAt = Value(createdAt);
  static Insertable<SavedQrRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? iconKey,
    Expression<String>? payload,
    Expression<String>? payeeName,
    Expression<String>? amountMode,
    Expression<int>? amount,
    Expression<String>? categoryId,
    Expression<String>? walletId,
    Expression<String>? repeat,
    Expression<int>? dueDay,
    Expression<DateTime>? dueDate,
    Expression<bool>? remindOn,
    Expression<String>? remindOffsets,
    Expression<int>? remindMinutes,
    Expression<bool>? remindOverdue,
    Expression<String>? lastPaidPeriod,
    Expression<int>? useCount,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (iconKey != null) 'icon_key': iconKey,
      if (payload != null) 'payload': payload,
      if (payeeName != null) 'payee_name': payeeName,
      if (amountMode != null) 'amount_mode': amountMode,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (walletId != null) 'wallet_id': walletId,
      if (repeat != null) 'repeat': repeat,
      if (dueDay != null) 'due_day': dueDay,
      if (dueDate != null) 'due_date': dueDate,
      if (remindOn != null) 'remind_on': remindOn,
      if (remindOffsets != null) 'remind_offsets': remindOffsets,
      if (remindMinutes != null) 'remind_minutes': remindMinutes,
      if (remindOverdue != null) 'remind_overdue': remindOverdue,
      if (lastPaidPeriod != null) 'last_paid_period': lastPaidPeriod,
      if (useCount != null) 'use_count': useCount,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedQrsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String>? description,
    Value<String>? iconKey,
    Value<String>? payload,
    Value<String>? payeeName,
    Value<String>? amountMode,
    Value<int?>? amount,
    Value<String>? categoryId,
    Value<String>? walletId,
    Value<String>? repeat,
    Value<int?>? dueDay,
    Value<DateTime?>? dueDate,
    Value<bool>? remindOn,
    Value<String>? remindOffsets,
    Value<int>? remindMinutes,
    Value<bool>? remindOverdue,
    Value<String?>? lastPaidPeriod,
    Value<int>? useCount,
    Value<int?>? sortOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedQrsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      payload: payload ?? this.payload,
      payeeName: payeeName ?? this.payeeName,
      amountMode: amountMode ?? this.amountMode,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      repeat: repeat ?? this.repeat,
      dueDay: dueDay ?? this.dueDay,
      dueDate: dueDate ?? this.dueDate,
      remindOn: remindOn ?? this.remindOn,
      remindOffsets: remindOffsets ?? this.remindOffsets,
      remindMinutes: remindMinutes ?? this.remindMinutes,
      remindOverdue: remindOverdue ?? this.remindOverdue,
      lastPaidPeriod: lastPaidPeriod ?? this.lastPaidPeriod,
      useCount: useCount ?? this.useCount,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (payeeName.present) {
      map['payee_name'] = Variable<String>(payeeName.value);
    }
    if (amountMode.present) {
      map['amount_mode'] = Variable<String>(amountMode.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (remindOn.present) {
      map['remind_on'] = Variable<bool>(remindOn.value);
    }
    if (remindOffsets.present) {
      map['remind_offsets'] = Variable<String>(remindOffsets.value);
    }
    if (remindMinutes.present) {
      map['remind_minutes'] = Variable<int>(remindMinutes.value);
    }
    if (remindOverdue.present) {
      map['remind_overdue'] = Variable<bool>(remindOverdue.value);
    }
    if (lastPaidPeriod.present) {
      map['last_paid_period'] = Variable<String>(lastPaidPeriod.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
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
    return (StringBuffer('SavedQrsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('payload: $payload, ')
          ..write('payeeName: $payeeName, ')
          ..write('amountMode: $amountMode, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('walletId: $walletId, ')
          ..write('repeat: $repeat, ')
          ..write('dueDay: $dueDay, ')
          ..write('dueDate: $dueDate, ')
          ..write('remindOn: $remindOn, ')
          ..write('remindOffsets: $remindOffsets, ')
          ..write('remindMinutes: $remindMinutes, ')
          ..write('remindOverdue: $remindOverdue, ')
          ..write('lastPaidPeriod: $lastPaidPeriod, ')
          ..write('useCount: $useCount, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetSettingsRowsTable extends BudgetSettingsRows
    with TableInfo<$BudgetSettingsRowsTable, BudgetSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyAmountMeta = const VerificationMeta(
    'dailyAmount',
  );
  @override
  late final GeneratedColumn<int> dailyAmount = GeneratedColumn<int>(
    'daily_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notifyMeta = const VerificationMeta('notify');
  @override
  late final GeneratedColumn<bool> notify = GeneratedColumn<bool>(
    'notify',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alertAt50Meta = const VerificationMeta(
    'alertAt50',
  );
  @override
  late final GeneratedColumn<bool> alertAt50 = GeneratedColumn<bool>(
    'alert_at50',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alert_at50" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alertAt80Meta = const VerificationMeta(
    'alertAt80',
  );
  @override
  late final GeneratedColumn<bool> alertAt80 = GeneratedColumn<bool>(
    'alert_at80',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alert_at80" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alertOverMeta = const VerificationMeta(
    'alertOver',
  );
  @override
  late final GeneratedColumn<bool> alertOver = GeneratedColumn<bool>(
    'alert_over',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alert_over" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hideAmountsMeta = const VerificationMeta(
    'hideAmounts',
  );
  @override
  late final GeneratedColumn<bool> hideAmounts = GeneratedColumn<bool>(
    'hide_amounts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_amounts" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyAmount,
    notify,
    alertAt50,
    alertAt80,
    alertOver,
    hideAmounts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_amount')) {
      context.handle(
        _dailyAmountMeta,
        dailyAmount.isAcceptableOrUnknown(
          data['daily_amount']!,
          _dailyAmountMeta,
        ),
      );
    }
    if (data.containsKey('notify')) {
      context.handle(
        _notifyMeta,
        notify.isAcceptableOrUnknown(data['notify']!, _notifyMeta),
      );
    }
    if (data.containsKey('alert_at50')) {
      context.handle(
        _alertAt50Meta,
        alertAt50.isAcceptableOrUnknown(data['alert_at50']!, _alertAt50Meta),
      );
    }
    if (data.containsKey('alert_at80')) {
      context.handle(
        _alertAt80Meta,
        alertAt80.isAcceptableOrUnknown(data['alert_at80']!, _alertAt80Meta),
      );
    }
    if (data.containsKey('alert_over')) {
      context.handle(
        _alertOverMeta,
        alertOver.isAcceptableOrUnknown(data['alert_over']!, _alertOverMeta),
      );
    }
    if (data.containsKey('hide_amounts')) {
      context.handle(
        _hideAmountsMeta,
        hideAmounts.isAcceptableOrUnknown(
          data['hide_amounts']!,
          _hideAmountsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dailyAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_amount'],
      ),
      notify: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify'],
      )!,
      alertAt50: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alert_at50'],
      )!,
      alertAt80: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alert_at80'],
      )!,
      alertOver: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alert_over'],
      )!,
      hideAmounts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_amounts'],
      )!,
    );
  }

  @override
  $BudgetSettingsRowsTable createAlias(String alias) {
    return $BudgetSettingsRowsTable(attachedDatabase, alias);
  }
}

class BudgetSettingsRow extends DataClass
    implements Insertable<BudgetSettingsRow> {
  final int id;
  final int? dailyAmount;
  final bool notify;
  final bool alertAt50;
  final bool alertAt80;
  final bool alertOver;
  final bool hideAmounts;
  const BudgetSettingsRow({
    required this.id,
    this.dailyAmount,
    required this.notify,
    required this.alertAt50,
    required this.alertAt80,
    required this.alertOver,
    required this.hideAmounts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || dailyAmount != null) {
      map['daily_amount'] = Variable<int>(dailyAmount);
    }
    map['notify'] = Variable<bool>(notify);
    map['alert_at50'] = Variable<bool>(alertAt50);
    map['alert_at80'] = Variable<bool>(alertAt80);
    map['alert_over'] = Variable<bool>(alertOver);
    map['hide_amounts'] = Variable<bool>(hideAmounts);
    return map;
  }

  BudgetSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return BudgetSettingsRowsCompanion(
      id: Value(id),
      dailyAmount: dailyAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyAmount),
      notify: Value(notify),
      alertAt50: Value(alertAt50),
      alertAt80: Value(alertAt80),
      alertOver: Value(alertOver),
      hideAmounts: Value(hideAmounts),
    );
  }

  factory BudgetSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      dailyAmount: serializer.fromJson<int?>(json['dailyAmount']),
      notify: serializer.fromJson<bool>(json['notify']),
      alertAt50: serializer.fromJson<bool>(json['alertAt50']),
      alertAt80: serializer.fromJson<bool>(json['alertAt80']),
      alertOver: serializer.fromJson<bool>(json['alertOver']),
      hideAmounts: serializer.fromJson<bool>(json['hideAmounts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dailyAmount': serializer.toJson<int?>(dailyAmount),
      'notify': serializer.toJson<bool>(notify),
      'alertAt50': serializer.toJson<bool>(alertAt50),
      'alertAt80': serializer.toJson<bool>(alertAt80),
      'alertOver': serializer.toJson<bool>(alertOver),
      'hideAmounts': serializer.toJson<bool>(hideAmounts),
    };
  }

  BudgetSettingsRow copyWith({
    int? id,
    Value<int?> dailyAmount = const Value.absent(),
    bool? notify,
    bool? alertAt50,
    bool? alertAt80,
    bool? alertOver,
    bool? hideAmounts,
  }) => BudgetSettingsRow(
    id: id ?? this.id,
    dailyAmount: dailyAmount.present ? dailyAmount.value : this.dailyAmount,
    notify: notify ?? this.notify,
    alertAt50: alertAt50 ?? this.alertAt50,
    alertAt80: alertAt80 ?? this.alertAt80,
    alertOver: alertOver ?? this.alertOver,
    hideAmounts: hideAmounts ?? this.hideAmounts,
  );
  BudgetSettingsRow copyWithCompanion(BudgetSettingsRowsCompanion data) {
    return BudgetSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      dailyAmount: data.dailyAmount.present
          ? data.dailyAmount.value
          : this.dailyAmount,
      notify: data.notify.present ? data.notify.value : this.notify,
      alertAt50: data.alertAt50.present ? data.alertAt50.value : this.alertAt50,
      alertAt80: data.alertAt80.present ? data.alertAt80.value : this.alertAt80,
      alertOver: data.alertOver.present ? data.alertOver.value : this.alertOver,
      hideAmounts: data.hideAmounts.present
          ? data.hideAmounts.value
          : this.hideAmounts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetSettingsRow(')
          ..write('id: $id, ')
          ..write('dailyAmount: $dailyAmount, ')
          ..write('notify: $notify, ')
          ..write('alertAt50: $alertAt50, ')
          ..write('alertAt80: $alertAt80, ')
          ..write('alertOver: $alertOver, ')
          ..write('hideAmounts: $hideAmounts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyAmount,
    notify,
    alertAt50,
    alertAt80,
    alertOver,
    hideAmounts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetSettingsRow &&
          other.id == this.id &&
          other.dailyAmount == this.dailyAmount &&
          other.notify == this.notify &&
          other.alertAt50 == this.alertAt50 &&
          other.alertAt80 == this.alertAt80 &&
          other.alertOver == this.alertOver &&
          other.hideAmounts == this.hideAmounts);
}

class BudgetSettingsRowsCompanion extends UpdateCompanion<BudgetSettingsRow> {
  final Value<int> id;
  final Value<int?> dailyAmount;
  final Value<bool> notify;
  final Value<bool> alertAt50;
  final Value<bool> alertAt80;
  final Value<bool> alertOver;
  final Value<bool> hideAmounts;
  const BudgetSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.dailyAmount = const Value.absent(),
    this.notify = const Value.absent(),
    this.alertAt50 = const Value.absent(),
    this.alertAt80 = const Value.absent(),
    this.alertOver = const Value.absent(),
    this.hideAmounts = const Value.absent(),
  });
  BudgetSettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    this.dailyAmount = const Value.absent(),
    this.notify = const Value.absent(),
    this.alertAt50 = const Value.absent(),
    this.alertAt80 = const Value.absent(),
    this.alertOver = const Value.absent(),
    this.hideAmounts = const Value.absent(),
  });
  static Insertable<BudgetSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? dailyAmount,
    Expression<bool>? notify,
    Expression<bool>? alertAt50,
    Expression<bool>? alertAt80,
    Expression<bool>? alertOver,
    Expression<bool>? hideAmounts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyAmount != null) 'daily_amount': dailyAmount,
      if (notify != null) 'notify': notify,
      if (alertAt50 != null) 'alert_at50': alertAt50,
      if (alertAt80 != null) 'alert_at80': alertAt80,
      if (alertOver != null) 'alert_over': alertOver,
      if (hideAmounts != null) 'hide_amounts': hideAmounts,
    });
  }

  BudgetSettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<int?>? dailyAmount,
    Value<bool>? notify,
    Value<bool>? alertAt50,
    Value<bool>? alertAt80,
    Value<bool>? alertOver,
    Value<bool>? hideAmounts,
  }) {
    return BudgetSettingsRowsCompanion(
      id: id ?? this.id,
      dailyAmount: dailyAmount ?? this.dailyAmount,
      notify: notify ?? this.notify,
      alertAt50: alertAt50 ?? this.alertAt50,
      alertAt80: alertAt80 ?? this.alertAt80,
      alertOver: alertOver ?? this.alertOver,
      hideAmounts: hideAmounts ?? this.hideAmounts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dailyAmount.present) {
      map['daily_amount'] = Variable<int>(dailyAmount.value);
    }
    if (notify.present) {
      map['notify'] = Variable<bool>(notify.value);
    }
    if (alertAt50.present) {
      map['alert_at50'] = Variable<bool>(alertAt50.value);
    }
    if (alertAt80.present) {
      map['alert_at80'] = Variable<bool>(alertAt80.value);
    }
    if (alertOver.present) {
      map['alert_over'] = Variable<bool>(alertOver.value);
    }
    if (hideAmounts.present) {
      map['hide_amounts'] = Variable<bool>(hideAmounts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('dailyAmount: $dailyAmount, ')
          ..write('notify: $notify, ')
          ..write('alertAt50: $alertAt50, ')
          ..write('alertAt80: $alertAt80, ')
          ..write('alertOver: $alertOver, ')
          ..write('hideAmounts: $hideAmounts')
          ..write(')'))
        .toString();
  }
}

class $BudgetExcludedCategoriesTable extends BudgetExcludedCategories
    with TableInfo<$BudgetExcludedCategoriesTable, BudgetExcludedCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetExcludedCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_excluded_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetExcludedCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryId};
  @override
  BudgetExcludedCategoryRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetExcludedCategoryRow(
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $BudgetExcludedCategoriesTable createAlias(String alias) {
    return $BudgetExcludedCategoriesTable(attachedDatabase, alias);
  }
}

class BudgetExcludedCategoryRow extends DataClass
    implements Insertable<BudgetExcludedCategoryRow> {
  final String categoryId;
  const BudgetExcludedCategoryRow({required this.categoryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_id'] = Variable<String>(categoryId);
    return map;
  }

  BudgetExcludedCategoriesCompanion toCompanion(bool nullToAbsent) {
    return BudgetExcludedCategoriesCompanion(categoryId: Value(categoryId));
  }

  factory BudgetExcludedCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetExcludedCategoryRow(
      categoryId: serializer.fromJson<String>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryId': serializer.toJson<String>(categoryId),
    };
  }

  BudgetExcludedCategoryRow copyWith({String? categoryId}) =>
      BudgetExcludedCategoryRow(categoryId: categoryId ?? this.categoryId);
  BudgetExcludedCategoryRow copyWithCompanion(
    BudgetExcludedCategoriesCompanion data,
  ) {
    return BudgetExcludedCategoryRow(
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetExcludedCategoryRow(')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => categoryId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetExcludedCategoryRow &&
          other.categoryId == this.categoryId);
}

class BudgetExcludedCategoriesCompanion
    extends UpdateCompanion<BudgetExcludedCategoryRow> {
  final Value<String> categoryId;
  final Value<int> rowid;
  const BudgetExcludedCategoriesCompanion({
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetExcludedCategoriesCompanion.insert({
    required String categoryId,
    this.rowid = const Value.absent(),
  }) : categoryId = Value(categoryId);
  static Insertable<BudgetExcludedCategoryRow> custom({
    Expression<String>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetExcludedCategoriesCompanion copyWith({
    Value<String>? categoryId,
    Value<int>? rowid,
  }) {
    return BudgetExcludedCategoriesCompanion(
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetExcludedCategoriesCompanion(')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetAlertsTable extends BudgetAlerts
    with TableInfo<$BudgetAlertsTable, BudgetAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<String> dayKey = GeneratedColumn<String>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thresholdMeta = const VerificationMeta(
    'threshold',
  );
  @override
  late final GeneratedColumn<int> threshold = GeneratedColumn<int>(
    'threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dayKey, threshold];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetAlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('threshold')) {
      context.handle(
        _thresholdMeta,
        threshold.isAcceptableOrUnknown(data['threshold']!, _thresholdMeta),
      );
    } else if (isInserting) {
      context.missing(_thresholdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dayKey, threshold};
  @override
  BudgetAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetAlertRow(
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_key'],
      )!,
      threshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}threshold'],
      )!,
    );
  }

  @override
  $BudgetAlertsTable createAlias(String alias) {
    return $BudgetAlertsTable(attachedDatabase, alias);
  }
}

class BudgetAlertRow extends DataClass implements Insertable<BudgetAlertRow> {
  final String dayKey;
  final int threshold;
  const BudgetAlertRow({required this.dayKey, required this.threshold});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day_key'] = Variable<String>(dayKey);
    map['threshold'] = Variable<int>(threshold);
    return map;
  }

  BudgetAlertsCompanion toCompanion(bool nullToAbsent) {
    return BudgetAlertsCompanion(
      dayKey: Value(dayKey),
      threshold: Value(threshold),
    );
  }

  factory BudgetAlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetAlertRow(
      dayKey: serializer.fromJson<String>(json['dayKey']),
      threshold: serializer.fromJson<int>(json['threshold']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dayKey': serializer.toJson<String>(dayKey),
      'threshold': serializer.toJson<int>(threshold),
    };
  }

  BudgetAlertRow copyWith({String? dayKey, int? threshold}) => BudgetAlertRow(
    dayKey: dayKey ?? this.dayKey,
    threshold: threshold ?? this.threshold,
  );
  BudgetAlertRow copyWithCompanion(BudgetAlertsCompanion data) {
    return BudgetAlertRow(
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      threshold: data.threshold.present ? data.threshold.value : this.threshold,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetAlertRow(')
          ..write('dayKey: $dayKey, ')
          ..write('threshold: $threshold')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dayKey, threshold);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetAlertRow &&
          other.dayKey == this.dayKey &&
          other.threshold == this.threshold);
}

class BudgetAlertsCompanion extends UpdateCompanion<BudgetAlertRow> {
  final Value<String> dayKey;
  final Value<int> threshold;
  final Value<int> rowid;
  const BudgetAlertsCompanion({
    this.dayKey = const Value.absent(),
    this.threshold = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetAlertsCompanion.insert({
    required String dayKey,
    required int threshold,
    this.rowid = const Value.absent(),
  }) : dayKey = Value(dayKey),
       threshold = Value(threshold);
  static Insertable<BudgetAlertRow> custom({
    Expression<String>? dayKey,
    Expression<int>? threshold,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dayKey != null) 'day_key': dayKey,
      if (threshold != null) 'threshold': threshold,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetAlertsCompanion copyWith({
    Value<String>? dayKey,
    Value<int>? threshold,
    Value<int>? rowid,
  }) {
    return BudgetAlertsCompanion(
      dayKey: dayKey ?? this.dayKey,
      threshold: threshold ?? this.threshold,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dayKey.present) {
      map['day_key'] = Variable<String>(dayKey.value);
    }
    if (threshold.present) {
      map['threshold'] = Variable<int>(threshold.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetAlertsCompanion(')
          ..write('dayKey: $dayKey, ')
          ..write('threshold: $threshold, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantCategoriesTable extends MerchantCategories
    with TableInfo<$MerchantCategoriesTable, MerchantCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _merchantKeyMeta = const VerificationMeta(
    'merchantKey',
  );
  @override
  late final GeneratedColumn<String> merchantKey = GeneratedColumn<String>(
    'merchant_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    merchantKey,
    categoryId,
    displayName,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('merchant_key')) {
      context.handle(
        _merchantKeyMeta,
        merchantKey.isAcceptableOrUnknown(
          data['merchant_key']!,
          _merchantKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_merchantKeyMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {merchantKey};
  @override
  MerchantCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantCategoryRow(
      merchantKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_key'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MerchantCategoriesTable createAlias(String alias) {
    return $MerchantCategoriesTable(attachedDatabase, alias);
  }
}

class MerchantCategoryRow extends DataClass
    implements Insertable<MerchantCategoryRow> {
  final String merchantKey;
  final String categoryId;
  final String displayName;
  final DateTime updatedAt;
  const MerchantCategoryRow({
    required this.merchantKey,
    required this.categoryId,
    required this.displayName,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['merchant_key'] = Variable<String>(merchantKey);
    map['category_id'] = Variable<String>(categoryId);
    map['display_name'] = Variable<String>(displayName);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MerchantCategoriesCompanion toCompanion(bool nullToAbsent) {
    return MerchantCategoriesCompanion(
      merchantKey: Value(merchantKey),
      categoryId: Value(categoryId),
      displayName: Value(displayName),
      updatedAt: Value(updatedAt),
    );
  }

  factory MerchantCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantCategoryRow(
      merchantKey: serializer.fromJson<String>(json['merchantKey']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'merchantKey': serializer.toJson<String>(merchantKey),
      'categoryId': serializer.toJson<String>(categoryId),
      'displayName': serializer.toJson<String>(displayName),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MerchantCategoryRow copyWith({
    String? merchantKey,
    String? categoryId,
    String? displayName,
    DateTime? updatedAt,
  }) => MerchantCategoryRow(
    merchantKey: merchantKey ?? this.merchantKey,
    categoryId: categoryId ?? this.categoryId,
    displayName: displayName ?? this.displayName,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MerchantCategoryRow copyWithCompanion(MerchantCategoriesCompanion data) {
    return MerchantCategoryRow(
      merchantKey: data.merchantKey.present
          ? data.merchantKey.value
          : this.merchantKey,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategoryRow(')
          ..write('merchantKey: $merchantKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(merchantKey, categoryId, displayName, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantCategoryRow &&
          other.merchantKey == this.merchantKey &&
          other.categoryId == this.categoryId &&
          other.displayName == this.displayName &&
          other.updatedAt == this.updatedAt);
}

class MerchantCategoriesCompanion extends UpdateCompanion<MerchantCategoryRow> {
  final Value<String> merchantKey;
  final Value<String> categoryId;
  final Value<String> displayName;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MerchantCategoriesCompanion({
    this.merchantKey = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantCategoriesCompanion.insert({
    required String merchantKey,
    required String categoryId,
    this.displayName = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : merchantKey = Value(merchantKey),
       categoryId = Value(categoryId),
       updatedAt = Value(updatedAt);
  static Insertable<MerchantCategoryRow> custom({
    Expression<String>? merchantKey,
    Expression<String>? categoryId,
    Expression<String>? displayName,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (merchantKey != null) 'merchant_key': merchantKey,
      if (categoryId != null) 'category_id': categoryId,
      if (displayName != null) 'display_name': displayName,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantCategoriesCompanion copyWith({
    Value<String>? merchantKey,
    Value<String>? categoryId,
    Value<String>? displayName,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MerchantCategoriesCompanion(
      merchantKey: merchantKey ?? this.merchantKey,
      categoryId: categoryId ?? this.categoryId,
      displayName: displayName ?? this.displayName,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (merchantKey.present) {
      map['merchant_key'] = Variable<String>(merchantKey.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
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
    return (StringBuffer('MerchantCategoriesCompanion(')
          ..write('merchantKey: $merchantKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptsTable extends Receipts
    with TableInfo<$ReceiptsTable, ReceiptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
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
  List<GeneratedColumn> get $columns => [
    id,
    transactionId,
    amount,
    occurredAt,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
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
  ReceiptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReceiptsTable createAlias(String alias) {
    return $ReceiptsTable(attachedDatabase, alias);
  }
}

class ReceiptRow extends DataClass implements Insertable<ReceiptRow> {
  final String id;
  final String transactionId;
  final int amount;
  final DateTime? occurredAt;

  /// `photo` for now; `share` once the Share Extension lands.
  final String source;
  final DateTime createdAt;
  const ReceiptRow({
    required this.id,
    required this.transactionId,
    required this.amount,
    this.occurredAt,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || occurredAt != null) {
      map['occurred_at'] = Variable<DateTime>(occurredAt);
    }
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      amount: Value(amount),
      occurredAt: occurredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(occurredAt),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory ReceiptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptRow(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      amount: serializer.fromJson<int>(json['amount']),
      occurredAt: serializer.fromJson<DateTime?>(json['occurredAt']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'amount': serializer.toJson<int>(amount),
      'occurredAt': serializer.toJson<DateTime?>(occurredAt),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReceiptRow copyWith({
    String? id,
    String? transactionId,
    int? amount,
    Value<DateTime?> occurredAt = const Value.absent(),
    String? source,
    DateTime? createdAt,
  }) => ReceiptRow(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    amount: amount ?? this.amount,
    occurredAt: occurredAt.present ? occurredAt.value : this.occurredAt,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  ReceiptRow copyWithCompanion(ReceiptsCompanion data) {
    return ReceiptRow(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      amount: data.amount.present ? data.amount.value : this.amount,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptRow(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('amount: $amount, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, transactionId, amount, occurredAt, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptRow &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.amount == this.amount &&
          other.occurredAt == this.occurredAt &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class ReceiptsCompanion extends UpdateCompanion<ReceiptRow> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<int> amount;
  final Value<DateTime?> occurredAt;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReceiptsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.amount = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    required String id,
    required String transactionId,
    required int amount,
    this.occurredAt = const Value.absent(),
    required String source,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       transactionId = Value(transactionId),
       amount = Value(amount),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<ReceiptRow> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<int>? amount,
    Expression<DateTime>? occurredAt,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (amount != null) 'amount': amount,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptsCompanion copyWith({
    Value<String>? id,
    Value<String>? transactionId,
    Value<int>? amount,
    Value<DateTime?>? occurredAt,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReceiptsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      amount: amount ?? this.amount,
      occurredAt: occurredAt ?? this.occurredAt,
      source: source ?? this.source,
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
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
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
    return (StringBuffer('ReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('amount: $amount, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxEntriesTable extends InboxEntries
    with TableInfo<$InboxEntriesTable, InboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noticeIdMeta = const VerificationMeta(
    'noticeId',
  );
  @override
  late final GeneratedColumn<int> noticeId = GeneratedColumn<int>(
    'notice_id',
    aliasedName,
    true,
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _fireAtMeta = const VerificationMeta('fireAt');
  @override
  late final GeneratedColumn<DateTime> fireAt = GeneratedColumn<DateTime>(
    'fire_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noticeId,
    title,
    body,
    payload,
    amount,
    flow,
    fireAt,
    readAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('notice_id')) {
      context.handle(
        _noticeIdMeta,
        noticeId.isAcceptableOrUnknown(data['notice_id']!, _noticeIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    }
    if (data.containsKey('fire_at')) {
      context.handle(
        _fireAtMeta,
        fireAt.isAcceptableOrUnknown(data['fire_at']!, _fireAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fireAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noticeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notice_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      fireAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fire_at'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
    );
  }

  @override
  $InboxEntriesTable createAlias(String alias) {
    return $InboxEntriesTable(attachedDatabase, alias);
  }
}

class InboxRow extends DataClass implements Insertable<InboxRow> {
  final String id;

  /// The OS notice id it came from, so a replan drops the ones not yet due; null for an in-app event.
  final int? noticeId;
  final String title;
  final String body;

  /// Where a tap leads, as `NoticePayload` writes it.
  final String payload;

  /// The money the notice is about; null when it carries none.
  final int? amount;

  /// `none`, `out` or `income`: the colour the amount is shown in.
  final String flow;
  final DateTime fireAt;

  /// Null until the user has seen it.
  final DateTime? readAt;
  const InboxRow({
    required this.id,
    this.noticeId,
    required this.title,
    required this.body,
    required this.payload,
    this.amount,
    required this.flow,
    required this.fireAt,
    this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || noticeId != null) {
      map['notice_id'] = Variable<int>(noticeId);
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    map['flow'] = Variable<String>(flow);
    map['fire_at'] = Variable<DateTime>(fireAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    return map;
  }

  InboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return InboxEntriesCompanion(
      id: Value(id),
      noticeId: noticeId == null && nullToAbsent
          ? const Value.absent()
          : Value(noticeId),
      title: Value(title),
      body: Value(body),
      payload: Value(payload),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      flow: Value(flow),
      fireAt: Value(fireAt),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
    );
  }

  factory InboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxRow(
      id: serializer.fromJson<String>(json['id']),
      noticeId: serializer.fromJson<int?>(json['noticeId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      payload: serializer.fromJson<String>(json['payload']),
      amount: serializer.fromJson<int?>(json['amount']),
      flow: serializer.fromJson<String>(json['flow']),
      fireAt: serializer.fromJson<DateTime>(json['fireAt']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noticeId': serializer.toJson<int?>(noticeId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'payload': serializer.toJson<String>(payload),
      'amount': serializer.toJson<int?>(amount),
      'flow': serializer.toJson<String>(flow),
      'fireAt': serializer.toJson<DateTime>(fireAt),
      'readAt': serializer.toJson<DateTime?>(readAt),
    };
  }

  InboxRow copyWith({
    String? id,
    Value<int?> noticeId = const Value.absent(),
    String? title,
    String? body,
    String? payload,
    Value<int?> amount = const Value.absent(),
    String? flow,
    DateTime? fireAt,
    Value<DateTime?> readAt = const Value.absent(),
  }) => InboxRow(
    id: id ?? this.id,
    noticeId: noticeId.present ? noticeId.value : this.noticeId,
    title: title ?? this.title,
    body: body ?? this.body,
    payload: payload ?? this.payload,
    amount: amount.present ? amount.value : this.amount,
    flow: flow ?? this.flow,
    fireAt: fireAt ?? this.fireAt,
    readAt: readAt.present ? readAt.value : this.readAt,
  );
  InboxRow copyWithCompanion(InboxEntriesCompanion data) {
    return InboxRow(
      id: data.id.present ? data.id.value : this.id,
      noticeId: data.noticeId.present ? data.noticeId.value : this.noticeId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      payload: data.payload.present ? data.payload.value : this.payload,
      amount: data.amount.present ? data.amount.value : this.amount,
      flow: data.flow.present ? data.flow.value : this.flow,
      fireAt: data.fireAt.present ? data.fireAt.value : this.fireAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxRow(')
          ..write('id: $id, ')
          ..write('noticeId: $noticeId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('payload: $payload, ')
          ..write('amount: $amount, ')
          ..write('flow: $flow, ')
          ..write('fireAt: $fireAt, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noticeId,
    title,
    body,
    payload,
    amount,
    flow,
    fireAt,
    readAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxRow &&
          other.id == this.id &&
          other.noticeId == this.noticeId &&
          other.title == this.title &&
          other.body == this.body &&
          other.payload == this.payload &&
          other.amount == this.amount &&
          other.flow == this.flow &&
          other.fireAt == this.fireAt &&
          other.readAt == this.readAt);
}

class InboxEntriesCompanion extends UpdateCompanion<InboxRow> {
  final Value<String> id;
  final Value<int?> noticeId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> payload;
  final Value<int?> amount;
  final Value<String> flow;
  final Value<DateTime> fireAt;
  final Value<DateTime?> readAt;
  final Value<int> rowid;
  const InboxEntriesCompanion({
    this.id = const Value.absent(),
    this.noticeId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.payload = const Value.absent(),
    this.amount = const Value.absent(),
    this.flow = const Value.absent(),
    this.fireAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxEntriesCompanion.insert({
    required String id,
    this.noticeId = const Value.absent(),
    required String title,
    required String body,
    required String payload,
    this.amount = const Value.absent(),
    this.flow = const Value.absent(),
    required DateTime fireAt,
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body),
       payload = Value(payload),
       fireAt = Value(fireAt);
  static Insertable<InboxRow> custom({
    Expression<String>? id,
    Expression<int>? noticeId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? payload,
    Expression<int>? amount,
    Expression<String>? flow,
    Expression<DateTime>? fireAt,
    Expression<DateTime>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noticeId != null) 'notice_id': noticeId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (payload != null) 'payload': payload,
      if (amount != null) 'amount': amount,
      if (flow != null) 'flow': flow,
      if (fireAt != null) 'fire_at': fireAt,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxEntriesCompanion copyWith({
    Value<String>? id,
    Value<int?>? noticeId,
    Value<String>? title,
    Value<String>? body,
    Value<String>? payload,
    Value<int?>? amount,
    Value<String>? flow,
    Value<DateTime>? fireAt,
    Value<DateTime?>? readAt,
    Value<int>? rowid,
  }) {
    return InboxEntriesCompanion(
      id: id ?? this.id,
      noticeId: noticeId ?? this.noticeId,
      title: title ?? this.title,
      body: body ?? this.body,
      payload: payload ?? this.payload,
      amount: amount ?? this.amount,
      flow: flow ?? this.flow,
      fireAt: fireAt ?? this.fireAt,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noticeId.present) {
      map['notice_id'] = Variable<int>(noticeId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (fireAt.present) {
      map['fire_at'] = Variable<DateTime>(fireAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('noticeId: $noticeId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('payload: $payload, ')
          ..write('amount: $amount, ')
          ..write('flow: $flow, ')
          ..write('fireAt: $fireAt, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuickNoteMessagesTable extends QuickNoteMessages
    with TableInfo<$QuickNoteMessagesTable, QuickNoteMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuickNoteMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardsMeta = const VerificationMeta('cards');
  @override
  late final GeneratedColumn<String> cards = GeneratedColumn<String>(
    'cards',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, message, sentAt, cards];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quick_note_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuickNoteMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sentAtMeta);
    }
    if (data.containsKey('cards')) {
      context.handle(
        _cardsMeta,
        cards.isAcceptableOrUnknown(data['cards']!, _cardsMeta),
      );
    } else if (isInserting) {
      context.missing(_cardsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuickNoteMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuickNoteMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      )!,
      cards: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cards'],
      )!,
    );
  }

  @override
  $QuickNoteMessagesTable createAlias(String alias) {
    return $QuickNoteMessagesTable(attachedDatabase, alias);
  }
}

class QuickNoteMessageRow extends DataClass
    implements Insertable<QuickNoteMessageRow> {
  final String id;
  final String message;
  final DateTime sentAt;

  /// The cards as JSON (`NoteMessageCodec`); read and written whole, never queried into.
  final String cards;
  const QuickNoteMessageRow({
    required this.id,
    required this.message,
    required this.sentAt,
    required this.cards,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message'] = Variable<String>(message);
    map['sent_at'] = Variable<DateTime>(sentAt);
    map['cards'] = Variable<String>(cards);
    return map;
  }

  QuickNoteMessagesCompanion toCompanion(bool nullToAbsent) {
    return QuickNoteMessagesCompanion(
      id: Value(id),
      message: Value(message),
      sentAt: Value(sentAt),
      cards: Value(cards),
    );
  }

  factory QuickNoteMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuickNoteMessageRow(
      id: serializer.fromJson<String>(json['id']),
      message: serializer.fromJson<String>(json['message']),
      sentAt: serializer.fromJson<DateTime>(json['sentAt']),
      cards: serializer.fromJson<String>(json['cards']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'message': serializer.toJson<String>(message),
      'sentAt': serializer.toJson<DateTime>(sentAt),
      'cards': serializer.toJson<String>(cards),
    };
  }

  QuickNoteMessageRow copyWith({
    String? id,
    String? message,
    DateTime? sentAt,
    String? cards,
  }) => QuickNoteMessageRow(
    id: id ?? this.id,
    message: message ?? this.message,
    sentAt: sentAt ?? this.sentAt,
    cards: cards ?? this.cards,
  );
  QuickNoteMessageRow copyWithCompanion(QuickNoteMessagesCompanion data) {
    return QuickNoteMessageRow(
      id: data.id.present ? data.id.value : this.id,
      message: data.message.present ? data.message.value : this.message,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      cards: data.cards.present ? data.cards.value : this.cards,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuickNoteMessageRow(')
          ..write('id: $id, ')
          ..write('message: $message, ')
          ..write('sentAt: $sentAt, ')
          ..write('cards: $cards')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, message, sentAt, cards);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuickNoteMessageRow &&
          other.id == this.id &&
          other.message == this.message &&
          other.sentAt == this.sentAt &&
          other.cards == this.cards);
}

class QuickNoteMessagesCompanion extends UpdateCompanion<QuickNoteMessageRow> {
  final Value<String> id;
  final Value<String> message;
  final Value<DateTime> sentAt;
  final Value<String> cards;
  final Value<int> rowid;
  const QuickNoteMessagesCompanion({
    this.id = const Value.absent(),
    this.message = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.cards = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuickNoteMessagesCompanion.insert({
    required String id,
    required String message,
    required DateTime sentAt,
    required String cards,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       message = Value(message),
       sentAt = Value(sentAt),
       cards = Value(cards);
  static Insertable<QuickNoteMessageRow> custom({
    Expression<String>? id,
    Expression<String>? message,
    Expression<DateTime>? sentAt,
    Expression<String>? cards,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (message != null) 'message': message,
      if (sentAt != null) 'sent_at': sentAt,
      if (cards != null) 'cards': cards,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuickNoteMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? message,
    Value<DateTime>? sentAt,
    Value<String>? cards,
    Value<int>? rowid,
  }) {
    return QuickNoteMessagesCompanion(
      id: id ?? this.id,
      message: message ?? this.message,
      sentAt: sentAt ?? this.sentAt,
      cards: cards ?? this.cards,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (cards.present) {
      map['cards'] = Variable<String>(cards.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuickNoteMessagesCompanion(')
          ..write('id: $id, ')
          ..write('message: $message, ')
          ..write('sentAt: $sentAt, ')
          ..write('cards: $cards, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoryTemplatesTable categoryTemplates =
      $CategoryTemplatesTable(this);
  late final $MonthCategoriesTable monthCategories = $MonthCategoriesTable(
    this,
  );
  late final $MonthsTable months = $MonthsTable(this);
  late final $LedgerTransactionsTable ledgerTransactions =
      $LedgerTransactionsTable(this);
  late final $WalletsTable wallets = $WalletsTable(this);
  late final $SavedQrsTable savedQrs = $SavedQrsTable(this);
  late final $BudgetSettingsRowsTable budgetSettingsRows =
      $BudgetSettingsRowsTable(this);
  late final $BudgetExcludedCategoriesTable budgetExcludedCategories =
      $BudgetExcludedCategoriesTable(this);
  late final $BudgetAlertsTable budgetAlerts = $BudgetAlertsTable(this);
  late final $MerchantCategoriesTable merchantCategories =
      $MerchantCategoriesTable(this);
  late final $ReceiptsTable receipts = $ReceiptsTable(this);
  late final $InboxEntriesTable inboxEntries = $InboxEntriesTable(this);
  late final $QuickNoteMessagesTable quickNoteMessages =
      $QuickNoteMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categoryTemplates,
    monthCategories,
    months,
    ledgerTransactions,
    wallets,
    savedQrs,
    budgetSettingsRows,
    budgetExcludedCategories,
    budgetAlerts,
    merchantCategories,
    receipts,
    inboxEntries,
    quickNoteMessages,
  ];
}

typedef $$CategoryTemplatesTableCreateCompanionBuilder =
    CategoryTemplatesCompanion Function({
      required String id,
      required String name,
      required String iconKey,
      required String kind,
      required String role,
      required int sortOrder,
      required bool inDailyBudget,
      Value<bool> hidden,
      Value<bool> secondary,
      Value<int?> tone,
      Value<int> rowid,
    });
typedef $$CategoryTemplatesTableUpdateCompanionBuilder =
    CategoryTemplatesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconKey,
      Value<String> kind,
      Value<String> role,
      Value<int> sortOrder,
      Value<bool> inDailyBudget,
      Value<bool> hidden,
      Value<bool> secondary,
      Value<int?> tone,
      Value<int> rowid,
    });

class $$CategoryTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryTemplatesTable> {
  $$CategoryTemplatesTableFilterComposer({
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

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get secondary => $composableBuilder(
    column: $table.secondary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryTemplatesTable> {
  $$CategoryTemplatesTableOrderingComposer({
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

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get secondary => $composableBuilder(
    column: $table.secondary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryTemplatesTable> {
  $$CategoryTemplatesTableAnnotationComposer({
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

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get secondary =>
      $composableBuilder(column: $table.secondary, builder: (column) => column);

  GeneratedColumn<int> get tone =>
      $composableBuilder(column: $table.tone, builder: (column) => column);
}

class $$CategoryTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryTemplatesTable,
          CategoryTemplateRow,
          $$CategoryTemplatesTableFilterComposer,
          $$CategoryTemplatesTableOrderingComposer,
          $$CategoryTemplatesTableAnnotationComposer,
          $$CategoryTemplatesTableCreateCompanionBuilder,
          $$CategoryTemplatesTableUpdateCompanionBuilder,
          (
            CategoryTemplateRow,
            BaseReferences<
              _$AppDatabase,
              $CategoryTemplatesTable,
              CategoryTemplateRow
            >,
          ),
          CategoryTemplateRow,
          PrefetchHooks Function()
        > {
  $$CategoryTemplatesTableTableManager(
    _$AppDatabase db,
    $CategoryTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> inDailyBudget = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<bool> secondary = const Value.absent(),
                Value<int?> tone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryTemplatesCompanion(
                id: id,
                name: name,
                iconKey: iconKey,
                kind: kind,
                role: role,
                sortOrder: sortOrder,
                inDailyBudget: inDailyBudget,
                hidden: hidden,
                secondary: secondary,
                tone: tone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconKey,
                required String kind,
                required String role,
                required int sortOrder,
                required bool inDailyBudget,
                Value<bool> hidden = const Value.absent(),
                Value<bool> secondary = const Value.absent(),
                Value<int?> tone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryTemplatesCompanion.insert(
                id: id,
                name: name,
                iconKey: iconKey,
                kind: kind,
                role: role,
                sortOrder: sortOrder,
                inDailyBudget: inDailyBudget,
                hidden: hidden,
                secondary: secondary,
                tone: tone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryTemplatesTable, CategoryTemplateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoryTemplatesTable,
                    CategoryTemplateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryTemplatesTable,
      CategoryTemplateRow,
      $$CategoryTemplatesTableFilterComposer,
      $$CategoryTemplatesTableOrderingComposer,
      $$CategoryTemplatesTableAnnotationComposer,
      $$CategoryTemplatesTableCreateCompanionBuilder,
      $$CategoryTemplatesTableUpdateCompanionBuilder,
      (
        CategoryTemplateRow,
        BaseReferences<
          _$AppDatabase,
          $CategoryTemplatesTable,
          CategoryTemplateRow
        >,
      ),
      CategoryTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$MonthCategoriesTableCreateCompanionBuilder =
    MonthCategoriesCompanion Function({
      required String monthKey,
      required String id,
      required String name,
      required String iconKey,
      required String kind,
      required String role,
      required int sortOrder,
      required bool inDailyBudget,
      Value<bool> hidden,
      Value<bool> secondary,
      Value<int?> tone,
      Value<int> rowid,
    });
typedef $$MonthCategoriesTableUpdateCompanionBuilder =
    MonthCategoriesCompanion Function({
      Value<String> monthKey,
      Value<String> id,
      Value<String> name,
      Value<String> iconKey,
      Value<String> kind,
      Value<String> role,
      Value<int> sortOrder,
      Value<bool> inDailyBudget,
      Value<bool> hidden,
      Value<bool> secondary,
      Value<int?> tone,
      Value<int> rowid,
    });

class $$MonthCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTable> {
  $$MonthCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get secondary => $composableBuilder(
    column: $table.secondary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTable> {
  $$MonthCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get secondary => $composableBuilder(
    column: $table.secondary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTable> {
  $$MonthCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get inDailyBudget => $composableBuilder(
    column: $table.inDailyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get secondary =>
      $composableBuilder(column: $table.secondary, builder: (column) => column);

  GeneratedColumn<int> get tone =>
      $composableBuilder(column: $table.tone, builder: (column) => column);
}

class $$MonthCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthCategoriesTable,
          MonthCategoryRow,
          $$MonthCategoriesTableFilterComposer,
          $$MonthCategoriesTableOrderingComposer,
          $$MonthCategoriesTableAnnotationComposer,
          $$MonthCategoriesTableCreateCompanionBuilder,
          $$MonthCategoriesTableUpdateCompanionBuilder,
          (
            MonthCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $MonthCategoriesTable,
              MonthCategoryRow
            >,
          ),
          MonthCategoryRow,
          PrefetchHooks Function()
        > {
  $$MonthCategoriesTableTableManager(
    _$AppDatabase db,
    $MonthCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> monthKey = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> inDailyBudget = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<bool> secondary = const Value.absent(),
                Value<int?> tone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthCategoriesCompanion(
                monthKey: monthKey,
                id: id,
                name: name,
                iconKey: iconKey,
                kind: kind,
                role: role,
                sortOrder: sortOrder,
                inDailyBudget: inDailyBudget,
                hidden: hidden,
                secondary: secondary,
                tone: tone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String monthKey,
                required String id,
                required String name,
                required String iconKey,
                required String kind,
                required String role,
                required int sortOrder,
                required bool inDailyBudget,
                Value<bool> hidden = const Value.absent(),
                Value<bool> secondary = const Value.absent(),
                Value<int?> tone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthCategoriesCompanion.insert(
                monthKey: monthKey,
                id: id,
                name: name,
                iconKey: iconKey,
                kind: kind,
                role: role,
                sortOrder: sortOrder,
                inDailyBudget: inDailyBudget,
                hidden: hidden,
                secondary: secondary,
                tone: tone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthCategoriesTable, MonthCategoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MonthCategoriesTable,
                    MonthCategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthCategoriesTable,
      MonthCategoryRow,
      $$MonthCategoriesTableFilterComposer,
      $$MonthCategoriesTableOrderingComposer,
      $$MonthCategoriesTableAnnotationComposer,
      $$MonthCategoriesTableCreateCompanionBuilder,
      $$MonthCategoriesTableUpdateCompanionBuilder,
      (
        MonthCategoryRow,
        BaseReferences<_$AppDatabase, $MonthCategoriesTable, MonthCategoryRow>,
      ),
      MonthCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$MonthsTableCreateCompanionBuilder = MonthsCompanion Function({
  required String monthKey,
  required DateTime initializedAt,
  Value<int> rowid,
});
typedef $$MonthsTableUpdateCompanionBuilder = MonthsCompanion Function({
  Value<String> monthKey,
  Value<DateTime> initializedAt,
  Value<int> rowid,
});

class $$MonthsTableFilterComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get initializedAt => $composableBuilder(
    column: $table.initializedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get initializedAt => $composableBuilder(
    column: $table.initializedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<DateTime> get initializedAt => $composableBuilder(
    column: $table.initializedAt,
    builder: (column) => column,
  );
}

class $$MonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthsTable,
          MonthRow,
          $$MonthsTableFilterComposer,
          $$MonthsTableOrderingComposer,
          $$MonthsTableAnnotationComposer,
          $$MonthsTableCreateCompanionBuilder,
          $$MonthsTableUpdateCompanionBuilder,
          (MonthRow, BaseReferences<_$AppDatabase, $MonthsTable, MonthRow>),
          MonthRow,
          PrefetchHooks Function()
        > {
  $$MonthsTableTableManager(_$AppDatabase db, $MonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> monthKey = const Value.absent(),
                Value<DateTime> initializedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthsCompanion(
                monthKey: monthKey,
                initializedAt: initializedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String monthKey,
                required DateTime initializedAt,
                Value<int> rowid = const Value.absent(),
              }) => MonthsCompanion.insert(
                monthKey: monthKey,
                initializedAt: initializedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthsTable, MonthRow>(table),
                  BaseReferences<_$AppDatabase, $MonthsTable, MonthRow>(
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

typedef $$MonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthsTable,
      MonthRow,
      $$MonthsTableFilterComposer,
      $$MonthsTableOrderingComposer,
      $$MonthsTableAnnotationComposer,
      $$MonthsTableCreateCompanionBuilder,
      $$MonthsTableUpdateCompanionBuilder,
      (MonthRow, BaseReferences<_$AppDatabase, $MonthsTable, MonthRow>),
      MonthRow,
      PrefetchHooks Function()
    >;
typedef $$LedgerTransactionsTableCreateCompanionBuilder =
    LedgerTransactionsCompanion Function({
      required String id,
      required String monthKey,
      required String kind,
      required int amount,
      required String categoryId,
      required String categoryName,
      required String categoryIcon,
      required String categoryRole,
      Value<int?> categoryTone,
      required String walletId,
      Value<String> note,
      Value<String> title,
      required DateTime occurredAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> status,
      Value<String?> savedQrId,
      Value<String?> billPhotoPath,
      Value<String?> billThumbPath,
      Value<String?> platformId,
      Value<String?> placeName,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int> rowid,
    });
typedef $$LedgerTransactionsTableUpdateCompanionBuilder =
    LedgerTransactionsCompanion Function({
      Value<String> id,
      Value<String> monthKey,
      Value<String> kind,
      Value<int> amount,
      Value<String> categoryId,
      Value<String> categoryName,
      Value<String> categoryIcon,
      Value<String> categoryRole,
      Value<int?> categoryTone,
      Value<String> walletId,
      Value<String> note,
      Value<String> title,
      Value<DateTime> occurredAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> status,
      Value<String?> savedQrId,
      Value<String?> billPhotoPath,
      Value<String?> billThumbPath,
      Value<String?> platformId,
      Value<String?> placeName,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int> rowid,
    });

class $$LedgerTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableFilterComposer({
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

  ColumnFilters<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryIcon => $composableBuilder(
    column: $table.categoryIcon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryRole => $composableBuilder(
    column: $table.categoryRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryTone => $composableBuilder(
    column: $table.categoryTone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedQrId => $composableBuilder(
    column: $table.savedQrId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billPhotoPath => $composableBuilder(
    column: $table.billPhotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billThumbPath => $composableBuilder(
    column: $table.billThumbPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeName => $composableBuilder(
    column: $table.placeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get monthKey => $composableBuilder(
    column: $table.monthKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryIcon => $composableBuilder(
    column: $table.categoryIcon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryRole => $composableBuilder(
    column: $table.categoryRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryTone => $composableBuilder(
    column: $table.categoryTone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedQrId => $composableBuilder(
    column: $table.savedQrId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billPhotoPath => $composableBuilder(
    column: $table.billPhotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billThumbPath => $composableBuilder(
    column: $table.billThumbPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeName => $composableBuilder(
    column: $table.placeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get monthKey =>
      $composableBuilder(column: $table.monthKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryIcon => $composableBuilder(
    column: $table.categoryIcon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryRole => $composableBuilder(
    column: $table.categoryRole,
    builder: (column) => column,
  );

  GeneratedColumn<int> get categoryTone => $composableBuilder(
    column: $table.categoryTone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get savedQrId =>
      $composableBuilder(column: $table.savedQrId, builder: (column) => column);

  GeneratedColumn<String> get billPhotoPath => $composableBuilder(
    column: $table.billPhotoPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billThumbPath => $composableBuilder(
    column: $table.billThumbPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeName =>
      $composableBuilder(column: $table.placeName, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);
}

class $$LedgerTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerTransactionsTable,
          TransactionRow,
          $$LedgerTransactionsTableFilterComposer,
          $$LedgerTransactionsTableOrderingComposer,
          $$LedgerTransactionsTableAnnotationComposer,
          $$LedgerTransactionsTableCreateCompanionBuilder,
          $$LedgerTransactionsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<
              _$AppDatabase,
              $LedgerTransactionsTable,
              TransactionRow
            >,
          ),
          TransactionRow,
          PrefetchHooks Function()
        > {
  $$LedgerTransactionsTableTableManager(
    _$AppDatabase db,
    $LedgerTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> monthKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<String> categoryIcon = const Value.absent(),
                Value<String> categoryRole = const Value.absent(),
                Value<int?> categoryTone = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> savedQrId = const Value.absent(),
                Value<String?> billPhotoPath = const Value.absent(),
                Value<String?> billThumbPath = const Value.absent(),
                Value<String?> platformId = const Value.absent(),
                Value<String?> placeName = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerTransactionsCompanion(
                id: id,
                monthKey: monthKey,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                categoryName: categoryName,
                categoryIcon: categoryIcon,
                categoryRole: categoryRole,
                categoryTone: categoryTone,
                walletId: walletId,
                note: note,
                title: title,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                status: status,
                savedQrId: savedQrId,
                billPhotoPath: billPhotoPath,
                billThumbPath: billThumbPath,
                platformId: platformId,
                placeName: placeName,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String monthKey,
                required String kind,
                required int amount,
                required String categoryId,
                required String categoryName,
                required String categoryIcon,
                required String categoryRole,
                Value<int?> categoryTone = const Value.absent(),
                required String walletId,
                Value<String> note = const Value.absent(),
                Value<String> title = const Value.absent(),
                required DateTime occurredAt,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> status = const Value.absent(),
                Value<String?> savedQrId = const Value.absent(),
                Value<String?> billPhotoPath = const Value.absent(),
                Value<String?> billThumbPath = const Value.absent(),
                Value<String?> platformId = const Value.absent(),
                Value<String?> placeName = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerTransactionsCompanion.insert(
                id: id,
                monthKey: monthKey,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                categoryName: categoryName,
                categoryIcon: categoryIcon,
                categoryRole: categoryRole,
                categoryTone: categoryTone,
                walletId: walletId,
                note: note,
                title: title,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                status: status,
                savedQrId: savedQrId,
                billPhotoPath: billPhotoPath,
                billThumbPath: billThumbPath,
                platformId: platformId,
                placeName: placeName,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerTransactionsTable, TransactionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LedgerTransactionsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerTransactionsTable,
      TransactionRow,
      $$LedgerTransactionsTableFilterComposer,
      $$LedgerTransactionsTableOrderingComposer,
      $$LedgerTransactionsTableAnnotationComposer,
      $$LedgerTransactionsTableCreateCompanionBuilder,
      $$LedgerTransactionsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<_$AppDatabase, $LedgerTransactionsTable, TransactionRow>,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$WalletsTableCreateCompanionBuilder = WalletsCompanion Function({
  required String id,
  required String name,
  required int sortOrder,
  Value<String> kind,
  Value<int?> creditOwed,
  Value<DateTime?> creditOwedAt,
  Value<bool> hidden,
  Value<int> rowid,
});
typedef $$WalletsTableUpdateCompanionBuilder = WalletsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> sortOrder,
  Value<String> kind,
  Value<int?> creditOwed,
  Value<DateTime?> creditOwedAt,
  Value<bool> hidden,
  Value<int> rowid,
});

class $$WalletsTableFilterComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditOwed => $composableBuilder(
    column: $table.creditOwed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creditOwedAt => $composableBuilder(
    column: $table.creditOwedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WalletsTableOrderingComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditOwed => $composableBuilder(
    column: $table.creditOwed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creditOwedAt => $composableBuilder(
    column: $table.creditOwedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WalletsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableAnnotationComposer({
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

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get creditOwed => $composableBuilder(
    column: $table.creditOwed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creditOwedAt => $composableBuilder(
    column: $table.creditOwedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);
}

class $$WalletsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WalletsTable,
          WalletRow,
          $$WalletsTableFilterComposer,
          $$WalletsTableOrderingComposer,
          $$WalletsTableAnnotationComposer,
          $$WalletsTableCreateCompanionBuilder,
          $$WalletsTableUpdateCompanionBuilder,
          (WalletRow, BaseReferences<_$AppDatabase, $WalletsTable, WalletRow>),
          WalletRow,
          PrefetchHooks Function()
        > {
  $$WalletsTableTableManager(_$AppDatabase db, $WalletsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WalletsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WalletsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WalletsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> creditOwed = const Value.absent(),
                Value<DateTime?> creditOwedAt = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletsCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                kind: kind,
                creditOwed: creditOwed,
                creditOwedAt: creditOwedAt,
                hidden: hidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int sortOrder,
                Value<String> kind = const Value.absent(),
                Value<int?> creditOwed = const Value.absent(),
                Value<DateTime?> creditOwedAt = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletsCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                kind: kind,
                creditOwed: creditOwed,
                creditOwedAt: creditOwedAt,
                hidden: hidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalletsTable, WalletRow>(table),
                  BaseReferences<_$AppDatabase, $WalletsTable, WalletRow>(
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

typedef $$WalletsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WalletsTable,
      WalletRow,
      $$WalletsTableFilterComposer,
      $$WalletsTableOrderingComposer,
      $$WalletsTableAnnotationComposer,
      $$WalletsTableCreateCompanionBuilder,
      $$WalletsTableUpdateCompanionBuilder,
      (WalletRow, BaseReferences<_$AppDatabase, $WalletsTable, WalletRow>),
      WalletRow,
      PrefetchHooks Function()
    >;
typedef $$SavedQrsTableCreateCompanionBuilder = SavedQrsCompanion Function({
  required String id,
  Value<String> kind,
  required String name,
  Value<String> description,
  required String iconKey,
  required String payload,
  Value<String> payeeName,
  required String amountMode,
  Value<int?> amount,
  required String categoryId,
  required String walletId,
  required String repeat,
  Value<int?> dueDay,
  Value<DateTime?> dueDate,
  Value<bool> remindOn,
  Value<String> remindOffsets,
  Value<int> remindMinutes,
  Value<bool> remindOverdue,
  Value<String?> lastPaidPeriod,
  Value<int> useCount,
  Value<int?> sortOrder,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SavedQrsTableUpdateCompanionBuilder = SavedQrsCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> name,
  Value<String> description,
  Value<String> iconKey,
  Value<String> payload,
  Value<String> payeeName,
  Value<String> amountMode,
  Value<int?> amount,
  Value<String> categoryId,
  Value<String> walletId,
  Value<String> repeat,
  Value<int?> dueDay,
  Value<DateTime?> dueDate,
  Value<bool> remindOn,
  Value<String> remindOffsets,
  Value<int> remindMinutes,
  Value<bool> remindOverdue,
  Value<String?> lastPaidPeriod,
  Value<int> useCount,
  Value<int?> sortOrder,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SavedQrsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedQrsTable> {
  $$SavedQrsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payeeName => $composableBuilder(
    column: $table.payeeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountMode => $composableBuilder(
    column: $table.amountMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindOn => $composableBuilder(
    column: $table.remindOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remindOffsets => $composableBuilder(
    column: $table.remindOffsets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindOverdue => $composableBuilder(
    column: $table.remindOverdue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPaidPeriod => $composableBuilder(
    column: $table.lastPaidPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedQrsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedQrsTable> {
  $$SavedQrsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payeeName => $composableBuilder(
    column: $table.payeeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountMode => $composableBuilder(
    column: $table.amountMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindOn => $composableBuilder(
    column: $table.remindOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindOffsets => $composableBuilder(
    column: $table.remindOffsets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindOverdue => $composableBuilder(
    column: $table.remindOverdue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPaidPeriod => $composableBuilder(
    column: $table.lastPaidPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedQrsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedQrsTable> {
  $$SavedQrsTableAnnotationComposer({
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

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get payeeName =>
      $composableBuilder(column: $table.payeeName, builder: (column) => column);

  GeneratedColumn<String> get amountMode => $composableBuilder(
    column: $table.amountMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<bool> get remindOn =>
      $composableBuilder(column: $table.remindOn, builder: (column) => column);

  GeneratedColumn<String> get remindOffsets => $composableBuilder(
    column: $table.remindOffsets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindMinutes => $composableBuilder(
    column: $table.remindMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindOverdue => $composableBuilder(
    column: $table.remindOverdue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPaidPeriod => $composableBuilder(
    column: $table.lastPaidPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedQrsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedQrsTable,
          SavedQrRow,
          $$SavedQrsTableFilterComposer,
          $$SavedQrsTableOrderingComposer,
          $$SavedQrsTableAnnotationComposer,
          $$SavedQrsTableCreateCompanionBuilder,
          $$SavedQrsTableUpdateCompanionBuilder,
          (
            SavedQrRow,
            BaseReferences<_$AppDatabase, $SavedQrsTable, SavedQrRow>,
          ),
          SavedQrRow,
          PrefetchHooks Function()
        > {
  $$SavedQrsTableTableManager(_$AppDatabase db, $SavedQrsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedQrsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedQrsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedQrsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> payeeName = const Value.absent(),
                Value<String> amountMode = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String> repeat = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<bool> remindOn = const Value.absent(),
                Value<String> remindOffsets = const Value.absent(),
                Value<int> remindMinutes = const Value.absent(),
                Value<bool> remindOverdue = const Value.absent(),
                Value<String?> lastPaidPeriod = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedQrsCompanion(
                id: id,
                kind: kind,
                name: name,
                description: description,
                iconKey: iconKey,
                payload: payload,
                payeeName: payeeName,
                amountMode: amountMode,
                amount: amount,
                categoryId: categoryId,
                walletId: walletId,
                repeat: repeat,
                dueDay: dueDay,
                dueDate: dueDate,
                remindOn: remindOn,
                remindOffsets: remindOffsets,
                remindMinutes: remindMinutes,
                remindOverdue: remindOverdue,
                lastPaidPeriod: lastPaidPeriod,
                useCount: useCount,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> kind = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                required String iconKey,
                required String payload,
                Value<String> payeeName = const Value.absent(),
                required String amountMode,
                Value<int?> amount = const Value.absent(),
                required String categoryId,
                required String walletId,
                required String repeat,
                Value<int?> dueDay = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<bool> remindOn = const Value.absent(),
                Value<String> remindOffsets = const Value.absent(),
                Value<int> remindMinutes = const Value.absent(),
                Value<bool> remindOverdue = const Value.absent(),
                Value<String?> lastPaidPeriod = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedQrsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                description: description,
                iconKey: iconKey,
                payload: payload,
                payeeName: payeeName,
                amountMode: amountMode,
                amount: amount,
                categoryId: categoryId,
                walletId: walletId,
                repeat: repeat,
                dueDay: dueDay,
                dueDate: dueDate,
                remindOn: remindOn,
                remindOffsets: remindOffsets,
                remindMinutes: remindMinutes,
                remindOverdue: remindOverdue,
                lastPaidPeriod: lastPaidPeriod,
                useCount: useCount,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedQrsTable, SavedQrRow>(table),
                  BaseReferences<_$AppDatabase, $SavedQrsTable, SavedQrRow>(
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

typedef $$SavedQrsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedQrsTable,
      SavedQrRow,
      $$SavedQrsTableFilterComposer,
      $$SavedQrsTableOrderingComposer,
      $$SavedQrsTableAnnotationComposer,
      $$SavedQrsTableCreateCompanionBuilder,
      $$SavedQrsTableUpdateCompanionBuilder,
      (SavedQrRow, BaseReferences<_$AppDatabase, $SavedQrsTable, SavedQrRow>),
      SavedQrRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetSettingsRowsTableCreateCompanionBuilder =
    BudgetSettingsRowsCompanion Function({
      Value<int> id,
      Value<int?> dailyAmount,
      Value<bool> notify,
      Value<bool> alertAt50,
      Value<bool> alertAt80,
      Value<bool> alertOver,
      Value<bool> hideAmounts,
    });
typedef $$BudgetSettingsRowsTableUpdateCompanionBuilder =
    BudgetSettingsRowsCompanion Function({
      Value<int> id,
      Value<int?> dailyAmount,
      Value<bool> notify,
      Value<bool> alertAt50,
      Value<bool> alertAt80,
      Value<bool> alertOver,
      Value<bool> hideAmounts,
    });

class $$BudgetSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetSettingsRowsTable> {
  $$BudgetSettingsRowsTableFilterComposer({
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

  ColumnFilters<int> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notify => $composableBuilder(
    column: $table.notify,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alertAt50 => $composableBuilder(
    column: $table.alertAt50,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alertAt80 => $composableBuilder(
    column: $table.alertAt80,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alertOver => $composableBuilder(
    column: $table.alertOver,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideAmounts => $composableBuilder(
    column: $table.hideAmounts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetSettingsRowsTable> {
  $$BudgetSettingsRowsTableOrderingComposer({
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

  ColumnOrderings<int> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notify => $composableBuilder(
    column: $table.notify,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alertAt50 => $composableBuilder(
    column: $table.alertAt50,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alertAt80 => $composableBuilder(
    column: $table.alertAt80,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alertOver => $composableBuilder(
    column: $table.alertOver,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideAmounts => $composableBuilder(
    column: $table.hideAmounts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetSettingsRowsTable> {
  $$BudgetSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notify =>
      $composableBuilder(column: $table.notify, builder: (column) => column);

  GeneratedColumn<bool> get alertAt50 =>
      $composableBuilder(column: $table.alertAt50, builder: (column) => column);

  GeneratedColumn<bool> get alertAt80 =>
      $composableBuilder(column: $table.alertAt80, builder: (column) => column);

  GeneratedColumn<bool> get alertOver =>
      $composableBuilder(column: $table.alertOver, builder: (column) => column);

  GeneratedColumn<bool> get hideAmounts => $composableBuilder(
    column: $table.hideAmounts,
    builder: (column) => column,
  );
}

class $$BudgetSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetSettingsRowsTable,
          BudgetSettingsRow,
          $$BudgetSettingsRowsTableFilterComposer,
          $$BudgetSettingsRowsTableOrderingComposer,
          $$BudgetSettingsRowsTableAnnotationComposer,
          $$BudgetSettingsRowsTableCreateCompanionBuilder,
          $$BudgetSettingsRowsTableUpdateCompanionBuilder,
          (
            BudgetSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $BudgetSettingsRowsTable,
              BudgetSettingsRow
            >,
          ),
          BudgetSettingsRow,
          PrefetchHooks Function()
        > {
  $$BudgetSettingsRowsTableTableManager(
    _$AppDatabase db,
    $BudgetSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetSettingsRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> dailyAmount = const Value.absent(),
                Value<bool> notify = const Value.absent(),
                Value<bool> alertAt50 = const Value.absent(),
                Value<bool> alertAt80 = const Value.absent(),
                Value<bool> alertOver = const Value.absent(),
                Value<bool> hideAmounts = const Value.absent(),
              }) => BudgetSettingsRowsCompanion(
                id: id,
                dailyAmount: dailyAmount,
                notify: notify,
                alertAt50: alertAt50,
                alertAt80: alertAt80,
                alertOver: alertOver,
                hideAmounts: hideAmounts,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> dailyAmount = const Value.absent(),
                Value<bool> notify = const Value.absent(),
                Value<bool> alertAt50 = const Value.absent(),
                Value<bool> alertAt80 = const Value.absent(),
                Value<bool> alertOver = const Value.absent(),
                Value<bool> hideAmounts = const Value.absent(),
              }) => BudgetSettingsRowsCompanion.insert(
                id: id,
                dailyAmount: dailyAmount,
                notify: notify,
                alertAt50: alertAt50,
                alertAt80: alertAt80,
                alertOver: alertOver,
                hideAmounts: hideAmounts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetSettingsRowsTable, BudgetSettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BudgetSettingsRowsTable,
                    BudgetSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetSettingsRowsTable,
      BudgetSettingsRow,
      $$BudgetSettingsRowsTableFilterComposer,
      $$BudgetSettingsRowsTableOrderingComposer,
      $$BudgetSettingsRowsTableAnnotationComposer,
      $$BudgetSettingsRowsTableCreateCompanionBuilder,
      $$BudgetSettingsRowsTableUpdateCompanionBuilder,
      (
        BudgetSettingsRow,
        BaseReferences<
          _$AppDatabase,
          $BudgetSettingsRowsTable,
          BudgetSettingsRow
        >,
      ),
      BudgetSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetExcludedCategoriesTableCreateCompanionBuilder =
    BudgetExcludedCategoriesCompanion Function({
      required String categoryId,
      Value<int> rowid,
    });
typedef $$BudgetExcludedCategoriesTableUpdateCompanionBuilder =
    BudgetExcludedCategoriesCompanion Function({
      Value<String> categoryId,
      Value<int> rowid,
    });

class $$BudgetExcludedCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetExcludedCategoriesTable> {
  $$BudgetExcludedCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetExcludedCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetExcludedCategoriesTable> {
  $$BudgetExcludedCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetExcludedCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetExcludedCategoriesTable> {
  $$BudgetExcludedCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );
}

class $$BudgetExcludedCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetExcludedCategoriesTable,
          BudgetExcludedCategoryRow,
          $$BudgetExcludedCategoriesTableFilterComposer,
          $$BudgetExcludedCategoriesTableOrderingComposer,
          $$BudgetExcludedCategoriesTableAnnotationComposer,
          $$BudgetExcludedCategoriesTableCreateCompanionBuilder,
          $$BudgetExcludedCategoriesTableUpdateCompanionBuilder,
          (
            BudgetExcludedCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $BudgetExcludedCategoriesTable,
              BudgetExcludedCategoryRow
            >,
          ),
          BudgetExcludedCategoryRow,
          PrefetchHooks Function()
        > {
  $$BudgetExcludedCategoriesTableTableManager(
    _$AppDatabase db,
    $BudgetExcludedCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetExcludedCategoriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BudgetExcludedCategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BudgetExcludedCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetExcludedCategoriesCompanion(
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String categoryId,
                Value<int> rowid = const Value.absent(),
              }) => BudgetExcludedCategoriesCompanion.insert(
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BudgetExcludedCategoriesTable,
                    BudgetExcludedCategoryRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BudgetExcludedCategoriesTable,
                    BudgetExcludedCategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetExcludedCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetExcludedCategoriesTable,
      BudgetExcludedCategoryRow,
      $$BudgetExcludedCategoriesTableFilterComposer,
      $$BudgetExcludedCategoriesTableOrderingComposer,
      $$BudgetExcludedCategoriesTableAnnotationComposer,
      $$BudgetExcludedCategoriesTableCreateCompanionBuilder,
      $$BudgetExcludedCategoriesTableUpdateCompanionBuilder,
      (
        BudgetExcludedCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $BudgetExcludedCategoriesTable,
          BudgetExcludedCategoryRow
        >,
      ),
      BudgetExcludedCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetAlertsTableCreateCompanionBuilder =
    BudgetAlertsCompanion Function({
      required String dayKey,
      required int threshold,
      Value<int> rowid,
    });
typedef $$BudgetAlertsTableUpdateCompanionBuilder =
    BudgetAlertsCompanion Function({
      Value<String> dayKey,
      Value<int> threshold,
      Value<int> rowid,
    });

class $$BudgetAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetAlertsTable> {
  $$BudgetAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threshold => $composableBuilder(
    column: $table.threshold,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetAlertsTable> {
  $$BudgetAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threshold => $composableBuilder(
    column: $table.threshold,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetAlertsTable> {
  $$BudgetAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get threshold =>
      $composableBuilder(column: $table.threshold, builder: (column) => column);
}

class $$BudgetAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetAlertsTable,
          BudgetAlertRow,
          $$BudgetAlertsTableFilterComposer,
          $$BudgetAlertsTableOrderingComposer,
          $$BudgetAlertsTableAnnotationComposer,
          $$BudgetAlertsTableCreateCompanionBuilder,
          $$BudgetAlertsTableUpdateCompanionBuilder,
          (
            BudgetAlertRow,
            BaseReferences<_$AppDatabase, $BudgetAlertsTable, BudgetAlertRow>,
          ),
          BudgetAlertRow,
          PrefetchHooks Function()
        > {
  $$BudgetAlertsTableTableManager(_$AppDatabase db, $BudgetAlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dayKey = const Value.absent(),
                Value<int> threshold = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetAlertsCompanion(
                dayKey: dayKey,
                threshold: threshold,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dayKey,
                required int threshold,
                Value<int> rowid = const Value.absent(),
              }) => BudgetAlertsCompanion.insert(
                dayKey: dayKey,
                threshold: threshold,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetAlertsTable, BudgetAlertRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BudgetAlertsTable,
                    BudgetAlertRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetAlertsTable,
      BudgetAlertRow,
      $$BudgetAlertsTableFilterComposer,
      $$BudgetAlertsTableOrderingComposer,
      $$BudgetAlertsTableAnnotationComposer,
      $$BudgetAlertsTableCreateCompanionBuilder,
      $$BudgetAlertsTableUpdateCompanionBuilder,
      (
        BudgetAlertRow,
        BaseReferences<_$AppDatabase, $BudgetAlertsTable, BudgetAlertRow>,
      ),
      BudgetAlertRow,
      PrefetchHooks Function()
    >;
typedef $$MerchantCategoriesTableCreateCompanionBuilder =
    MerchantCategoriesCompanion Function({
      required String merchantKey,
      required String categoryId,
      Value<String> displayName,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MerchantCategoriesTableUpdateCompanionBuilder =
    MerchantCategoriesCompanion Function({
      Value<String> merchantKey,
      Value<String> categoryId,
      Value<String> displayName,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MerchantCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get merchantKey => $composableBuilder(
    column: $table.merchantKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get merchantKey => $composableBuilder(
    column: $table.merchantKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantCategoriesTable> {
  $$MerchantCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get merchantKey => $composableBuilder(
    column: $table.merchantKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MerchantCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MerchantCategoriesTable,
          MerchantCategoryRow,
          $$MerchantCategoriesTableFilterComposer,
          $$MerchantCategoriesTableOrderingComposer,
          $$MerchantCategoriesTableAnnotationComposer,
          $$MerchantCategoriesTableCreateCompanionBuilder,
          $$MerchantCategoriesTableUpdateCompanionBuilder,
          (
            MerchantCategoryRow,
            BaseReferences<
              _$AppDatabase,
              $MerchantCategoriesTable,
              MerchantCategoryRow
            >,
          ),
          MerchantCategoryRow,
          PrefetchHooks Function()
        > {
  $$MerchantCategoriesTableTableManager(
    _$AppDatabase db,
    $MerchantCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> merchantKey = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoriesCompanion(
                merchantKey: merchantKey,
                categoryId: categoryId,
                displayName: displayName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String merchantKey,
                required String categoryId,
                Value<String> displayName = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoriesCompanion.insert(
                merchantKey: merchantKey,
                categoryId: categoryId,
                displayName: displayName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MerchantCategoriesTable, MerchantCategoryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $MerchantCategoriesTable,
                    MerchantCategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MerchantCategoriesTable,
      MerchantCategoryRow,
      $$MerchantCategoriesTableFilterComposer,
      $$MerchantCategoriesTableOrderingComposer,
      $$MerchantCategoriesTableAnnotationComposer,
      $$MerchantCategoriesTableCreateCompanionBuilder,
      $$MerchantCategoriesTableUpdateCompanionBuilder,
      (
        MerchantCategoryRow,
        BaseReferences<
          _$AppDatabase,
          $MerchantCategoriesTable,
          MerchantCategoryRow
        >,
      ),
      MerchantCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$ReceiptsTableCreateCompanionBuilder = ReceiptsCompanion Function({
  required String id,
  required String transactionId,
  required int amount,
  Value<DateTime?> occurredAt,
  required String source,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ReceiptsTableUpdateCompanionBuilder = ReceiptsCompanion Function({
  Value<String> id,
  Value<String> transactionId,
  Value<int> amount,
  Value<DateTime?> occurredAt,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$ReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableFilterComposer({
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

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableOrderingComposer({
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

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptsTable,
          ReceiptRow,
          $$ReceiptsTableFilterComposer,
          $$ReceiptsTableOrderingComposer,
          $$ReceiptsTableAnnotationComposer,
          $$ReceiptsTableCreateCompanionBuilder,
          $$ReceiptsTableUpdateCompanionBuilder,
          (
            ReceiptRow,
            BaseReferences<_$AppDatabase, $ReceiptsTable, ReceiptRow>,
          ),
          ReceiptRow,
          PrefetchHooks Function()
        > {
  $$ReceiptsTableTableManager(_$AppDatabase db, $ReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime?> occurredAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion(
                id: id,
                transactionId: transactionId,
                amount: amount,
                occurredAt: occurredAt,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String transactionId,
                required int amount,
                Value<DateTime?> occurredAt = const Value.absent(),
                required String source,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                id: id,
                transactionId: transactionId,
                amount: amount,
                occurredAt: occurredAt,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptsTable, ReceiptRow>(table),
                  BaseReferences<_$AppDatabase, $ReceiptsTable, ReceiptRow>(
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

typedef $$ReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptsTable,
      ReceiptRow,
      $$ReceiptsTableFilterComposer,
      $$ReceiptsTableOrderingComposer,
      $$ReceiptsTableAnnotationComposer,
      $$ReceiptsTableCreateCompanionBuilder,
      $$ReceiptsTableUpdateCompanionBuilder,
      (ReceiptRow, BaseReferences<_$AppDatabase, $ReceiptsTable, ReceiptRow>),
      ReceiptRow,
      PrefetchHooks Function()
    >;
typedef $$InboxEntriesTableCreateCompanionBuilder =
    InboxEntriesCompanion Function({
      required String id,
      Value<int?> noticeId,
      required String title,
      required String body,
      required String payload,
      Value<int?> amount,
      Value<String> flow,
      required DateTime fireAt,
      Value<DateTime?> readAt,
      Value<int> rowid,
    });
typedef $$InboxEntriesTableUpdateCompanionBuilder =
    InboxEntriesCompanion Function({
      Value<String> id,
      Value<int?> noticeId,
      Value<String> title,
      Value<String> body,
      Value<String> payload,
      Value<int?> amount,
      Value<String> flow,
      Value<DateTime> fireAt,
      Value<DateTime?> readAt,
      Value<int> rowid,
    });

class $$InboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $InboxEntriesTable> {
  $$InboxEntriesTableFilterComposer({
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

  ColumnFilters<int> get noticeId => $composableBuilder(
    column: $table.noticeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fireAt => $composableBuilder(
    column: $table.fireAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $InboxEntriesTable> {
  $$InboxEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get noticeId => $composableBuilder(
    column: $table.noticeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fireAt => $composableBuilder(
    column: $table.fireAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InboxEntriesTable> {
  $$InboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get noticeId =>
      $composableBuilder(column: $table.noticeId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<DateTime> get fireAt =>
      $composableBuilder(column: $table.fireAt, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $$InboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InboxEntriesTable,
          InboxRow,
          $$InboxEntriesTableFilterComposer,
          $$InboxEntriesTableOrderingComposer,
          $$InboxEntriesTableAnnotationComposer,
          $$InboxEntriesTableCreateCompanionBuilder,
          $$InboxEntriesTableUpdateCompanionBuilder,
          (
            InboxRow,
            BaseReferences<_$AppDatabase, $InboxEntriesTable, InboxRow>,
          ),
          InboxRow,
          PrefetchHooks Function()
        > {
  $$InboxEntriesTableTableManager(_$AppDatabase db, $InboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> noticeId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<DateTime> fireAt = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxEntriesCompanion(
                id: id,
                noticeId: noticeId,
                title: title,
                body: body,
                payload: payload,
                amount: amount,
                flow: flow,
                fireAt: fireAt,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> noticeId = const Value.absent(),
                required String title,
                required String body,
                required String payload,
                Value<int?> amount = const Value.absent(),
                Value<String> flow = const Value.absent(),
                required DateTime fireAt,
                Value<DateTime?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxEntriesCompanion.insert(
                id: id,
                noticeId: noticeId,
                title: title,
                body: body,
                payload: payload,
                amount: amount,
                flow: flow,
                fireAt: fireAt,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InboxEntriesTable, InboxRow>(table),
                  BaseReferences<_$AppDatabase, $InboxEntriesTable, InboxRow>(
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

typedef $$InboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InboxEntriesTable,
      InboxRow,
      $$InboxEntriesTableFilterComposer,
      $$InboxEntriesTableOrderingComposer,
      $$InboxEntriesTableAnnotationComposer,
      $$InboxEntriesTableCreateCompanionBuilder,
      $$InboxEntriesTableUpdateCompanionBuilder,
      (InboxRow, BaseReferences<_$AppDatabase, $InboxEntriesTable, InboxRow>),
      InboxRow,
      PrefetchHooks Function()
    >;
typedef $$QuickNoteMessagesTableCreateCompanionBuilder =
    QuickNoteMessagesCompanion Function({
      required String id,
      required String message,
      required DateTime sentAt,
      required String cards,
      Value<int> rowid,
    });
typedef $$QuickNoteMessagesTableUpdateCompanionBuilder =
    QuickNoteMessagesCompanion Function({
      Value<String> id,
      Value<String> message,
      Value<DateTime> sentAt,
      Value<String> cards,
      Value<int> rowid,
    });

class $$QuickNoteMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $QuickNoteMessagesTable> {
  $$QuickNoteMessagesTableFilterComposer({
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

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cards => $composableBuilder(
    column: $table.cards,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuickNoteMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuickNoteMessagesTable> {
  $$QuickNoteMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cards => $composableBuilder(
    column: $table.cards,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuickNoteMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuickNoteMessagesTable> {
  $$QuickNoteMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<String> get cards =>
      $composableBuilder(column: $table.cards, builder: (column) => column);
}

class $$QuickNoteMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuickNoteMessagesTable,
          QuickNoteMessageRow,
          $$QuickNoteMessagesTableFilterComposer,
          $$QuickNoteMessagesTableOrderingComposer,
          $$QuickNoteMessagesTableAnnotationComposer,
          $$QuickNoteMessagesTableCreateCompanionBuilder,
          $$QuickNoteMessagesTableUpdateCompanionBuilder,
          (
            QuickNoteMessageRow,
            BaseReferences<
              _$AppDatabase,
              $QuickNoteMessagesTable,
              QuickNoteMessageRow
            >,
          ),
          QuickNoteMessageRow,
          PrefetchHooks Function()
        > {
  $$QuickNoteMessagesTableTableManager(
    _$AppDatabase db,
    $QuickNoteMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuickNoteMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuickNoteMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuickNoteMessagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime> sentAt = const Value.absent(),
                Value<String> cards = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuickNoteMessagesCompanion(
                id: id,
                message: message,
                sentAt: sentAt,
                cards: cards,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String message,
                required DateTime sentAt,
                required String cards,
                Value<int> rowid = const Value.absent(),
              }) => QuickNoteMessagesCompanion.insert(
                id: id,
                message: message,
                sentAt: sentAt,
                cards: cards,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuickNoteMessagesTable, QuickNoteMessageRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $QuickNoteMessagesTable,
                    QuickNoteMessageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuickNoteMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuickNoteMessagesTable,
      QuickNoteMessageRow,
      $$QuickNoteMessagesTableFilterComposer,
      $$QuickNoteMessagesTableOrderingComposer,
      $$QuickNoteMessagesTableAnnotationComposer,
      $$QuickNoteMessagesTableCreateCompanionBuilder,
      $$QuickNoteMessagesTableUpdateCompanionBuilder,
      (
        QuickNoteMessageRow,
        BaseReferences<
          _$AppDatabase,
          $QuickNoteMessagesTable,
          QuickNoteMessageRow
        >,
      ),
      QuickNoteMessageRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoryTemplatesTableTableManager get categoryTemplates =>
      $$CategoryTemplatesTableTableManager(_db, _db.categoryTemplates);
  $$MonthCategoriesTableTableManager get monthCategories =>
      $$MonthCategoriesTableTableManager(_db, _db.monthCategories);
  $$MonthsTableTableManager get months =>
      $$MonthsTableTableManager(_db, _db.months);
  $$LedgerTransactionsTableTableManager get ledgerTransactions =>
      $$LedgerTransactionsTableTableManager(_db, _db.ledgerTransactions);
  $$WalletsTableTableManager get wallets =>
      $$WalletsTableTableManager(_db, _db.wallets);
  $$SavedQrsTableTableManager get savedQrs =>
      $$SavedQrsTableTableManager(_db, _db.savedQrs);
  $$BudgetSettingsRowsTableTableManager get budgetSettingsRows =>
      $$BudgetSettingsRowsTableTableManager(_db, _db.budgetSettingsRows);
  $$BudgetExcludedCategoriesTableTableManager get budgetExcludedCategories =>
      $$BudgetExcludedCategoriesTableTableManager(
        _db,
        _db.budgetExcludedCategories,
      );
  $$BudgetAlertsTableTableManager get budgetAlerts =>
      $$BudgetAlertsTableTableManager(_db, _db.budgetAlerts);
  $$MerchantCategoriesTableTableManager get merchantCategories =>
      $$MerchantCategoriesTableTableManager(_db, _db.merchantCategories);
  $$ReceiptsTableTableManager get receipts =>
      $$ReceiptsTableTableManager(_db, _db.receipts);
  $$InboxEntriesTableTableManager get inboxEntries =>
      $$InboxEntriesTableTableManager(_db, _db.inboxEntries);
  $$QuickNoteMessagesTableTableManager get quickNoteMessages =>
      $$QuickNoteMessagesTableTableManager(_db, _db.quickNoteMessages);
}
