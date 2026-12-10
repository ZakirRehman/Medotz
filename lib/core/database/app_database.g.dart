// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ParentsTable extends Parents with TableInfo<$ParentsTable, Parent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParentsTable(this.attachedDatabase, [this._alias]);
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
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relationLabelMeta = const VerificationMeta(
    'relationLabel',
  );
  @override
  late final GeneratedColumn<String> relationLabel = GeneratedColumn<String>(
    'relation_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Parent'),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, relationLabel, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Parent> instance, {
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
    if (data.containsKey('relation_label')) {
      context.handle(
        _relationLabelMeta,
        relationLabel.isAcceptableOrUnknown(
          data['relation_label']!,
          _relationLabelMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Parent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Parent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      relationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relation_label'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ParentsTable createAlias(String alias) {
    return $ParentsTable(attachedDatabase, alias);
  }
}

class Parent extends DataClass implements Insertable<Parent> {
  final int id;
  final String name;
  final String relationLabel;
  final int sortOrder;
  const Parent({
    required this.id,
    required this.name,
    required this.relationLabel,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['relation_label'] = Variable<String>(relationLabel);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ParentsCompanion toCompanion(bool nullToAbsent) {
    return ParentsCompanion(
      id: Value(id),
      name: Value(name),
      relationLabel: Value(relationLabel),
      sortOrder: Value(sortOrder),
    );
  }

  factory Parent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Parent(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      relationLabel: serializer.fromJson<String>(json['relationLabel']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'relationLabel': serializer.toJson<String>(relationLabel),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Parent copyWith({
    int? id,
    String? name,
    String? relationLabel,
    int? sortOrder,
  }) => Parent(
    id: id ?? this.id,
    name: name ?? this.name,
    relationLabel: relationLabel ?? this.relationLabel,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Parent copyWithCompanion(ParentsCompanion data) {
    return Parent(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      relationLabel: data.relationLabel.present
          ? data.relationLabel.value
          : this.relationLabel,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Parent(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relationLabel: $relationLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, relationLabel, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Parent &&
          other.id == this.id &&
          other.name == this.name &&
          other.relationLabel == this.relationLabel &&
          other.sortOrder == this.sortOrder);
}

class ParentsCompanion extends UpdateCompanion<Parent> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> relationLabel;
  final Value<int> sortOrder;
  const ParentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.relationLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ParentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.relationLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Parent> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? relationLabel,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (relationLabel != null) 'relation_label': relationLabel,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ParentsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? relationLabel,
    Value<int>? sortOrder,
  }) {
    return ParentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      relationLabel: relationLabel ?? this.relationLabel,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (relationLabel.present) {
      map['relation_label'] = Variable<String>(relationLabel.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relationLabel: $relationLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $TabletsTable extends Tablets with TableInfo<$TabletsTable, Tablet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabletsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tabletNameMeta = const VerificationMeta(
    'tabletName',
  );
  @override
  late final GeneratedColumn<String> tabletName = GeneratedColumn<String>(
    'tablet_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosageNoteMeta = const VerificationMeta(
    'dosageNote',
  );
  @override
  late final GeneratedColumn<String> dosageNote = GeneratedColumn<String>(
    'dosage_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1 tab'),
  );
  static const VerificationMeta _pendingQuantityMeta = const VerificationMeta(
    'pendingQuantity',
  );
  @override
  late final GeneratedColumn<int> pendingQuantity = GeneratedColumn<int>(
    'pending_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _dosePerIntakeMeta = const VerificationMeta(
    'dosePerIntake',
  );
  @override
  late final GeneratedColumn<int> dosePerIntake = GeneratedColumn<int>(
    'dose_per_intake',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lowStockThresholdMeta = const VerificationMeta(
    'lowStockThreshold',
  );
  @override
  late final GeneratedColumn<int> lowStockThreshold = GeneratedColumn<int>(
    'low_stock_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _purposeSummaryMeta = const VerificationMeta(
    'purposeSummary',
  );
  @override
  late final GeneratedColumn<String> purposeSummary = GeneratedColumn<String>(
    'purpose_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usageInstructionsMeta = const VerificationMeta(
    'usageInstructions',
  );
  @override
  late final GeneratedColumn<String> usageInstructions =
      GeneratedColumn<String>(
        'usage_instructions',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _infoSourceMeta = const VerificationMeta(
    'infoSource',
  );
  @override
  late final GeneratedColumn<String> infoSource = GeneratedColumn<String>(
    'info_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentId,
    tabletName,
    dosageNote,
    pendingQuantity,
    dosePerIntake,
    lowStockThreshold,
    purposeSummary,
    usageInstructions,
    infoSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tablets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tablet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parentIdMeta);
    }
    if (data.containsKey('tablet_name')) {
      context.handle(
        _tabletNameMeta,
        tabletName.isAcceptableOrUnknown(data['tablet_name']!, _tabletNameMeta),
      );
    } else if (isInserting) {
      context.missing(_tabletNameMeta);
    }
    if (data.containsKey('dosage_note')) {
      context.handle(
        _dosageNoteMeta,
        dosageNote.isAcceptableOrUnknown(data['dosage_note']!, _dosageNoteMeta),
      );
    }
    if (data.containsKey('pending_quantity')) {
      context.handle(
        _pendingQuantityMeta,
        pendingQuantity.isAcceptableOrUnknown(
          data['pending_quantity']!,
          _pendingQuantityMeta,
        ),
      );
    }
    if (data.containsKey('dose_per_intake')) {
      context.handle(
        _dosePerIntakeMeta,
        dosePerIntake.isAcceptableOrUnknown(
          data['dose_per_intake']!,
          _dosePerIntakeMeta,
        ),
      );
    }
    if (data.containsKey('low_stock_threshold')) {
      context.handle(
        _lowStockThresholdMeta,
        lowStockThreshold.isAcceptableOrUnknown(
          data['low_stock_threshold']!,
          _lowStockThresholdMeta,
        ),
      );
    }
    if (data.containsKey('purpose_summary')) {
      context.handle(
        _purposeSummaryMeta,
        purposeSummary.isAcceptableOrUnknown(
          data['purpose_summary']!,
          _purposeSummaryMeta,
        ),
      );
    }
    if (data.containsKey('usage_instructions')) {
      context.handle(
        _usageInstructionsMeta,
        usageInstructions.isAcceptableOrUnknown(
          data['usage_instructions']!,
          _usageInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('info_source')) {
      context.handle(
        _infoSourceMeta,
        infoSource.isAcceptableOrUnknown(data['info_source']!, _infoSourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tablet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tablet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      )!,
      tabletName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tablet_name'],
      )!,
      dosageNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage_note'],
      )!,
      pendingQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pending_quantity'],
      )!,
      dosePerIntake: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dose_per_intake'],
      )!,
      lowStockThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_threshold'],
      )!,
      purposeSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose_summary'],
      ),
      usageInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_instructions'],
      ),
      infoSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}info_source'],
      ),
    );
  }

  @override
  $TabletsTable createAlias(String alias) {
    return $TabletsTable(attachedDatabase, alias);
  }
}

class Tablet extends DataClass implements Insertable<Tablet> {
  final int id;
  final int parentId;
  final String tabletName;
  final String dosageNote;
  final int pendingQuantity;
  final int dosePerIntake;
  final int lowStockThreshold;
  final String? purposeSummary;
  final String? usageInstructions;
  final String? infoSource;
  const Tablet({
    required this.id,
    required this.parentId,
    required this.tabletName,
    required this.dosageNote,
    required this.pendingQuantity,
    required this.dosePerIntake,
    required this.lowStockThreshold,
    this.purposeSummary,
    this.usageInstructions,
    this.infoSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['parent_id'] = Variable<int>(parentId);
    map['tablet_name'] = Variable<String>(tabletName);
    map['dosage_note'] = Variable<String>(dosageNote);
    map['pending_quantity'] = Variable<int>(pendingQuantity);
    map['dose_per_intake'] = Variable<int>(dosePerIntake);
    map['low_stock_threshold'] = Variable<int>(lowStockThreshold);
    if (!nullToAbsent || purposeSummary != null) {
      map['purpose_summary'] = Variable<String>(purposeSummary);
    }
    if (!nullToAbsent || usageInstructions != null) {
      map['usage_instructions'] = Variable<String>(usageInstructions);
    }
    if (!nullToAbsent || infoSource != null) {
      map['info_source'] = Variable<String>(infoSource);
    }
    return map;
  }

  TabletsCompanion toCompanion(bool nullToAbsent) {
    return TabletsCompanion(
      id: Value(id),
      parentId: Value(parentId),
      tabletName: Value(tabletName),
      dosageNote: Value(dosageNote),
      pendingQuantity: Value(pendingQuantity),
      dosePerIntake: Value(dosePerIntake),
      lowStockThreshold: Value(lowStockThreshold),
      purposeSummary: purposeSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(purposeSummary),
      usageInstructions: usageInstructions == null && nullToAbsent
          ? const Value.absent()
          : Value(usageInstructions),
      infoSource: infoSource == null && nullToAbsent
          ? const Value.absent()
          : Value(infoSource),
    );
  }

  factory Tablet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tablet(
      id: serializer.fromJson<int>(json['id']),
      parentId: serializer.fromJson<int>(json['parentId']),
      tabletName: serializer.fromJson<String>(json['tabletName']),
      dosageNote: serializer.fromJson<String>(json['dosageNote']),
      pendingQuantity: serializer.fromJson<int>(json['pendingQuantity']),
      dosePerIntake: serializer.fromJson<int>(json['dosePerIntake']),
      lowStockThreshold: serializer.fromJson<int>(json['lowStockThreshold']),
      purposeSummary: serializer.fromJson<String?>(json['purposeSummary']),
      usageInstructions: serializer.fromJson<String?>(
        json['usageInstructions'],
      ),
      infoSource: serializer.fromJson<String?>(json['infoSource']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parentId': serializer.toJson<int>(parentId),
      'tabletName': serializer.toJson<String>(tabletName),
      'dosageNote': serializer.toJson<String>(dosageNote),
      'pendingQuantity': serializer.toJson<int>(pendingQuantity),
      'dosePerIntake': serializer.toJson<int>(dosePerIntake),
      'lowStockThreshold': serializer.toJson<int>(lowStockThreshold),
      'purposeSummary': serializer.toJson<String?>(purposeSummary),
      'usageInstructions': serializer.toJson<String?>(usageInstructions),
      'infoSource': serializer.toJson<String?>(infoSource),
    };
  }

  Tablet copyWith({
    int? id,
    int? parentId,
    String? tabletName,
    String? dosageNote,
    int? pendingQuantity,
    int? dosePerIntake,
    int? lowStockThreshold,
    Value<String?> purposeSummary = const Value.absent(),
    Value<String?> usageInstructions = const Value.absent(),
    Value<String?> infoSource = const Value.absent(),
  }) => Tablet(
    id: id ?? this.id,
    parentId: parentId ?? this.parentId,
    tabletName: tabletName ?? this.tabletName,
    dosageNote: dosageNote ?? this.dosageNote,
    pendingQuantity: pendingQuantity ?? this.pendingQuantity,
    dosePerIntake: dosePerIntake ?? this.dosePerIntake,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    purposeSummary: purposeSummary.present
        ? purposeSummary.value
        : this.purposeSummary,
    usageInstructions: usageInstructions.present
        ? usageInstructions.value
        : this.usageInstructions,
    infoSource: infoSource.present ? infoSource.value : this.infoSource,
  );
  Tablet copyWithCompanion(TabletsCompanion data) {
    return Tablet(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      tabletName: data.tabletName.present
          ? data.tabletName.value
          : this.tabletName,
      dosageNote: data.dosageNote.present
          ? data.dosageNote.value
          : this.dosageNote,
      pendingQuantity: data.pendingQuantity.present
          ? data.pendingQuantity.value
          : this.pendingQuantity,
      dosePerIntake: data.dosePerIntake.present
          ? data.dosePerIntake.value
          : this.dosePerIntake,
      lowStockThreshold: data.lowStockThreshold.present
          ? data.lowStockThreshold.value
          : this.lowStockThreshold,
      purposeSummary: data.purposeSummary.present
          ? data.purposeSummary.value
          : this.purposeSummary,
      usageInstructions: data.usageInstructions.present
          ? data.usageInstructions.value
          : this.usageInstructions,
      infoSource: data.infoSource.present
          ? data.infoSource.value
          : this.infoSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tablet(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('tabletName: $tabletName, ')
          ..write('dosageNote: $dosageNote, ')
          ..write('pendingQuantity: $pendingQuantity, ')
          ..write('dosePerIntake: $dosePerIntake, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('purposeSummary: $purposeSummary, ')
          ..write('usageInstructions: $usageInstructions, ')
          ..write('infoSource: $infoSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentId,
    tabletName,
    dosageNote,
    pendingQuantity,
    dosePerIntake,
    lowStockThreshold,
    purposeSummary,
    usageInstructions,
    infoSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tablet &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.tabletName == this.tabletName &&
          other.dosageNote == this.dosageNote &&
          other.pendingQuantity == this.pendingQuantity &&
          other.dosePerIntake == this.dosePerIntake &&
          other.lowStockThreshold == this.lowStockThreshold &&
          other.purposeSummary == this.purposeSummary &&
          other.usageInstructions == this.usageInstructions &&
          other.infoSource == this.infoSource);
}

class TabletsCompanion extends UpdateCompanion<Tablet> {
  final Value<int> id;
  final Value<int> parentId;
  final Value<String> tabletName;
  final Value<String> dosageNote;
  final Value<int> pendingQuantity;
  final Value<int> dosePerIntake;
  final Value<int> lowStockThreshold;
  final Value<String?> purposeSummary;
  final Value<String?> usageInstructions;
  final Value<String?> infoSource;
  const TabletsCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.tabletName = const Value.absent(),
    this.dosageNote = const Value.absent(),
    this.pendingQuantity = const Value.absent(),
    this.dosePerIntake = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.purposeSummary = const Value.absent(),
    this.usageInstructions = const Value.absent(),
    this.infoSource = const Value.absent(),
  });
  TabletsCompanion.insert({
    this.id = const Value.absent(),
    required int parentId,
    required String tabletName,
    this.dosageNote = const Value.absent(),
    this.pendingQuantity = const Value.absent(),
    this.dosePerIntake = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.purposeSummary = const Value.absent(),
    this.usageInstructions = const Value.absent(),
    this.infoSource = const Value.absent(),
  }) : parentId = Value(parentId),
       tabletName = Value(tabletName);
  static Insertable<Tablet> custom({
    Expression<int>? id,
    Expression<int>? parentId,
    Expression<String>? tabletName,
    Expression<String>? dosageNote,
    Expression<int>? pendingQuantity,
    Expression<int>? dosePerIntake,
    Expression<int>? lowStockThreshold,
    Expression<String>? purposeSummary,
    Expression<String>? usageInstructions,
    Expression<String>? infoSource,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (tabletName != null) 'tablet_name': tabletName,
      if (dosageNote != null) 'dosage_note': dosageNote,
      if (pendingQuantity != null) 'pending_quantity': pendingQuantity,
      if (dosePerIntake != null) 'dose_per_intake': dosePerIntake,
      if (lowStockThreshold != null) 'low_stock_threshold': lowStockThreshold,
      if (purposeSummary != null) 'purpose_summary': purposeSummary,
      if (usageInstructions != null) 'usage_instructions': usageInstructions,
      if (infoSource != null) 'info_source': infoSource,
    });
  }

  TabletsCompanion copyWith({
    Value<int>? id,
    Value<int>? parentId,
    Value<String>? tabletName,
    Value<String>? dosageNote,
    Value<int>? pendingQuantity,
    Value<int>? dosePerIntake,
    Value<int>? lowStockThreshold,
    Value<String?>? purposeSummary,
    Value<String?>? usageInstructions,
    Value<String?>? infoSource,
  }) {
    return TabletsCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      tabletName: tabletName ?? this.tabletName,
      dosageNote: dosageNote ?? this.dosageNote,
      pendingQuantity: pendingQuantity ?? this.pendingQuantity,
      dosePerIntake: dosePerIntake ?? this.dosePerIntake,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      purposeSummary: purposeSummary ?? this.purposeSummary,
      usageInstructions: usageInstructions ?? this.usageInstructions,
      infoSource: infoSource ?? this.infoSource,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (tabletName.present) {
      map['tablet_name'] = Variable<String>(tabletName.value);
    }
    if (dosageNote.present) {
      map['dosage_note'] = Variable<String>(dosageNote.value);
    }
    if (pendingQuantity.present) {
      map['pending_quantity'] = Variable<int>(pendingQuantity.value);
    }
    if (dosePerIntake.present) {
      map['dose_per_intake'] = Variable<int>(dosePerIntake.value);
    }
    if (lowStockThreshold.present) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold.value);
    }
    if (purposeSummary.present) {
      map['purpose_summary'] = Variable<String>(purposeSummary.value);
    }
    if (usageInstructions.present) {
      map['usage_instructions'] = Variable<String>(usageInstructions.value);
    }
    if (infoSource.present) {
      map['info_source'] = Variable<String>(infoSource.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabletsCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('tabletName: $tabletName, ')
          ..write('dosageNote: $dosageNote, ')
          ..write('pendingQuantity: $pendingQuantity, ')
          ..write('dosePerIntake: $dosePerIntake, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('purposeSummary: $purposeSummary, ')
          ..write('usageInstructions: $usageInstructions, ')
          ..write('infoSource: $infoSource')
          ..write(')'))
        .toString();
  }
}

class $DoseSchedulesTable extends DoseSchedules
    with TableInfo<$DoseSchedulesTable, DoseSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoseSchedulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tabletIdMeta = const VerificationMeta(
    'tabletId',
  );
  @override
  late final GeneratedColumn<int> tabletId = GeneratedColumn<int>(
    'tablet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tablets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, tabletId, hour, minute, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dose_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoseSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tablet_id')) {
      context.handle(
        _tabletIdMeta,
        tabletId.isAcceptableOrUnknown(data['tablet_id']!, _tabletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tabletIdMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoseSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoseSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tabletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tablet_id'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $DoseSchedulesTable createAlias(String alias) {
    return $DoseSchedulesTable(attachedDatabase, alias);
  }
}

class DoseSchedule extends DataClass implements Insertable<DoseSchedule> {
  final int id;
  final int tabletId;
  final int hour;
  final int minute;
  final bool isActive;
  const DoseSchedule({
    required this.id,
    required this.tabletId,
    required this.hour,
    required this.minute,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tablet_id'] = Variable<int>(tabletId);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  DoseSchedulesCompanion toCompanion(bool nullToAbsent) {
    return DoseSchedulesCompanion(
      id: Value(id),
      tabletId: Value(tabletId),
      hour: Value(hour),
      minute: Value(minute),
      isActive: Value(isActive),
    );
  }

  factory DoseSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoseSchedule(
      id: serializer.fromJson<int>(json['id']),
      tabletId: serializer.fromJson<int>(json['tabletId']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabletId': serializer.toJson<int>(tabletId),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  DoseSchedule copyWith({
    int? id,
    int? tabletId,
    int? hour,
    int? minute,
    bool? isActive,
  }) => DoseSchedule(
    id: id ?? this.id,
    tabletId: tabletId ?? this.tabletId,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    isActive: isActive ?? this.isActive,
  );
  DoseSchedule copyWithCompanion(DoseSchedulesCompanion data) {
    return DoseSchedule(
      id: data.id.present ? data.id.value : this.id,
      tabletId: data.tabletId.present ? data.tabletId.value : this.tabletId,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoseSchedule(')
          ..write('id: $id, ')
          ..write('tabletId: $tabletId, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tabletId, hour, minute, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoseSchedule &&
          other.id == this.id &&
          other.tabletId == this.tabletId &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.isActive == this.isActive);
}

class DoseSchedulesCompanion extends UpdateCompanion<DoseSchedule> {
  final Value<int> id;
  final Value<int> tabletId;
  final Value<int> hour;
  final Value<int> minute;
  final Value<bool> isActive;
  const DoseSchedulesCompanion({
    this.id = const Value.absent(),
    this.tabletId = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  DoseSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int tabletId,
    required int hour,
    required int minute,
    this.isActive = const Value.absent(),
  }) : tabletId = Value(tabletId),
       hour = Value(hour),
       minute = Value(minute);
  static Insertable<DoseSchedule> custom({
    Expression<int>? id,
    Expression<int>? tabletId,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabletId != null) 'tablet_id': tabletId,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (isActive != null) 'is_active': isActive,
    });
  }

  DoseSchedulesCompanion copyWith({
    Value<int>? id,
    Value<int>? tabletId,
    Value<int>? hour,
    Value<int>? minute,
    Value<bool>? isActive,
  }) {
    return DoseSchedulesCompanion(
      id: id ?? this.id,
      tabletId: tabletId ?? this.tabletId,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabletId.present) {
      map['tablet_id'] = Variable<int>(tabletId.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoseSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('tabletId: $tabletId, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $DoseLogsTable extends DoseLogs with TableInfo<$DoseLogsTable, DoseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoseLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dose_schedules (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, scheduleId, dateKey, takenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dose_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scheduleId, dateKey},
  ];
  @override
  DoseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoseLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
    );
  }

  @override
  $DoseLogsTable createAlias(String alias) {
    return $DoseLogsTable(attachedDatabase, alias);
  }
}

class DoseLog extends DataClass implements Insertable<DoseLog> {
  final int id;
  final int scheduleId;
  final String dateKey;
  final DateTime takenAt;
  const DoseLog({
    required this.id,
    required this.scheduleId,
    required this.dateKey,
    required this.takenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['schedule_id'] = Variable<int>(scheduleId);
    map['date_key'] = Variable<String>(dateKey);
    map['taken_at'] = Variable<DateTime>(takenAt);
    return map;
  }

  DoseLogsCompanion toCompanion(bool nullToAbsent) {
    return DoseLogsCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      dateKey: Value(dateKey),
      takenAt: Value(takenAt),
    );
  }

  factory DoseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoseLog(
      id: serializer.fromJson<int>(json['id']),
      scheduleId: serializer.fromJson<int>(json['scheduleId']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scheduleId': serializer.toJson<int>(scheduleId),
      'dateKey': serializer.toJson<String>(dateKey),
      'takenAt': serializer.toJson<DateTime>(takenAt),
    };
  }

  DoseLog copyWith({
    int? id,
    int? scheduleId,
    String? dateKey,
    DateTime? takenAt,
  }) => DoseLog(
    id: id ?? this.id,
    scheduleId: scheduleId ?? this.scheduleId,
    dateKey: dateKey ?? this.dateKey,
    takenAt: takenAt ?? this.takenAt,
  );
  DoseLog copyWithCompanion(DoseLogsCompanion data) {
    return DoseLog(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoseLog(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('dateKey: $dateKey, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scheduleId, dateKey, takenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoseLog &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.dateKey == this.dateKey &&
          other.takenAt == this.takenAt);
}

class DoseLogsCompanion extends UpdateCompanion<DoseLog> {
  final Value<int> id;
  final Value<int> scheduleId;
  final Value<String> dateKey;
  final Value<DateTime> takenAt;
  const DoseLogsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.takenAt = const Value.absent(),
  });
  DoseLogsCompanion.insert({
    this.id = const Value.absent(),
    required int scheduleId,
    required String dateKey,
    required DateTime takenAt,
  }) : scheduleId = Value(scheduleId),
       dateKey = Value(dateKey),
       takenAt = Value(takenAt);
  static Insertable<DoseLog> custom({
    Expression<int>? id,
    Expression<int>? scheduleId,
    Expression<String>? dateKey,
    Expression<DateTime>? takenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (dateKey != null) 'date_key': dateKey,
      if (takenAt != null) 'taken_at': takenAt,
    });
  }

  DoseLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? scheduleId,
    Value<String>? dateKey,
    Value<DateTime>? takenAt,
  }) {
    return DoseLogsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      dateKey: dateKey ?? this.dateKey,
      takenAt: takenAt ?? this.takenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoseLogsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('dateKey: $dateKey, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }
}

class $MedicineCacheTable extends MedicineCache
    with TableInfo<$MedicineCacheTable, MedicineCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genericNameMeta = const VerificationMeta(
    'genericName',
  );
  @override
  late final GeneratedColumn<String> genericName = GeneratedColumn<String>(
    'generic_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandNameMeta = const VerificationMeta(
    'brandName',
  );
  @override
  late final GeneratedColumn<String> brandName = GeneratedColumn<String>(
    'brand_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _purposeSummaryMeta = const VerificationMeta(
    'purposeSummary',
  );
  @override
  late final GeneratedColumn<String> purposeSummary = GeneratedColumn<String>(
    'purpose_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _usageInstructionsMeta = const VerificationMeta(
    'usageInstructions',
  );
  @override
  late final GeneratedColumn<String> usageInstructions =
      GeneratedColumn<String>(
        'usage_instructions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _infoSourceMeta = const VerificationMeta(
    'infoSource',
  );
  @override
  late final GeneratedColumn<String> infoSource = GeneratedColumn<String>(
    'info_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('OpenFDA'),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    genericName,
    brandName,
    purposeSummary,
    usageInstructions,
    infoSource,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('generic_name')) {
      context.handle(
        _genericNameMeta,
        genericName.isAcceptableOrUnknown(
          data['generic_name']!,
          _genericNameMeta,
        ),
      );
    }
    if (data.containsKey('brand_name')) {
      context.handle(
        _brandNameMeta,
        brandName.isAcceptableOrUnknown(data['brand_name']!, _brandNameMeta),
      );
    }
    if (data.containsKey('purpose_summary')) {
      context.handle(
        _purposeSummaryMeta,
        purposeSummary.isAcceptableOrUnknown(
          data['purpose_summary']!,
          _purposeSummaryMeta,
        ),
      );
    }
    if (data.containsKey('usage_instructions')) {
      context.handle(
        _usageInstructionsMeta,
        usageInstructions.isAcceptableOrUnknown(
          data['usage_instructions']!,
          _usageInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('info_source')) {
      context.handle(
        _infoSourceMeta,
        infoSource.isAcceptableOrUnknown(data['info_source']!, _infoSourceMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  MedicineCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineCacheData(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      genericName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generic_name'],
      )!,
      brandName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand_name'],
      )!,
      purposeSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose_summary'],
      )!,
      usageInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_instructions'],
      )!,
      infoSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}info_source'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $MedicineCacheTable createAlias(String alias) {
    return $MedicineCacheTable(attachedDatabase, alias);
  }
}

class MedicineCacheData extends DataClass
    implements Insertable<MedicineCacheData> {
  final String cacheKey;
  final String genericName;
  final String brandName;
  final String purposeSummary;
  final String usageInstructions;
  final String infoSource;
  final DateTime cachedAt;
  const MedicineCacheData({
    required this.cacheKey,
    required this.genericName,
    required this.brandName,
    required this.purposeSummary,
    required this.usageInstructions,
    required this.infoSource,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['generic_name'] = Variable<String>(genericName);
    map['brand_name'] = Variable<String>(brandName);
    map['purpose_summary'] = Variable<String>(purposeSummary);
    map['usage_instructions'] = Variable<String>(usageInstructions);
    map['info_source'] = Variable<String>(infoSource);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  MedicineCacheCompanion toCompanion(bool nullToAbsent) {
    return MedicineCacheCompanion(
      cacheKey: Value(cacheKey),
      genericName: Value(genericName),
      brandName: Value(brandName),
      purposeSummary: Value(purposeSummary),
      usageInstructions: Value(usageInstructions),
      infoSource: Value(infoSource),
      cachedAt: Value(cachedAt),
    );
  }

  factory MedicineCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineCacheData(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      genericName: serializer.fromJson<String>(json['genericName']),
      brandName: serializer.fromJson<String>(json['brandName']),
      purposeSummary: serializer.fromJson<String>(json['purposeSummary']),
      usageInstructions: serializer.fromJson<String>(json['usageInstructions']),
      infoSource: serializer.fromJson<String>(json['infoSource']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'genericName': serializer.toJson<String>(genericName),
      'brandName': serializer.toJson<String>(brandName),
      'purposeSummary': serializer.toJson<String>(purposeSummary),
      'usageInstructions': serializer.toJson<String>(usageInstructions),
      'infoSource': serializer.toJson<String>(infoSource),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  MedicineCacheData copyWith({
    String? cacheKey,
    String? genericName,
    String? brandName,
    String? purposeSummary,
    String? usageInstructions,
    String? infoSource,
    DateTime? cachedAt,
  }) => MedicineCacheData(
    cacheKey: cacheKey ?? this.cacheKey,
    genericName: genericName ?? this.genericName,
    brandName: brandName ?? this.brandName,
    purposeSummary: purposeSummary ?? this.purposeSummary,
    usageInstructions: usageInstructions ?? this.usageInstructions,
    infoSource: infoSource ?? this.infoSource,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  MedicineCacheData copyWithCompanion(MedicineCacheCompanion data) {
    return MedicineCacheData(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      genericName: data.genericName.present
          ? data.genericName.value
          : this.genericName,
      brandName: data.brandName.present ? data.brandName.value : this.brandName,
      purposeSummary: data.purposeSummary.present
          ? data.purposeSummary.value
          : this.purposeSummary,
      usageInstructions: data.usageInstructions.present
          ? data.usageInstructions.value
          : this.usageInstructions,
      infoSource: data.infoSource.present
          ? data.infoSource.value
          : this.infoSource,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineCacheData(')
          ..write('cacheKey: $cacheKey, ')
          ..write('genericName: $genericName, ')
          ..write('brandName: $brandName, ')
          ..write('purposeSummary: $purposeSummary, ')
          ..write('usageInstructions: $usageInstructions, ')
          ..write('infoSource: $infoSource, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    genericName,
    brandName,
    purposeSummary,
    usageInstructions,
    infoSource,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineCacheData &&
          other.cacheKey == this.cacheKey &&
          other.genericName == this.genericName &&
          other.brandName == this.brandName &&
          other.purposeSummary == this.purposeSummary &&
          other.usageInstructions == this.usageInstructions &&
          other.infoSource == this.infoSource &&
          other.cachedAt == this.cachedAt);
}

class MedicineCacheCompanion extends UpdateCompanion<MedicineCacheData> {
  final Value<String> cacheKey;
  final Value<String> genericName;
  final Value<String> brandName;
  final Value<String> purposeSummary;
  final Value<String> usageInstructions;
  final Value<String> infoSource;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const MedicineCacheCompanion({
    this.cacheKey = const Value.absent(),
    this.genericName = const Value.absent(),
    this.brandName = const Value.absent(),
    this.purposeSummary = const Value.absent(),
    this.usageInstructions = const Value.absent(),
    this.infoSource = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicineCacheCompanion.insert({
    required String cacheKey,
    this.genericName = const Value.absent(),
    this.brandName = const Value.absent(),
    this.purposeSummary = const Value.absent(),
    this.usageInstructions = const Value.absent(),
    this.infoSource = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       cachedAt = Value(cachedAt);
  static Insertable<MedicineCacheData> custom({
    Expression<String>? cacheKey,
    Expression<String>? genericName,
    Expression<String>? brandName,
    Expression<String>? purposeSummary,
    Expression<String>? usageInstructions,
    Expression<String>? infoSource,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (genericName != null) 'generic_name': genericName,
      if (brandName != null) 'brand_name': brandName,
      if (purposeSummary != null) 'purpose_summary': purposeSummary,
      if (usageInstructions != null) 'usage_instructions': usageInstructions,
      if (infoSource != null) 'info_source': infoSource,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicineCacheCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? genericName,
    Value<String>? brandName,
    Value<String>? purposeSummary,
    Value<String>? usageInstructions,
    Value<String>? infoSource,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return MedicineCacheCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      genericName: genericName ?? this.genericName,
      brandName: brandName ?? this.brandName,
      purposeSummary: purposeSummary ?? this.purposeSummary,
      usageInstructions: usageInstructions ?? this.usageInstructions,
      infoSource: infoSource ?? this.infoSource,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (genericName.present) {
      map['generic_name'] = Variable<String>(genericName.value);
    }
    if (brandName.present) {
      map['brand_name'] = Variable<String>(brandName.value);
    }
    if (purposeSummary.present) {
      map['purpose_summary'] = Variable<String>(purposeSummary.value);
    }
    if (usageInstructions.present) {
      map['usage_instructions'] = Variable<String>(usageInstructions.value);
    }
    if (infoSource.present) {
      map['info_source'] = Variable<String>(infoSource.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineCacheCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('genericName: $genericName, ')
          ..write('brandName: $brandName, ')
          ..write('purposeSummary: $purposeSummary, ')
          ..write('usageInstructions: $usageInstructions, ')
          ..write('infoSource: $infoSource, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ParentsTable parents = $ParentsTable(this);
  late final $TabletsTable tablets = $TabletsTable(this);
  late final $DoseSchedulesTable doseSchedules = $DoseSchedulesTable(this);
  late final $DoseLogsTable doseLogs = $DoseLogsTable(this);
  late final $MedicineCacheTable medicineCache = $MedicineCacheTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    parents,
    tablets,
    doseSchedules,
    doseLogs,
    medicineCache,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tablets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tablets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dose_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dose_schedules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dose_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ParentsTableCreateCompanionBuilder = ParentsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> relationLabel,
  Value<int> sortOrder,
});
typedef $$ParentsTableUpdateCompanionBuilder = ParentsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> relationLabel,
  Value<int> sortOrder,
});

final class $$ParentsTableReferences
    extends BaseReferences<_$AppDatabase, $ParentsTable, Parent> {
  $$ParentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TabletsTable, List<Tablet>> _tabletsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tablets,
    aliasName: 'parents__id__tablets__parent_id',
  );

  $$TabletsTableProcessedTableManager get tabletsRefs {
    final manager = $$TabletsTableTableManager(
      $_db,
      $_db.tablets,
    ).filter((f) => f.parentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tabletsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ParentsTableFilterComposer
    extends Composer<_$AppDatabase, $ParentsTable> {
  $$ParentsTableFilterComposer({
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

  ColumnFilters<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tabletsRefs(
    Expression<bool> Function($$TabletsTableFilterComposer f) f,
  ) {
    final $$TabletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tablets,
      getReferencedColumn: (t) => t.parentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabletsTableFilterComposer(
            $db: $db,
            $table: $db.tablets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParentsTable> {
  $$ParentsTableOrderingComposer({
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

  ColumnOrderings<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParentsTable> {
  $$ParentsTableAnnotationComposer({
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

  GeneratedColumn<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> tabletsRefs<T extends Object>(
    Expression<T> Function($$TabletsTableAnnotationComposer a) f,
  ) {
    final $$TabletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tablets,
      getReferencedColumn: (t) => t.parentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabletsTableAnnotationComposer(
            $db: $db,
            $table: $db.tablets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParentsTable,
          Parent,
          $$ParentsTableFilterComposer,
          $$ParentsTableOrderingComposer,
          $$ParentsTableAnnotationComposer,
          $$ParentsTableCreateCompanionBuilder,
          $$ParentsTableUpdateCompanionBuilder,
          (Parent, $$ParentsTableReferences),
          Parent,
          PrefetchHooks Function({bool tabletsRefs})
        > {
  $$ParentsTableTableManager(_$AppDatabase db, $ParentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> relationLabel = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ParentsCompanion(
                id: id,
                name: name,
                relationLabel: relationLabel,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> relationLabel = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ParentsCompanion.insert(
                id: id,
                name: name,
                relationLabel: relationLabel,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParentsTable, Parent>(table),
                  $$ParentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tabletsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tabletsRefs) db.tablets],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tabletsRefs)
                    await $_getPrefetchedDataByColumns<
                      Parent,
                      $ParentsTable,
                      Tablet,
                      $TabletsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ParentsTableReferences
                          ._tabletsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ParentsTableReferences(db, table, p0).tabletsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'parent_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ParentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParentsTable,
      Parent,
      $$ParentsTableFilterComposer,
      $$ParentsTableOrderingComposer,
      $$ParentsTableAnnotationComposer,
      $$ParentsTableCreateCompanionBuilder,
      $$ParentsTableUpdateCompanionBuilder,
      (Parent, $$ParentsTableReferences),
      Parent,
      PrefetchHooks Function({bool tabletsRefs})
    >;
typedef $$TabletsTableCreateCompanionBuilder = TabletsCompanion Function({
  Value<int> id,
  required int parentId,
  required String tabletName,
  Value<String> dosageNote,
  Value<int> pendingQuantity,
  Value<int> dosePerIntake,
  Value<int> lowStockThreshold,
  Value<String?> purposeSummary,
  Value<String?> usageInstructions,
  Value<String?> infoSource,
});
typedef $$TabletsTableUpdateCompanionBuilder = TabletsCompanion Function({
  Value<int> id,
  Value<int> parentId,
  Value<String> tabletName,
  Value<String> dosageNote,
  Value<int> pendingQuantity,
  Value<int> dosePerIntake,
  Value<int> lowStockThreshold,
  Value<String?> purposeSummary,
  Value<String?> usageInstructions,
  Value<String?> infoSource,
});

final class $$TabletsTableReferences
    extends BaseReferences<_$AppDatabase, $TabletsTable, Tablet> {
  $$TabletsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParentsTable _parentIdTable(_$AppDatabase db) =>
      db.parents.createAlias('tablets__parent_id__parents__id');

  $$ParentsTableProcessedTableManager get parentId {
    final $_column = $_itemColumn<int>('parent_id')!;

    final manager = $$ParentsTableTableManager(
      $_db,
      $_db.parents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DoseSchedulesTable, List<DoseSchedule>>
  _doseSchedulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseSchedules,
    aliasName: 'tablets__id__dose_schedules__tablet_id',
  );

  $$DoseSchedulesTableProcessedTableManager get doseSchedulesRefs {
    final manager = $$DoseSchedulesTableTableManager(
      $_db,
      $_db.doseSchedules,
    ).filter((f) => f.tabletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseSchedulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TabletsTableFilterComposer
    extends Composer<_$AppDatabase, $TabletsTable> {
  $$TabletsTableFilterComposer({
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

  ColumnFilters<String> get tabletName => $composableBuilder(
    column: $table.tabletName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosageNote => $composableBuilder(
    column: $table.dosageNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pendingQuantity => $composableBuilder(
    column: $table.pendingQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dosePerIntake => $composableBuilder(
    column: $table.dosePerIntake,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => ColumnFilters(column),
  );

  $$ParentsTableFilterComposer get parentId {
    final $$ParentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.parents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParentsTableFilterComposer(
            $db: $db,
            $table: $db.parents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doseSchedulesRefs(
    Expression<bool> Function($$DoseSchedulesTableFilterComposer f) f,
  ) {
    final $$DoseSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSchedules,
      getReferencedColumn: (t) => t.tabletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.doseSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabletsTableOrderingComposer
    extends Composer<_$AppDatabase, $TabletsTable> {
  $$TabletsTableOrderingComposer({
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

  ColumnOrderings<String> get tabletName => $composableBuilder(
    column: $table.tabletName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosageNote => $composableBuilder(
    column: $table.dosageNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pendingQuantity => $composableBuilder(
    column: $table.pendingQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dosePerIntake => $composableBuilder(
    column: $table.dosePerIntake,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParentsTableOrderingComposer get parentId {
    final $$ParentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.parents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParentsTableOrderingComposer(
            $db: $db,
            $table: $db.parents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabletsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TabletsTable> {
  $$TabletsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabletName => $composableBuilder(
    column: $table.tabletName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dosageNote => $composableBuilder(
    column: $table.dosageNote,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pendingQuantity => $composableBuilder(
    column: $table.pendingQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dosePerIntake => $composableBuilder(
    column: $table.dosePerIntake,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => column,
  );

  $$ParentsTableAnnotationComposer get parentId {
    final $$ParentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.parents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParentsTableAnnotationComposer(
            $db: $db,
            $table: $db.parents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doseSchedulesRefs<T extends Object>(
    Expression<T> Function($$DoseSchedulesTableAnnotationComposer a) f,
  ) {
    final $$DoseSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseSchedules,
      getReferencedColumn: (t) => t.tabletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.doseSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabletsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TabletsTable,
          Tablet,
          $$TabletsTableFilterComposer,
          $$TabletsTableOrderingComposer,
          $$TabletsTableAnnotationComposer,
          $$TabletsTableCreateCompanionBuilder,
          $$TabletsTableUpdateCompanionBuilder,
          (Tablet, $$TabletsTableReferences),
          Tablet,
          PrefetchHooks Function({bool parentId, bool doseSchedulesRefs})
        > {
  $$TabletsTableTableManager(_$AppDatabase db, $TabletsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabletsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabletsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabletsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> parentId = const Value.absent(),
                Value<String> tabletName = const Value.absent(),
                Value<String> dosageNote = const Value.absent(),
                Value<int> pendingQuantity = const Value.absent(),
                Value<int> dosePerIntake = const Value.absent(),
                Value<int> lowStockThreshold = const Value.absent(),
                Value<String?> purposeSummary = const Value.absent(),
                Value<String?> usageInstructions = const Value.absent(),
                Value<String?> infoSource = const Value.absent(),
              }) => TabletsCompanion(
                id: id,
                parentId: parentId,
                tabletName: tabletName,
                dosageNote: dosageNote,
                pendingQuantity: pendingQuantity,
                dosePerIntake: dosePerIntake,
                lowStockThreshold: lowStockThreshold,
                purposeSummary: purposeSummary,
                usageInstructions: usageInstructions,
                infoSource: infoSource,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int parentId,
                required String tabletName,
                Value<String> dosageNote = const Value.absent(),
                Value<int> pendingQuantity = const Value.absent(),
                Value<int> dosePerIntake = const Value.absent(),
                Value<int> lowStockThreshold = const Value.absent(),
                Value<String?> purposeSummary = const Value.absent(),
                Value<String?> usageInstructions = const Value.absent(),
                Value<String?> infoSource = const Value.absent(),
              }) => TabletsCompanion.insert(
                id: id,
                parentId: parentId,
                tabletName: tabletName,
                dosageNote: dosageNote,
                pendingQuantity: pendingQuantity,
                dosePerIntake: dosePerIntake,
                lowStockThreshold: lowStockThreshold,
                purposeSummary: purposeSummary,
                usageInstructions: usageInstructions,
                infoSource: infoSource,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabletsTable, Tablet>(table),
                  $$TabletsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({parentId = false, doseSchedulesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (doseSchedulesRefs) db.doseSchedules,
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
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$TabletsTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$TabletsTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doseSchedulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Tablet,
                          $TabletsTable,
                          DoseSchedule,
                          $DoseSchedulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TabletsTableReferences
                              ._doseSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TabletsTableReferences(
                                db,
                                table,
                                p0,
                              ).doseSchedulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tablet_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TabletsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TabletsTable,
      Tablet,
      $$TabletsTableFilterComposer,
      $$TabletsTableOrderingComposer,
      $$TabletsTableAnnotationComposer,
      $$TabletsTableCreateCompanionBuilder,
      $$TabletsTableUpdateCompanionBuilder,
      (Tablet, $$TabletsTableReferences),
      Tablet,
      PrefetchHooks Function({bool parentId, bool doseSchedulesRefs})
    >;
typedef $$DoseSchedulesTableCreateCompanionBuilder =
    DoseSchedulesCompanion Function({
      Value<int> id,
      required int tabletId,
      required int hour,
      required int minute,
      Value<bool> isActive,
    });
typedef $$DoseSchedulesTableUpdateCompanionBuilder =
    DoseSchedulesCompanion Function({
      Value<int> id,
      Value<int> tabletId,
      Value<int> hour,
      Value<int> minute,
      Value<bool> isActive,
    });

final class $$DoseSchedulesTableReferences
    extends BaseReferences<_$AppDatabase, $DoseSchedulesTable, DoseSchedule> {
  $$DoseSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TabletsTable _tabletIdTable(_$AppDatabase db) =>
      db.tablets.createAlias('dose_schedules__tablet_id__tablets__id');

  $$TabletsTableProcessedTableManager get tabletId {
    final $_column = $_itemColumn<int>('tablet_id')!;

    final manager = $$TabletsTableTableManager(
      $_db,
      $_db.tablets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tabletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DoseLogsTable, List<DoseLog>> _doseLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.doseLogs,
    aliasName: 'dose_schedules__id__dose_logs__schedule_id',
  );

  $$DoseLogsTableProcessedTableManager get doseLogsRefs {
    final manager = $$DoseLogsTableTableManager(
      $_db,
      $_db.doseLogs,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DoseSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $DoseSchedulesTable> {
  $$DoseSchedulesTableFilterComposer({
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

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  $$TabletsTableFilterComposer get tabletId {
    final $$TabletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tabletId,
      referencedTable: $db.tablets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabletsTableFilterComposer(
            $db: $db,
            $table: $db.tablets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doseLogsRefs(
    Expression<bool> Function($$DoseLogsTableFilterComposer f) f,
  ) {
    final $$DoseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseLogsTableFilterComposer(
            $db: $db,
            $table: $db.doseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DoseSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $DoseSchedulesTable> {
  $$DoseSchedulesTableOrderingComposer({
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

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  $$TabletsTableOrderingComposer get tabletId {
    final $$TabletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tabletId,
      referencedTable: $db.tablets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabletsTableOrderingComposer(
            $db: $db,
            $table: $db.tablets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoseSchedulesTable> {
  $$DoseSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  $$TabletsTableAnnotationComposer get tabletId {
    final $$TabletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tabletId,
      referencedTable: $db.tablets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabletsTableAnnotationComposer(
            $db: $db,
            $table: $db.tablets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doseLogsRefs<T extends Object>(
    Expression<T> Function($$DoseLogsTableAnnotationComposer a) f,
  ) {
    final $$DoseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DoseSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoseSchedulesTable,
          DoseSchedule,
          $$DoseSchedulesTableFilterComposer,
          $$DoseSchedulesTableOrderingComposer,
          $$DoseSchedulesTableAnnotationComposer,
          $$DoseSchedulesTableCreateCompanionBuilder,
          $$DoseSchedulesTableUpdateCompanionBuilder,
          (DoseSchedule, $$DoseSchedulesTableReferences),
          DoseSchedule,
          PrefetchHooks Function({bool tabletId, bool doseLogsRefs})
        > {
  $$DoseSchedulesTableTableManager(_$AppDatabase db, $DoseSchedulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoseSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoseSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoseSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> tabletId = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => DoseSchedulesCompanion(
                id: id,
                tabletId: tabletId,
                hour: hour,
                minute: minute,
                isActive: isActive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int tabletId,
                required int hour,
                required int minute,
                Value<bool> isActive = const Value.absent(),
              }) => DoseSchedulesCompanion.insert(
                id: id,
                tabletId: tabletId,
                hour: hour,
                minute: minute,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoseSchedulesTable, DoseSchedule>(table),
                  $$DoseSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tabletId = false, doseLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (doseLogsRefs) db.doseLogs],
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
                    if (tabletId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tabletId,
                        referencedTable: $$DoseSchedulesTableReferences
                            ._tabletIdTable(db),
                        referencedColumn: $$DoseSchedulesTableReferences
                            ._tabletIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (doseLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      DoseSchedule,
                      $DoseSchedulesTable,
                      DoseLog,
                      $DoseLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DoseSchedulesTableReferences
                          ._doseLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DoseSchedulesTableReferences(
                            db,
                            table,
                            p0,
                          ).doseLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'schedule_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DoseSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoseSchedulesTable,
      DoseSchedule,
      $$DoseSchedulesTableFilterComposer,
      $$DoseSchedulesTableOrderingComposer,
      $$DoseSchedulesTableAnnotationComposer,
      $$DoseSchedulesTableCreateCompanionBuilder,
      $$DoseSchedulesTableUpdateCompanionBuilder,
      (DoseSchedule, $$DoseSchedulesTableReferences),
      DoseSchedule,
      PrefetchHooks Function({bool tabletId, bool doseLogsRefs})
    >;
typedef $$DoseLogsTableCreateCompanionBuilder = DoseLogsCompanion Function({
  Value<int> id,
  required int scheduleId,
  required String dateKey,
  required DateTime takenAt,
});
typedef $$DoseLogsTableUpdateCompanionBuilder = DoseLogsCompanion Function({
  Value<int> id,
  Value<int> scheduleId,
  Value<String> dateKey,
  Value<DateTime> takenAt,
});

final class $$DoseLogsTableReferences
    extends BaseReferences<_$AppDatabase, $DoseLogsTable, DoseLog> {
  $$DoseLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DoseSchedulesTable _scheduleIdTable(_$AppDatabase db) => db
      .doseSchedules
      .createAlias('dose_logs__schedule_id__dose_schedules__id');

  $$DoseSchedulesTableProcessedTableManager get scheduleId {
    final $_column = $_itemColumn<int>('schedule_id')!;

    final manager = $$DoseSchedulesTableTableManager(
      $_db,
      $_db.doseSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DoseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableFilterComposer({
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

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DoseSchedulesTableFilterComposer get scheduleId {
    final $$DoseSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.doseSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.doseSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableOrderingComposer({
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

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DoseSchedulesTableOrderingComposer get scheduleId {
    final $$DoseSchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.doseSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseSchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.doseSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  $$DoseSchedulesTableAnnotationComposer get scheduleId {
    final $$DoseSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.doseSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.doseSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoseLogsTable,
          DoseLog,
          $$DoseLogsTableFilterComposer,
          $$DoseLogsTableOrderingComposer,
          $$DoseLogsTableAnnotationComposer,
          $$DoseLogsTableCreateCompanionBuilder,
          $$DoseLogsTableUpdateCompanionBuilder,
          (DoseLog, $$DoseLogsTableReferences),
          DoseLog,
          PrefetchHooks Function({bool scheduleId})
        > {
  $$DoseLogsTableTableManager(_$AppDatabase db, $DoseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> scheduleId = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
              }) => DoseLogsCompanion(
                id: id,
                scheduleId: scheduleId,
                dateKey: dateKey,
                takenAt: takenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int scheduleId,
                required String dateKey,
                required DateTime takenAt,
              }) => DoseLogsCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                dateKey: dateKey,
                takenAt: takenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoseLogsTable, DoseLog>(table),
                  $$DoseLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleId = false}) {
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
                    if (scheduleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.scheduleId,
                        referencedTable: $$DoseLogsTableReferences
                            ._scheduleIdTable(db),
                        referencedColumn: $$DoseLogsTableReferences
                            ._scheduleIdTable(db)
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

typedef $$DoseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoseLogsTable,
      DoseLog,
      $$DoseLogsTableFilterComposer,
      $$DoseLogsTableOrderingComposer,
      $$DoseLogsTableAnnotationComposer,
      $$DoseLogsTableCreateCompanionBuilder,
      $$DoseLogsTableUpdateCompanionBuilder,
      (DoseLog, $$DoseLogsTableReferences),
      DoseLog,
      PrefetchHooks Function({bool scheduleId})
    >;
typedef $$MedicineCacheTableCreateCompanionBuilder =
    MedicineCacheCompanion Function({
      required String cacheKey,
      Value<String> genericName,
      Value<String> brandName,
      Value<String> purposeSummary,
      Value<String> usageInstructions,
      Value<String> infoSource,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$MedicineCacheTableUpdateCompanionBuilder =
    MedicineCacheCompanion Function({
      Value<String> cacheKey,
      Value<String> genericName,
      Value<String> brandName,
      Value<String> purposeSummary,
      Value<String> usageInstructions,
      Value<String> infoSource,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$MedicineCacheTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineCacheTable> {
  $$MedicineCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brandName => $composableBuilder(
    column: $table.brandName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicineCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineCacheTable> {
  $$MedicineCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brandName => $composableBuilder(
    column: $table.brandName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicineCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineCacheTable> {
  $$MedicineCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brandName =>
      $composableBuilder(column: $table.brandName, builder: (column) => column);

  GeneratedColumn<String> get purposeSummary => $composableBuilder(
    column: $table.purposeSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usageInstructions => $composableBuilder(
    column: $table.usageInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get infoSource => $composableBuilder(
    column: $table.infoSource,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$MedicineCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineCacheTable,
          MedicineCacheData,
          $$MedicineCacheTableFilterComposer,
          $$MedicineCacheTableOrderingComposer,
          $$MedicineCacheTableAnnotationComposer,
          $$MedicineCacheTableCreateCompanionBuilder,
          $$MedicineCacheTableUpdateCompanionBuilder,
          (
            MedicineCacheData,
            BaseReferences<
              _$AppDatabase,
              $MedicineCacheTable,
              MedicineCacheData
            >,
          ),
          MedicineCacheData,
          PrefetchHooks Function()
        > {
  $$MedicineCacheTableTableManager(_$AppDatabase db, $MedicineCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicineCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicineCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> genericName = const Value.absent(),
                Value<String> brandName = const Value.absent(),
                Value<String> purposeSummary = const Value.absent(),
                Value<String> usageInstructions = const Value.absent(),
                Value<String> infoSource = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicineCacheCompanion(
                cacheKey: cacheKey,
                genericName: genericName,
                brandName: brandName,
                purposeSummary: purposeSummary,
                usageInstructions: usageInstructions,
                infoSource: infoSource,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                Value<String> genericName = const Value.absent(),
                Value<String> brandName = const Value.absent(),
                Value<String> purposeSummary = const Value.absent(),
                Value<String> usageInstructions = const Value.absent(),
                Value<String> infoSource = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => MedicineCacheCompanion.insert(
                cacheKey: cacheKey,
                genericName: genericName,
                brandName: brandName,
                purposeSummary: purposeSummary,
                usageInstructions: usageInstructions,
                infoSource: infoSource,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicineCacheTable, MedicineCacheData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MedicineCacheTable,
                    MedicineCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicineCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineCacheTable,
      MedicineCacheData,
      $$MedicineCacheTableFilterComposer,
      $$MedicineCacheTableOrderingComposer,
      $$MedicineCacheTableAnnotationComposer,
      $$MedicineCacheTableCreateCompanionBuilder,
      $$MedicineCacheTableUpdateCompanionBuilder,
      (
        MedicineCacheData,
        BaseReferences<_$AppDatabase, $MedicineCacheTable, MedicineCacheData>,
      ),
      MedicineCacheData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ParentsTableTableManager get parents =>
      $$ParentsTableTableManager(_db, _db.parents);
  $$TabletsTableTableManager get tablets =>
      $$TabletsTableTableManager(_db, _db.tablets);
  $$DoseSchedulesTableTableManager get doseSchedules =>
      $$DoseSchedulesTableTableManager(_db, _db.doseSchedules);
  $$DoseLogsTableTableManager get doseLogs =>
      $$DoseLogsTableTableManager(_db, _db.doseLogs);
  $$MedicineCacheTableTableManager get medicineCache =>
      $$MedicineCacheTableTableManager(_db, _db.medicineCache);
}
