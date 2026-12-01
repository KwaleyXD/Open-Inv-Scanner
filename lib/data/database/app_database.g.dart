// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
mixin _$CountLineItemsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CountOrdersTable get countOrders => attachedDatabase.countOrders;
  $CountLineItemsTable get countLineItems => attachedDatabase.countLineItems;
  CountLineItemsDaoManager get managers => CountLineItemsDaoManager(this);
}

class CountLineItemsDaoManager {
  final _$CountLineItemsDaoMixin _db;
  CountLineItemsDaoManager(this._db);
  $$CountOrdersTableTableManager get countOrders =>
      $$CountOrdersTableTableManager(_db.attachedDatabase, _db.countOrders);
  $$CountLineItemsTableTableManager get countLineItems =>
      $$CountLineItemsTableTableManager(
        _db.attachedDatabase,
        _db.countLineItems,
      );
}

mixin _$CountOrdersDaoMixin on DatabaseAccessor<AppDatabase> {
  $CountOrdersTable get countOrders => attachedDatabase.countOrders;
  $CountLineItemsTable get countLineItems => attachedDatabase.countLineItems;
  CountOrdersDaoManager get managers => CountOrdersDaoManager(this);
}

class CountOrdersDaoManager {
  final _$CountOrdersDaoMixin _db;
  CountOrdersDaoManager(this._db);
  $$CountOrdersTableTableManager get countOrders =>
      $$CountOrdersTableTableManager(_db.attachedDatabase, _db.countOrders);
  $$CountLineItemsTableTableManager get countLineItems =>
      $$CountLineItemsTableTableManager(
        _db.attachedDatabase,
        _db.countLineItems,
      );
}

class $MasterItemsTable extends MasterItems
    with TableInfo<$MasterItemsTable, MasterItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MasterItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uomMeta = const VerificationMeta('uom');
  @override
  late final GeneratedColumn<String> uom = GeneratedColumn<String>(
    'uom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellingPriceCentsMeta = const VerificationMeta(
    'sellingPriceCents',
  );
  @override
  late final GeneratedColumn<int> sellingPriceCents = GeneratedColumn<int>(
    'selling_price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    barcode,
    productName,
    uom,
    sellingPriceCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'master_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MasterItem> instance, {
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
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('uom')) {
      context.handle(
        _uomMeta,
        uom.isAcceptableOrUnknown(data['uom']!, _uomMeta),
      );
    } else if (isInserting) {
      context.missing(_uomMeta);
    }
    if (data.containsKey('selling_price_cents')) {
      context.handle(
        _sellingPriceCentsMeta,
        sellingPriceCents.isAcceptableOrUnknown(
          data['selling_price_cents']!,
          _sellingPriceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sellingPriceCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  MasterItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MasterItem(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      uom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uom'],
      )!,
      sellingPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selling_price_cents'],
      )!,
    );
  }

  @override
  $MasterItemsTable createAlias(String alias) {
    return $MasterItemsTable(attachedDatabase, alias);
  }
}

class MasterItem extends DataClass implements Insertable<MasterItem> {
  final String barcode;
  final String productName;
  final String uom;
  final int sellingPriceCents;
  const MasterItem({
    required this.barcode,
    required this.productName,
    required this.uom,
    required this.sellingPriceCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['product_name'] = Variable<String>(productName);
    map['uom'] = Variable<String>(uom);
    map['selling_price_cents'] = Variable<int>(sellingPriceCents);
    return map;
  }

  MasterItemsCompanion toCompanion(bool nullToAbsent) {
    return MasterItemsCompanion(
      barcode: Value(barcode),
      productName: Value(productName),
      uom: Value(uom),
      sellingPriceCents: Value(sellingPriceCents),
    );
  }

  factory MasterItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MasterItem(
      barcode: serializer.fromJson<String>(json['barcode']),
      productName: serializer.fromJson<String>(json['productName']),
      uom: serializer.fromJson<String>(json['uom']),
      sellingPriceCents: serializer.fromJson<int>(json['sellingPriceCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'productName': serializer.toJson<String>(productName),
      'uom': serializer.toJson<String>(uom),
      'sellingPriceCents': serializer.toJson<int>(sellingPriceCents),
    };
  }

  MasterItem copyWith({
    String? barcode,
    String? productName,
    String? uom,
    int? sellingPriceCents,
  }) => MasterItem(
    barcode: barcode ?? this.barcode,
    productName: productName ?? this.productName,
    uom: uom ?? this.uom,
    sellingPriceCents: sellingPriceCents ?? this.sellingPriceCents,
  );
  MasterItem copyWithCompanion(MasterItemsCompanion data) {
    return MasterItem(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      uom: data.uom.present ? data.uom.value : this.uom,
      sellingPriceCents: data.sellingPriceCents.present
          ? data.sellingPriceCents.value
          : this.sellingPriceCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MasterItem(')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('uom: $uom, ')
          ..write('sellingPriceCents: $sellingPriceCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(barcode, productName, uom, sellingPriceCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MasterItem &&
          other.barcode == this.barcode &&
          other.productName == this.productName &&
          other.uom == this.uom &&
          other.sellingPriceCents == this.sellingPriceCents);
}

class MasterItemsCompanion extends UpdateCompanion<MasterItem> {
  final Value<String> barcode;
  final Value<String> productName;
  final Value<String> uom;
  final Value<int> sellingPriceCents;
  final Value<int> rowid;
  const MasterItemsCompanion({
    this.barcode = const Value.absent(),
    this.productName = const Value.absent(),
    this.uom = const Value.absent(),
    this.sellingPriceCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MasterItemsCompanion.insert({
    required String barcode,
    required String productName,
    required String uom,
    required int sellingPriceCents,
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       productName = Value(productName),
       uom = Value(uom),
       sellingPriceCents = Value(sellingPriceCents);
  static Insertable<MasterItem> custom({
    Expression<String>? barcode,
    Expression<String>? productName,
    Expression<String>? uom,
    Expression<int>? sellingPriceCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (productName != null) 'product_name': productName,
      if (uom != null) 'uom': uom,
      if (sellingPriceCents != null) 'selling_price_cents': sellingPriceCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MasterItemsCompanion copyWith({
    Value<String>? barcode,
    Value<String>? productName,
    Value<String>? uom,
    Value<int>? sellingPriceCents,
    Value<int>? rowid,
  }) {
    return MasterItemsCompanion(
      barcode: barcode ?? this.barcode,
      productName: productName ?? this.productName,
      uom: uom ?? this.uom,
      sellingPriceCents: sellingPriceCents ?? this.sellingPriceCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (uom.present) {
      map['uom'] = Variable<String>(uom.value);
    }
    if (sellingPriceCents.present) {
      map['selling_price_cents'] = Variable<int>(sellingPriceCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MasterItemsCompanion(')
          ..write('barcode: $barcode, ')
          ..write('productName: $productName, ')
          ..write('uom: $uom, ')
          ..write('sellingPriceCents: $sellingPriceCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CountOrdersTable extends CountOrders
    with TableInfo<$CountOrdersTable, CountOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountOrdersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countDateMeta = const VerificationMeta(
    'countDate',
  );
  @override
  late final GeneratedColumn<String> countDate = GeneratedColumn<String>(
    'count_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _counterNameMeta = const VerificationMeta(
    'counterName',
  );
  @override
  late final GeneratedColumn<String> counterName = GeneratedColumn<String>(
    'counter_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    title,
    countDate,
    location,
    counterName,
    isCompleted,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'count_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<CountOrder> instance, {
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
    if (data.containsKey('count_date')) {
      context.handle(
        _countDateMeta,
        countDate.isAcceptableOrUnknown(data['count_date']!, _countDateMeta),
      );
    } else if (isInserting) {
      context.missing(_countDateMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('counter_name')) {
      context.handle(
        _counterNameMeta,
        counterName.isAcceptableOrUnknown(
          data['counter_name']!,
          _counterNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_counterNameMeta);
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
  CountOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CountOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      countDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}count_date'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      counterName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counter_name'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CountOrdersTable createAlias(String alias) {
    return $CountOrdersTable(attachedDatabase, alias);
  }
}

class CountOrder extends DataClass implements Insertable<CountOrder> {
  final int id;
  final String title;
  final String countDate;
  final String location;
  final String counterName;
  final bool isCompleted;
  final DateTime createdAt;
  const CountOrder({
    required this.id,
    required this.title,
    required this.countDate,
    required this.location,
    required this.counterName,
    required this.isCompleted,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['count_date'] = Variable<String>(countDate);
    map['location'] = Variable<String>(location);
    map['counter_name'] = Variable<String>(counterName);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CountOrdersCompanion toCompanion(bool nullToAbsent) {
    return CountOrdersCompanion(
      id: Value(id),
      title: Value(title),
      countDate: Value(countDate),
      location: Value(location),
      counterName: Value(counterName),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
    );
  }

  factory CountOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CountOrder(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      countDate: serializer.fromJson<String>(json['countDate']),
      location: serializer.fromJson<String>(json['location']),
      counterName: serializer.fromJson<String>(json['counterName']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'countDate': serializer.toJson<String>(countDate),
      'location': serializer.toJson<String>(location),
      'counterName': serializer.toJson<String>(counterName),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CountOrder copyWith({
    int? id,
    String? title,
    String? countDate,
    String? location,
    String? counterName,
    bool? isCompleted,
    DateTime? createdAt,
  }) => CountOrder(
    id: id ?? this.id,
    title: title ?? this.title,
    countDate: countDate ?? this.countDate,
    location: location ?? this.location,
    counterName: counterName ?? this.counterName,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt ?? this.createdAt,
  );
  CountOrder copyWithCompanion(CountOrdersCompanion data) {
    return CountOrder(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      countDate: data.countDate.present ? data.countDate.value : this.countDate,
      location: data.location.present ? data.location.value : this.location,
      counterName: data.counterName.present
          ? data.counterName.value
          : this.counterName,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CountOrder(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('countDate: $countDate, ')
          ..write('location: $location, ')
          ..write('counterName: $counterName, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    countDate,
    location,
    counterName,
    isCompleted,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CountOrder &&
          other.id == this.id &&
          other.title == this.title &&
          other.countDate == this.countDate &&
          other.location == this.location &&
          other.counterName == this.counterName &&
          other.isCompleted == this.isCompleted &&
          other.createdAt == this.createdAt);
}

class CountOrdersCompanion extends UpdateCompanion<CountOrder> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> countDate;
  final Value<String> location;
  final Value<String> counterName;
  final Value<bool> isCompleted;
  final Value<DateTime> createdAt;
  const CountOrdersCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.countDate = const Value.absent(),
    this.location = const Value.absent(),
    this.counterName = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CountOrdersCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String countDate,
    required String location,
    required String counterName,
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       countDate = Value(countDate),
       location = Value(location),
       counterName = Value(counterName);
  static Insertable<CountOrder> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? countDate,
    Expression<String>? location,
    Expression<String>? counterName,
    Expression<bool>? isCompleted,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (countDate != null) 'count_date': countDate,
      if (location != null) 'location': location,
      if (counterName != null) 'counter_name': counterName,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CountOrdersCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? countDate,
    Value<String>? location,
    Value<String>? counterName,
    Value<bool>? isCompleted,
    Value<DateTime>? createdAt,
  }) {
    return CountOrdersCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      countDate: countDate ?? this.countDate,
      location: location ?? this.location,
      counterName: counterName ?? this.counterName,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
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
    if (countDate.present) {
      map['count_date'] = Variable<String>(countDate.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (counterName.present) {
      map['counter_name'] = Variable<String>(counterName.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountOrdersCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('countDate: $countDate, ')
          ..write('location: $location, ')
          ..write('counterName: $counterName, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CountLineItemsTable extends CountLineItems
    with TableInfo<$CountLineItemsTable, CountLineItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountLineItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES count_orders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sheetIndexMeta = const VerificationMeta(
    'sheetIndex',
  );
  @override
  late final GeneratedColumn<int> sheetIndex = GeneratedColumn<int>(
    'sheet_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeInchesMeta = const VerificationMeta(
    'sizeInches',
  );
  @override
  late final GeneratedColumn<int> sizeInches = GeneratedColumn<int>(
    'size_inches',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedQtyMeta = const VerificationMeta(
    'expectedQty',
  );
  @override
  late final GeneratedColumn<int> expectedQty = GeneratedColumn<int>(
    'expected_qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualQtyMeta = const VerificationMeta(
    'actualQty',
  );
  @override
  late final GeneratedColumn<int> actualQty = GeneratedColumn<int>(
    'actual_qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastScannedAtMeta = const VerificationMeta(
    'lastScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScannedAt =
      GeneratedColumn<DateTime>(
        'last_scanned_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    sheetIndex,
    barcode,
    sku,
    description,
    categoryCode,
    categoryName,
    sizeInches,
    expectedQty,
    unitPriceCents,
    actualQty,
    lastScannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'count_line_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CountLineItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('sheet_index')) {
      context.handle(
        _sheetIndexMeta,
        sheetIndex.isAcceptableOrUnknown(data['sheet_index']!, _sheetIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_sheetIndexMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('size_inches')) {
      context.handle(
        _sizeInchesMeta,
        sizeInches.isAcceptableOrUnknown(data['size_inches']!, _sizeInchesMeta),
      );
    }
    if (data.containsKey('expected_qty')) {
      context.handle(
        _expectedQtyMeta,
        expectedQty.isAcceptableOrUnknown(
          data['expected_qty']!,
          _expectedQtyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedQtyMeta);
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('actual_qty')) {
      context.handle(
        _actualQtyMeta,
        actualQty.isAcceptableOrUnknown(data['actual_qty']!, _actualQtyMeta),
      );
    }
    if (data.containsKey('last_scanned_at')) {
      context.handle(
        _lastScannedAtMeta,
        lastScannedAt.isAcceptableOrUnknown(
          data['last_scanned_at']!,
          _lastScannedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CountLineItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CountLineItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      )!,
      sheetIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sheet_index'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      ),
      sizeInches: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_inches'],
      ),
      expectedQty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_qty'],
      )!,
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      ),
      actualQty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_qty'],
      )!,
      lastScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scanned_at'],
      ),
    );
  }

  @override
  $CountLineItemsTable createAlias(String alias) {
    return $CountLineItemsTable(attachedDatabase, alias);
  }
}

class CountLineItem extends DataClass implements Insertable<CountLineItem> {
  final int id;
  final int orderId;
  final int sheetIndex;
  final String? barcode;
  final String sku;
  final String description;
  final String? categoryCode;
  final String? categoryName;
  final int? sizeInches;
  final int expectedQty;
  final int? unitPriceCents;
  final int actualQty;
  final DateTime? lastScannedAt;
  const CountLineItem({
    required this.id,
    required this.orderId,
    required this.sheetIndex,
    this.barcode,
    required this.sku,
    required this.description,
    this.categoryCode,
    this.categoryName,
    this.sizeInches,
    required this.expectedQty,
    this.unitPriceCents,
    required this.actualQty,
    this.lastScannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['order_id'] = Variable<int>(orderId);
    map['sheet_index'] = Variable<int>(sheetIndex);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['sku'] = Variable<String>(sku);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<String>(categoryCode);
    }
    if (!nullToAbsent || categoryName != null) {
      map['category_name'] = Variable<String>(categoryName);
    }
    if (!nullToAbsent || sizeInches != null) {
      map['size_inches'] = Variable<int>(sizeInches);
    }
    map['expected_qty'] = Variable<int>(expectedQty);
    if (!nullToAbsent || unitPriceCents != null) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents);
    }
    map['actual_qty'] = Variable<int>(actualQty);
    if (!nullToAbsent || lastScannedAt != null) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt);
    }
    return map;
  }

  CountLineItemsCompanion toCompanion(bool nullToAbsent) {
    return CountLineItemsCompanion(
      id: Value(id),
      orderId: Value(orderId),
      sheetIndex: Value(sheetIndex),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      sku: Value(sku),
      description: Value(description),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      categoryName: categoryName == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryName),
      sizeInches: sizeInches == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeInches),
      expectedQty: Value(expectedQty),
      unitPriceCents: unitPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPriceCents),
      actualQty: Value(actualQty),
      lastScannedAt: lastScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScannedAt),
    );
  }

  factory CountLineItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CountLineItem(
      id: serializer.fromJson<int>(json['id']),
      orderId: serializer.fromJson<int>(json['orderId']),
      sheetIndex: serializer.fromJson<int>(json['sheetIndex']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      sku: serializer.fromJson<String>(json['sku']),
      description: serializer.fromJson<String>(json['description']),
      categoryCode: serializer.fromJson<String?>(json['categoryCode']),
      categoryName: serializer.fromJson<String?>(json['categoryName']),
      sizeInches: serializer.fromJson<int?>(json['sizeInches']),
      expectedQty: serializer.fromJson<int>(json['expectedQty']),
      unitPriceCents: serializer.fromJson<int?>(json['unitPriceCents']),
      actualQty: serializer.fromJson<int>(json['actualQty']),
      lastScannedAt: serializer.fromJson<DateTime?>(json['lastScannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderId': serializer.toJson<int>(orderId),
      'sheetIndex': serializer.toJson<int>(sheetIndex),
      'barcode': serializer.toJson<String?>(barcode),
      'sku': serializer.toJson<String>(sku),
      'description': serializer.toJson<String>(description),
      'categoryCode': serializer.toJson<String?>(categoryCode),
      'categoryName': serializer.toJson<String?>(categoryName),
      'sizeInches': serializer.toJson<int?>(sizeInches),
      'expectedQty': serializer.toJson<int>(expectedQty),
      'unitPriceCents': serializer.toJson<int?>(unitPriceCents),
      'actualQty': serializer.toJson<int>(actualQty),
      'lastScannedAt': serializer.toJson<DateTime?>(lastScannedAt),
    };
  }

  CountLineItem copyWith({
    int? id,
    int? orderId,
    int? sheetIndex,
    Value<String?> barcode = const Value.absent(),
    String? sku,
    String? description,
    Value<String?> categoryCode = const Value.absent(),
    Value<String?> categoryName = const Value.absent(),
    Value<int?> sizeInches = const Value.absent(),
    int? expectedQty,
    Value<int?> unitPriceCents = const Value.absent(),
    int? actualQty,
    Value<DateTime?> lastScannedAt = const Value.absent(),
  }) => CountLineItem(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    sheetIndex: sheetIndex ?? this.sheetIndex,
    barcode: barcode.present ? barcode.value : this.barcode,
    sku: sku ?? this.sku,
    description: description ?? this.description,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    categoryName: categoryName.present ? categoryName.value : this.categoryName,
    sizeInches: sizeInches.present ? sizeInches.value : this.sizeInches,
    expectedQty: expectedQty ?? this.expectedQty,
    unitPriceCents: unitPriceCents.present
        ? unitPriceCents.value
        : this.unitPriceCents,
    actualQty: actualQty ?? this.actualQty,
    lastScannedAt: lastScannedAt.present
        ? lastScannedAt.value
        : this.lastScannedAt,
  );
  CountLineItem copyWithCompanion(CountLineItemsCompanion data) {
    return CountLineItem(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      sheetIndex: data.sheetIndex.present
          ? data.sheetIndex.value
          : this.sheetIndex,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      sku: data.sku.present ? data.sku.value : this.sku,
      description: data.description.present
          ? data.description.value
          : this.description,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      sizeInches: data.sizeInches.present
          ? data.sizeInches.value
          : this.sizeInches,
      expectedQty: data.expectedQty.present
          ? data.expectedQty.value
          : this.expectedQty,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
      actualQty: data.actualQty.present ? data.actualQty.value : this.actualQty,
      lastScannedAt: data.lastScannedAt.present
          ? data.lastScannedAt.value
          : this.lastScannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CountLineItem(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('sheetIndex: $sheetIndex, ')
          ..write('barcode: $barcode, ')
          ..write('sku: $sku, ')
          ..write('description: $description, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('categoryName: $categoryName, ')
          ..write('sizeInches: $sizeInches, ')
          ..write('expectedQty: $expectedQty, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('actualQty: $actualQty, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    sheetIndex,
    barcode,
    sku,
    description,
    categoryCode,
    categoryName,
    sizeInches,
    expectedQty,
    unitPriceCents,
    actualQty,
    lastScannedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CountLineItem &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.sheetIndex == this.sheetIndex &&
          other.barcode == this.barcode &&
          other.sku == this.sku &&
          other.description == this.description &&
          other.categoryCode == this.categoryCode &&
          other.categoryName == this.categoryName &&
          other.sizeInches == this.sizeInches &&
          other.expectedQty == this.expectedQty &&
          other.unitPriceCents == this.unitPriceCents &&
          other.actualQty == this.actualQty &&
          other.lastScannedAt == this.lastScannedAt);
}

class CountLineItemsCompanion extends UpdateCompanion<CountLineItem> {
  final Value<int> id;
  final Value<int> orderId;
  final Value<int> sheetIndex;
  final Value<String?> barcode;
  final Value<String> sku;
  final Value<String> description;
  final Value<String?> categoryCode;
  final Value<String?> categoryName;
  final Value<int?> sizeInches;
  final Value<int> expectedQty;
  final Value<int?> unitPriceCents;
  final Value<int> actualQty;
  final Value<DateTime?> lastScannedAt;
  const CountLineItemsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.sheetIndex = const Value.absent(),
    this.barcode = const Value.absent(),
    this.sku = const Value.absent(),
    this.description = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.sizeInches = const Value.absent(),
    this.expectedQty = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.actualQty = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  });
  CountLineItemsCompanion.insert({
    this.id = const Value.absent(),
    required int orderId,
    required int sheetIndex,
    this.barcode = const Value.absent(),
    required String sku,
    required String description,
    this.categoryCode = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.sizeInches = const Value.absent(),
    required int expectedQty,
    this.unitPriceCents = const Value.absent(),
    this.actualQty = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
  }) : orderId = Value(orderId),
       sheetIndex = Value(sheetIndex),
       sku = Value(sku),
       description = Value(description),
       expectedQty = Value(expectedQty);
  static Insertable<CountLineItem> custom({
    Expression<int>? id,
    Expression<int>? orderId,
    Expression<int>? sheetIndex,
    Expression<String>? barcode,
    Expression<String>? sku,
    Expression<String>? description,
    Expression<String>? categoryCode,
    Expression<String>? categoryName,
    Expression<int>? sizeInches,
    Expression<int>? expectedQty,
    Expression<int>? unitPriceCents,
    Expression<int>? actualQty,
    Expression<DateTime>? lastScannedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (sheetIndex != null) 'sheet_index': sheetIndex,
      if (barcode != null) 'barcode': barcode,
      if (sku != null) 'sku': sku,
      if (description != null) 'description': description,
      if (categoryCode != null) 'category_code': categoryCode,
      if (categoryName != null) 'category_name': categoryName,
      if (sizeInches != null) 'size_inches': sizeInches,
      if (expectedQty != null) 'expected_qty': expectedQty,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (actualQty != null) 'actual_qty': actualQty,
      if (lastScannedAt != null) 'last_scanned_at': lastScannedAt,
    });
  }

  CountLineItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? orderId,
    Value<int>? sheetIndex,
    Value<String?>? barcode,
    Value<String>? sku,
    Value<String>? description,
    Value<String?>? categoryCode,
    Value<String?>? categoryName,
    Value<int?>? sizeInches,
    Value<int>? expectedQty,
    Value<int?>? unitPriceCents,
    Value<int>? actualQty,
    Value<DateTime?>? lastScannedAt,
  }) {
    return CountLineItemsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      sheetIndex: sheetIndex ?? this.sheetIndex,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      description: description ?? this.description,
      categoryCode: categoryCode ?? this.categoryCode,
      categoryName: categoryName ?? this.categoryName,
      sizeInches: sizeInches ?? this.sizeInches,
      expectedQty: expectedQty ?? this.expectedQty,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      actualQty: actualQty ?? this.actualQty,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (sheetIndex.present) {
      map['sheet_index'] = Variable<int>(sheetIndex.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (sizeInches.present) {
      map['size_inches'] = Variable<int>(sizeInches.value);
    }
    if (expectedQty.present) {
      map['expected_qty'] = Variable<int>(expectedQty.value);
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (actualQty.present) {
      map['actual_qty'] = Variable<int>(actualQty.value);
    }
    if (lastScannedAt.present) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountLineItemsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('sheetIndex: $sheetIndex, ')
          ..write('barcode: $barcode, ')
          ..write('sku: $sku, ')
          ..write('description: $description, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('categoryName: $categoryName, ')
          ..write('sizeInches: $sizeInches, ')
          ..write('expectedQty: $expectedQty, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('actualQty: $actualQty, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MasterItemsTable masterItems = $MasterItemsTable(this);
  late final $CountOrdersTable countOrders = $CountOrdersTable(this);
  late final $CountLineItemsTable countLineItems = $CountLineItemsTable(this);
  late final Index idxCountLineItemsBarcode = Index(
    'idx_count_line_items_barcode',
    'CREATE INDEX idx_count_line_items_barcode ON count_line_items (barcode)',
  );
  late final Index idxCountLineItemsOrderId = Index(
    'idx_count_line_items_order_id',
    'CREATE INDEX idx_count_line_items_order_id ON count_line_items (order_id)',
  );
  late final CountLineItemsDao countLineItemsDao = CountLineItemsDao(
    this as AppDatabase,
  );
  late final CountOrdersDao countOrdersDao = CountOrdersDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    masterItems,
    countOrders,
    countLineItems,
    idxCountLineItemsBarcode,
    idxCountLineItemsOrderId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'count_orders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('count_line_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MasterItemsTableCreateCompanionBuilder =
    MasterItemsCompanion Function({
      required String barcode,
      required String productName,
      required String uom,
      required int sellingPriceCents,
      Value<int> rowid,
    });
typedef $$MasterItemsTableUpdateCompanionBuilder =
    MasterItemsCompanion Function({
      Value<String> barcode,
      Value<String> productName,
      Value<String> uom,
      Value<int> sellingPriceCents,
      Value<int> rowid,
    });

class $$MasterItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MasterItemsTable> {
  $$MasterItemsTableFilterComposer({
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

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellingPriceCents => $composableBuilder(
    column: $table.sellingPriceCents,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MasterItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MasterItemsTable> {
  $$MasterItemsTableOrderingComposer({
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

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uom => $composableBuilder(
    column: $table.uom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellingPriceCents => $composableBuilder(
    column: $table.sellingPriceCents,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MasterItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MasterItemsTable> {
  $$MasterItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uom =>
      $composableBuilder(column: $table.uom, builder: (column) => column);

  GeneratedColumn<int> get sellingPriceCents => $composableBuilder(
    column: $table.sellingPriceCents,
    builder: (column) => column,
  );
}

class $$MasterItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MasterItemsTable,
          MasterItem,
          $$MasterItemsTableFilterComposer,
          $$MasterItemsTableOrderingComposer,
          $$MasterItemsTableAnnotationComposer,
          $$MasterItemsTableCreateCompanionBuilder,
          $$MasterItemsTableUpdateCompanionBuilder,
          (
            MasterItem,
            BaseReferences<_$AppDatabase, $MasterItemsTable, MasterItem>,
          ),
          MasterItem,
          PrefetchHooks Function()
        > {
  $$MasterItemsTableTableManager(_$AppDatabase db, $MasterItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MasterItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MasterItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MasterItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> uom = const Value.absent(),
                Value<int> sellingPriceCents = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MasterItemsCompanion(
                barcode: barcode,
                productName: productName,
                uom: uom,
                sellingPriceCents: sellingPriceCents,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                required String productName,
                required String uom,
                required int sellingPriceCents,
                Value<int> rowid = const Value.absent(),
              }) => MasterItemsCompanion.insert(
                barcode: barcode,
                productName: productName,
                uom: uom,
                sellingPriceCents: sellingPriceCents,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MasterItemsTable, MasterItem>(table),
                  BaseReferences<_$AppDatabase, $MasterItemsTable, MasterItem>(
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

typedef $$MasterItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MasterItemsTable,
      MasterItem,
      $$MasterItemsTableFilterComposer,
      $$MasterItemsTableOrderingComposer,
      $$MasterItemsTableAnnotationComposer,
      $$MasterItemsTableCreateCompanionBuilder,
      $$MasterItemsTableUpdateCompanionBuilder,
      (
        MasterItem,
        BaseReferences<_$AppDatabase, $MasterItemsTable, MasterItem>,
      ),
      MasterItem,
      PrefetchHooks Function()
    >;
typedef $$CountOrdersTableCreateCompanionBuilder =
    CountOrdersCompanion Function({
      Value<int> id,
      required String title,
      required String countDate,
      required String location,
      required String counterName,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
    });
typedef $$CountOrdersTableUpdateCompanionBuilder =
    CountOrdersCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> countDate,
      Value<String> location,
      Value<String> counterName,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
    });

final class $$CountOrdersTableReferences
    extends BaseReferences<_$AppDatabase, $CountOrdersTable, CountOrder> {
  $$CountOrdersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CountLineItemsTable, List<CountLineItem>>
  _countLineItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.countLineItems,
    aliasName: 'count_orders__id__count_line_items__order_id',
  );

  $$CountLineItemsTableProcessedTableManager get countLineItemsRefs {
    final manager = $$CountLineItemsTableTableManager(
      $_db,
      $_db.countLineItems,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_countLineItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CountOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $CountOrdersTable> {
  $$CountOrdersTableFilterComposer({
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

  ColumnFilters<String> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterName => $composableBuilder(
    column: $table.counterName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> countLineItemsRefs(
    Expression<bool> Function($$CountLineItemsTableFilterComposer f) f,
  ) {
    final $$CountLineItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countLineItems,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountLineItemsTableFilterComposer(
            $db: $db,
            $table: $db.countLineItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CountOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $CountOrdersTable> {
  $$CountOrdersTableOrderingComposer({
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

  ColumnOrderings<String> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterName => $composableBuilder(
    column: $table.counterName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CountOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountOrdersTable> {
  $$CountOrdersTableAnnotationComposer({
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

  GeneratedColumn<String> get countDate =>
      $composableBuilder(column: $table.countDate, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get counterName => $composableBuilder(
    column: $table.counterName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> countLineItemsRefs<T extends Object>(
    Expression<T> Function($$CountLineItemsTableAnnotationComposer a) f,
  ) {
    final $$CountLineItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countLineItems,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountLineItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.countLineItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CountOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountOrdersTable,
          CountOrder,
          $$CountOrdersTableFilterComposer,
          $$CountOrdersTableOrderingComposer,
          $$CountOrdersTableAnnotationComposer,
          $$CountOrdersTableCreateCompanionBuilder,
          $$CountOrdersTableUpdateCompanionBuilder,
          (CountOrder, $$CountOrdersTableReferences),
          CountOrder,
          PrefetchHooks Function({bool countLineItemsRefs})
        > {
  $$CountOrdersTableTableManager(_$AppDatabase db, $CountOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> countDate = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> counterName = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CountOrdersCompanion(
                id: id,
                title: title,
                countDate: countDate,
                location: location,
                counterName: counterName,
                isCompleted: isCompleted,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String countDate,
                required String location,
                required String counterName,
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CountOrdersCompanion.insert(
                id: id,
                title: title,
                countDate: countDate,
                location: location,
                counterName: counterName,
                isCompleted: isCompleted,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CountOrdersTable, CountOrder>(table),
                  $$CountOrdersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({countLineItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (countLineItemsRefs) db.countLineItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (countLineItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      CountOrder,
                      $CountOrdersTable,
                      CountLineItem,
                      $CountLineItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CountOrdersTableReferences
                          ._countLineItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CountOrdersTableReferences(
                            db,
                            table,
                            p0,
                          ).countLineItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CountOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountOrdersTable,
      CountOrder,
      $$CountOrdersTableFilterComposer,
      $$CountOrdersTableOrderingComposer,
      $$CountOrdersTableAnnotationComposer,
      $$CountOrdersTableCreateCompanionBuilder,
      $$CountOrdersTableUpdateCompanionBuilder,
      (CountOrder, $$CountOrdersTableReferences),
      CountOrder,
      PrefetchHooks Function({bool countLineItemsRefs})
    >;
typedef $$CountLineItemsTableCreateCompanionBuilder =
    CountLineItemsCompanion Function({
      Value<int> id,
      required int orderId,
      required int sheetIndex,
      Value<String?> barcode,
      required String sku,
      required String description,
      Value<String?> categoryCode,
      Value<String?> categoryName,
      Value<int?> sizeInches,
      required int expectedQty,
      Value<int?> unitPriceCents,
      Value<int> actualQty,
      Value<DateTime?> lastScannedAt,
    });
typedef $$CountLineItemsTableUpdateCompanionBuilder =
    CountLineItemsCompanion Function({
      Value<int> id,
      Value<int> orderId,
      Value<int> sheetIndex,
      Value<String?> barcode,
      Value<String> sku,
      Value<String> description,
      Value<String?> categoryCode,
      Value<String?> categoryName,
      Value<int?> sizeInches,
      Value<int> expectedQty,
      Value<int?> unitPriceCents,
      Value<int> actualQty,
      Value<DateTime?> lastScannedAt,
    });

final class $$CountLineItemsTableReferences
    extends BaseReferences<_$AppDatabase, $CountLineItemsTable, CountLineItem> {
  $$CountLineItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CountOrdersTable _orderIdTable(_$AppDatabase db) => db.countOrders
      .createAlias('count_line_items__order_id__count_orders__id');

  $$CountOrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<int>('order_id')!;

    final manager = $$CountOrdersTableTableManager(
      $_db,
      $_db.countOrders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CountLineItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CountLineItemsTable> {
  $$CountLineItemsTableFilterComposer({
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

  ColumnFilters<int> get sheetIndex => $composableBuilder(
    column: $table.sheetIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeInches => $composableBuilder(
    column: $table.sizeInches,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualQty => $composableBuilder(
    column: $table.actualQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CountOrdersTableFilterComposer get orderId {
    final $$CountOrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.countOrders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountOrdersTableFilterComposer(
            $db: $db,
            $table: $db.countOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountLineItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CountLineItemsTable> {
  $$CountLineItemsTableOrderingComposer({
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

  ColumnOrderings<int> get sheetIndex => $composableBuilder(
    column: $table.sheetIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeInches => $composableBuilder(
    column: $table.sizeInches,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualQty => $composableBuilder(
    column: $table.actualQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CountOrdersTableOrderingComposer get orderId {
    final $$CountOrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.countOrders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountOrdersTableOrderingComposer(
            $db: $db,
            $table: $db.countOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountLineItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountLineItemsTable> {
  $$CountLineItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sheetIndex => $composableBuilder(
    column: $table.sheetIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeInches => $composableBuilder(
    column: $table.sizeInches,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedQty => $composableBuilder(
    column: $table.expectedQty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualQty =>
      $composableBuilder(column: $table.actualQty, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => column,
  );

  $$CountOrdersTableAnnotationComposer get orderId {
    final $$CountOrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.countOrders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountOrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.countOrders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountLineItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountLineItemsTable,
          CountLineItem,
          $$CountLineItemsTableFilterComposer,
          $$CountLineItemsTableOrderingComposer,
          $$CountLineItemsTableAnnotationComposer,
          $$CountLineItemsTableCreateCompanionBuilder,
          $$CountLineItemsTableUpdateCompanionBuilder,
          (CountLineItem, $$CountLineItemsTableReferences),
          CountLineItem,
          PrefetchHooks Function({bool orderId})
        > {
  $$CountLineItemsTableTableManager(
    _$AppDatabase db,
    $CountLineItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountLineItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountLineItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountLineItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> orderId = const Value.absent(),
                Value<int> sheetIndex = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> categoryCode = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<int?> sizeInches = const Value.absent(),
                Value<int> expectedQty = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int> actualQty = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => CountLineItemsCompanion(
                id: id,
                orderId: orderId,
                sheetIndex: sheetIndex,
                barcode: barcode,
                sku: sku,
                description: description,
                categoryCode: categoryCode,
                categoryName: categoryName,
                sizeInches: sizeInches,
                expectedQty: expectedQty,
                unitPriceCents: unitPriceCents,
                actualQty: actualQty,
                lastScannedAt: lastScannedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int orderId,
                required int sheetIndex,
                Value<String?> barcode = const Value.absent(),
                required String sku,
                required String description,
                Value<String?> categoryCode = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<int?> sizeInches = const Value.absent(),
                required int expectedQty,
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int> actualQty = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
              }) => CountLineItemsCompanion.insert(
                id: id,
                orderId: orderId,
                sheetIndex: sheetIndex,
                barcode: barcode,
                sku: sku,
                description: description,
                categoryCode: categoryCode,
                categoryName: categoryName,
                sizeInches: sizeInches,
                expectedQty: expectedQty,
                unitPriceCents: unitPriceCents,
                actualQty: actualQty,
                lastScannedAt: lastScannedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CountLineItemsTable, CountLineItem>(table),
                  $$CountLineItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({orderId = false}) {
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
                    if (orderId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.orderId,
                        referencedTable: $$CountLineItemsTableReferences
                            ._orderIdTable(db),
                        referencedColumn: $$CountLineItemsTableReferences
                            ._orderIdTable(db)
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

typedef $$CountLineItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountLineItemsTable,
      CountLineItem,
      $$CountLineItemsTableFilterComposer,
      $$CountLineItemsTableOrderingComposer,
      $$CountLineItemsTableAnnotationComposer,
      $$CountLineItemsTableCreateCompanionBuilder,
      $$CountLineItemsTableUpdateCompanionBuilder,
      (CountLineItem, $$CountLineItemsTableReferences),
      CountLineItem,
      PrefetchHooks Function({bool orderId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MasterItemsTableTableManager get masterItems =>
      $$MasterItemsTableTableManager(_db, _db.masterItems);
  $$CountOrdersTableTableManager get countOrders =>
      $$CountOrdersTableTableManager(_db, _db.countOrders);
  $$CountLineItemsTableTableManager get countLineItems =>
      $$CountLineItemsTableTableManager(_db, _db.countLineItems);
}
