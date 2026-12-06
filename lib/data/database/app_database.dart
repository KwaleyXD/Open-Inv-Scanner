import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/barcode.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

enum LineItemStatusFilter { all, uncounted, under, over, matched }

enum LineItemSort {
  sheetIndexAsc,
  sizeInchesAsc,
  sizeInchesDesc,
  discrepanciesFirst,
  lastScannedDesc,
}

class LineItemQuery {
  const LineItemQuery({
    this.status = LineItemStatusFilter.all,
    this.categoryName,
    this.sizeInches,
    this.searchText,
    this.sort = LineItemSort.sheetIndexAsc,
  });

  final LineItemStatusFilter status;
  final String? categoryName;
  final int? sizeInches;
  final String? searchText;
  final LineItemSort sort;

  /// Nullable fields take a getter so they can be cleared, e.g.
  /// `copyWith(categoryName: () => null)`.
  LineItemQuery copyWith({
    LineItemStatusFilter? status,
    String? Function()? categoryName,
    int? Function()? sizeInches,
    String? Function()? searchText,
    LineItemSort? sort,
  }) => LineItemQuery(
    status: status ?? this.status,
    categoryName: categoryName != null ? categoryName() : this.categoryName,
    sizeInches: sizeInches != null ? sizeInches() : this.sizeInches,
    searchText: searchText != null ? searchText() : this.searchText,
    sort: sort ?? this.sort,
  );

  bool get hasFilters =>
      status != LineItemStatusFilter.all ||
      categoryName != null ||
      sizeInches != null;
}

/// Progress over all lines of an order, or of one size group.
class CountProgress {
  const CountProgress({
    required this.countedSkus,
    required this.totalSkus,
    required this.scannedUnits,
    required this.expectedUnits,
  });

  static const empty = CountProgress(
    countedSkus: 0,
    totalSkus: 0,
    scannedUnits: 0,
    expectedUnits: 0,
  );

  /// Lines with `actualQty > 0`.
  final int countedSkus;
  final int totalSkus;
  final int scannedUnits;
  final int expectedUnits;
}

@DriftAccessor(tables: [CountLineItems])
class CountLineItemsDao extends DatabaseAccessor<AppDatabase>
    with _$CountLineItemsDaoMixin {
  CountLineItemsDao(super.attachedDatabase);

  Future<List<CountLineItem>> getLineItems(
    int orderId, [
    LineItemQuery query = const LineItemQuery(),
  ]) => _buildQuery(orderId, query).get();

  Stream<List<CountLineItem>> watchLineItems(
    int orderId, [
    LineItemQuery query = const LineItemQuery(),
  ]) => _buildQuery(orderId, query).watch();

  Future<List<String>> getDistinctCategoryNames(int orderId) =>
      _distinctCategoryNames(orderId).get();

  Stream<List<String>> watchDistinctCategoryNames(int orderId) =>
      _distinctCategoryNames(orderId).watch();

  Future<List<int>> getDistinctSizeInches(int orderId) =>
      _distinctSizeInches(orderId).get();

  Stream<List<int>> watchDistinctSizeInches(int orderId) =>
      _distinctSizeInches(orderId).watch();

  Stream<CountProgress> watchProgress(int orderId) {
    final p = _ProgressColumns(countLineItems);
    final query = selectOnly(countLineItems)
      ..addColumns(p.columns)
      ..where(countLineItems.orderId.equals(orderId));
    return query.watchSingle().map(p.read);
  }

  /// Progress per distinct `sizeInches`, smallest first.
  Stream<Map<int, CountProgress>> watchSizeProgress(int orderId) {
    final size = countLineItems.sizeInches;
    final p = _ProgressColumns(countLineItems);
    final query = selectOnly(countLineItems)
      ..addColumns([size, ...p.columns])
      ..where(countLineItems.orderId.equals(orderId) & size.isNotNull())
      ..groupBy([size])
      ..orderBy([OrderingTerm.asc(size)]);
    return query.watch().map(
      (rows) => {for (final row in rows) row.read(size)!: p.read(row)},
    );
  }

  /// Sets [qty] (clamped to 0) and stamps `lastScannedAt`.
  Future<void> setActualQty(int lineId, int qty) {
    return (update(countLineItems)..where((t) => t.id.equals(lineId))).write(
      CountLineItemsCompanion(
        actualQty: Value(qty < 0 ? 0 : qty),
        lastScannedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Atomically adds [delta]; a no-op if the result would be negative.
  Future<void> adjustActualQty(int lineId, int delta) {
    final t = countLineItems;
    final next = t.actualQty + Variable(delta);
    return (update(
      t,
    )..where((t) => t.id.equals(lineId) & next.isBiggerOrEqualValue(0))).write(
      CountLineItemsCompanion.custom(
        actualQty: next,
        lastScannedAt: Variable(DateTime.now()),
      ),
    );
  }

  /// Adds one unit to the line with [barcode], or returns `null` if the
  /// order has no such line. When a barcode appears on several lines, the
  /// first one (in sheet order) that is not yet full is counted. Lines without
  /// a barcode can be scanned by their exact product code (SKU).
  Future<CountLineItem?> scanBarcode(int orderId, String barcode) {
    return transaction(() async {
      final t = countLineItems;
      final code = barcode.trim();
      final aliases = await _catalogAliases({code});
      final line =
          await (select(t)
                ..where((t) => t.orderId.equals(orderId))
                ..where(
                  (t) =>
                      _scanCodeCondition(t, aliases[code]!, skuCodes: {code}),
                )
                ..orderBy([
                  (t) =>
                      OrderingTerm.desc(t.barcode.isIn(barcodeVariants(code))),
                  (t) => OrderingTerm.desc(
                    t.actualQty.isSmallerThan(t.expectedQty),
                  ),
                  (t) => OrderingTerm.asc(t.sheetIndex),
                  (t) => OrderingTerm.asc(t.id),
                ])
                ..limit(1))
              .getSingleOrNull();
      if (line == null) return null;
      await adjustActualQty(line.id, 1);
      return (select(t)..where((t) => t.id.equals(line.id))).getSingle();
    });
  }

  Expression<bool> _scanCodeCondition(
    $CountLineItemsTable t,
    Iterable<String> codes, {
    required Iterable<String> skuCodes,
  }) =>
      t.barcode.isIn(codes.expand(barcodeVariants).toSet()) |
      ((t.barcode.isNull() | t.barcode.equals('')) & t.sku.isIn(skuCodes));

  Future<Map<String, Set<String>>> _catalogAliases(Set<String> codes) async {
    final db = attachedDatabase;
    final masters = await db.findMasterItemsByBarcodes(codes);
    final names = masters.values
        .map((m) => m.productName)
        .where((name) => name.isNotEmpty)
        .toSet();
    final aliases = <String, Set<String>>{};
    final nameList = names.toList();
    for (var i = 0; i < nameList.length; i += 500) {
      final chunk = nameList.sublist(i, (i + 500).clamp(0, nameList.length));
      final rows = await (db.select(
        db.masterItems,
      )..where((m) => m.productName.isIn(chunk))).get();
      for (final row in rows) {
        aliases.putIfAbsent(row.productName, () => {}).add(row.barcode);
      }
    }
    return {
      for (final code in codes)
        code: {code, ...?aliases[masters[code]?.productName]},
    };
  }

  /// Applies several scans in one transaction, e.g. from a photo.
  /// [counts] maps barcode to the number of units seen. Unknown barcodes
  /// are skipped. Returns the updated lines.
  Future<List<CountLineItem>> scanBarcodes(
    int orderId,
    Map<String, int> counts,
  ) {
    return transaction(() async {
      final updated = <int, CountLineItem>{};
      for (final MapEntry(key: code, value: n) in counts.entries) {
        for (var i = 0; i < n; i++) {
          final line = await scanBarcode(orderId, code);
          if (line == null) break;
          updated[line.id] = line;
        }
      }
      return updated.values.toList();
    });
  }

  /// First line in sheet order for each barcode found in the order.
  Future<Map<String, CountLineItem>> findLinesByBarcodes(
    int orderId,
    Iterable<String> barcodes,
  ) async {
    final codes = barcodes.map((b) => b.trim()).toSet();
    if (codes.isEmpty) return {};
    final aliases = await _catalogAliases(codes);
    final rows =
        await (select(countLineItems)
              ..where(
                (t) =>
                    t.orderId.equals(orderId) &
                    _scanCodeCondition(
                      t,
                      aliases.values.expand((v) => v),
                      skuCodes: codes,
                    ),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.sheetIndex),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    final result = <String, CountLineItem>{};
    for (final code in codes) {
      final variants = aliases[code]!.expand(barcodeVariants).toSet();
      final match =
          rows
              .where((r) => barcodeVariants(code).contains(r.barcode))
              .firstOrNull ??
          rows.where((r) => variants.contains(r.barcode)).firstOrNull ??
          rows
              .where(
                (r) =>
                    (r.barcode == null || r.barcode!.isEmpty) && r.sku == code,
              )
              .firstOrNull;
      if (match != null) result[code] = match;
    }
    return result;
  }

  Selectable<String> _distinctCategoryNames(int orderId) {
    final col = countLineItems.categoryName;
    return (selectOnly(countLineItems, distinct: true)
          ..addColumns([col])
          ..where(countLineItems.orderId.equals(orderId) & col.isNotNull())
          ..orderBy([OrderingTerm.asc(col)]))
        .map((row) => row.read(col)!);
  }

  Selectable<int> _distinctSizeInches(int orderId) {
    final col = countLineItems.sizeInches;
    return (selectOnly(countLineItems, distinct: true)
          ..addColumns([col])
          ..where(countLineItems.orderId.equals(orderId) & col.isNotNull())
          ..orderBy([OrderingTerm.asc(col)]))
        .map((row) => row.read(col)!);
  }

  SimpleSelectStatement<$CountLineItemsTable, CountLineItem> _buildQuery(
    int orderId,
    LineItemQuery query,
  ) {
    final categoryName = query.categoryName;
    final sizeInches = query.sizeInches;
    return select(countLineItems)
      ..where(
        (t) => Expression.and([
          t.orderId.equals(orderId),
          ?_statusCondition(t, query.status),
          if (categoryName != null) t.categoryName.equals(categoryName),
          if (sizeInches != null) t.sizeInches.equals(sizeInches),
          ?_searchCondition(t, query.searchText),
        ]),
      )
      ..orderBy(_ordering(query.sort));
  }

  static Expression<bool>? _statusCondition(
    $CountLineItemsTable t,
    LineItemStatusFilter status,
  ) {
    return switch (status) {
      LineItemStatusFilter.all => null,
      LineItemStatusFilter.uncounted => t.actualQty.equals(0),
      LineItemStatusFilter.under =>
        t.actualQty.isBiggerThanValue(0) &
            t.actualQty.isSmallerThan(t.expectedQty),
      LineItemStatusFilter.over => t.actualQty.isBiggerThan(t.expectedQty),
      LineItemStatusFilter.matched => t.actualQty.equalsExp(t.expectedQty),
    };
  }

  static Expression<bool>? _searchCondition(
    $CountLineItemsTable t,
    String? searchText,
  ) {
    final text = searchText?.trim();
    if (text == null || text.isEmpty) return null;

    // Escape LIKE wildcards so user input is matched literally.
    final escaped = text
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final pattern = '%$escaped%';
    return t.barcode.like(pattern, escapeChar: r'\') |
        t.sku.like(pattern, escapeChar: r'\') |
        t.description.like(pattern, escapeChar: r'\');
  }

  static List<OrderClauseGenerator<$CountLineItemsTable>> _ordering(
    LineItemSort sort,
  ) {
    OrderingTerm bySheet($CountLineItemsTable t) =>
        OrderingTerm.asc(t.sheetIndex);
    OrderingTerm byId($CountLineItemsTable t) => OrderingTerm.asc(t.id);

    return switch (sort) {
      LineItemSort.sheetIndexAsc => [bySheet, byId],
      LineItemSort.sizeInchesAsc => [
        (t) => OrderingTerm.asc(t.sizeInches, nulls: NullsOrder.last),
        bySheet,
        byId,
      ],
      LineItemSort.sizeInchesDesc => [
        (t) => OrderingTerm.desc(t.sizeInches, nulls: NullsOrder.last),
        bySheet,
        byId,
      ],
      LineItemSort.discrepanciesFirst => [
        // Mismatched rows (false) sort before matched rows (true),
        // then by largest absolute variance.
        (t) => OrderingTerm.asc(t.actualQty.equalsExp(t.expectedQty)),
        (t) => OrderingTerm.desc((t.actualQty - t.expectedQty).abs()),
        bySheet,
        byId,
      ],
      LineItemSort.lastScannedDesc => [
        (t) => OrderingTerm.desc(t.lastScannedAt, nulls: NullsOrder.last),
        bySheet,
        byId,
      ],
    };
  }
}

class _ProgressColumns {
  _ProgressColumns($CountLineItemsTable t)
    : countedSkus = t.id.count(filter: t.actualQty.isBiggerThanValue(0)),
      totalSkus = t.id.count(),
      scannedUnits = t.actualQty.sum(),
      expectedUnits = t.expectedQty.sum();

  final Expression<int> countedSkus;
  final Expression<int> totalSkus;
  final Expression<int> scannedUnits;
  final Expression<int> expectedUnits;

  List<Expression<Object>> get columns => [
    countedSkus,
    totalSkus,
    scannedUnits,
    expectedUnits,
  ];

  CountProgress read(TypedResult row) => CountProgress(
    countedSkus: row.read(countedSkus) ?? 0,
    totalSkus: row.read(totalSkus) ?? 0,
    scannedUnits: row.read(scannedUnits) ?? 0,
    expectedUnits: row.read(expectedUnits) ?? 0,
  );
}

class CountOrderSummary {
  const CountOrderSummary({
    required this.order,
    required this.totalSkus,
    required this.countedSkus,
    required this.scannedUnits,
    required this.expectedUnits,
  });

  final CountOrder order;
  final int totalSkus;

  /// Lines with `actualQty > 0`.
  final int countedSkus;
  final int scannedUnits;
  final int expectedUnits;
}

@DriftAccessor(tables: [CountOrders, CountLineItems])
class CountOrdersDao extends DatabaseAccessor<AppDatabase>
    with _$CountOrdersDaoMixin {
  CountOrdersDao(super.attachedDatabase);

  /// Newest first, with aggregated progress for each order.
  Stream<List<CountOrderSummary>> watchOrderSummaries() =>
      _orderSummaries().watch();

  Future<List<CountOrderSummary>> getOrderSummaries() =>
      _orderSummaries().get();

  Selectable<CountOrderSummary> _orderSummaries() {
    final li = countLineItems;
    final totalSkus = li.id.count();
    final countedSkus = li.id.count(filter: li.actualQty.isBiggerThanValue(0));
    final scannedUnits = li.actualQty.sum();
    final expectedUnits = li.expectedQty.sum();

    final query =
        select(countOrders)
            .join([leftOuterJoin(li, li.orderId.equalsExp(countOrders.id))])
          ..addColumns([totalSkus, countedSkus, scannedUnits, expectedUnits])
          ..groupBy([countOrders.id])
          ..orderBy([
            OrderingTerm.desc(countOrders.createdAt),
            OrderingTerm.desc(countOrders.id),
          ]);

    return query.map(
      (row) => CountOrderSummary(
        order: row.readTable(countOrders),
        totalSkus: row.read(totalSkus) ?? 0,
        countedSkus: row.read(countedSkus) ?? 0,
        scannedUnits: row.read(scannedUnits) ?? 0,
        expectedUnits: row.read(expectedUnits) ?? 0,
      ),
    );
  }

  Future<CountOrder?> getLatestOrder() {
    return (select(countOrders)
          ..orderBy([
            (o) => OrderingTerm.desc(o.createdAt),
            (o) => OrderingTerm.desc(o.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> updateDetails(
    int orderId, {
    required String title,
    required String countDate,
    required String location,
    required String counterName,
  }) {
    return (update(countOrders)..where((o) => o.id.equals(orderId))).write(
      CountOrdersCompanion(
        title: Value(title),
        countDate: Value(countDate),
        location: Value(location),
        counterName: Value(counterName),
      ),
    );
  }

  Future<void> setCompleted(int orderId, {bool completed = true}) {
    return (update(countOrders)..where((o) => o.id.equals(orderId))).write(
      CountOrdersCompanion(isCompleted: Value(completed)),
    );
  }

  /// Line items are removed by the `ON DELETE CASCADE` foreign key.
  Future<void> deleteOrder(int orderId) {
    return (delete(countOrders)..where((o) => o.id.equals(orderId))).go();
  }
}

@DriftDatabase(
  tables: [MasterItems, CountOrders, CountLineItems],
  daos: [CountLineItemsDao, CountOrdersDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(countLineItems, countLineItems.unitPriceCents);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Keyed by the requested barcode, retaining UPC/EAN spelling in the sheet.
  Future<Map<String, MasterItem>> findMasterItemsByBarcodes(
    Iterable<String> barcodes,
  ) async {
    final codes = barcodes.toSet();
    final variants = codes.expand(barcodeVariants).toSet().toList();
    final found = <String, MasterItem>{};
    for (var i = 0; i < variants.length; i += 500) {
      final chunk = variants.sublist(i, (i + 500).clamp(0, variants.length));
      final rows = await (select(
        masterItems,
      )..where((m) => m.barcode.isIn(chunk))).get();
      for (final row in rows) {
        found[row.barcode] = row;
      }
    }
    return {
      for (final code in codes)
        code: ?barcodeVariants(code).map((v) => found[v]).nonNulls.firstOrNull,
    };
  }

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'inventory_scanner.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
