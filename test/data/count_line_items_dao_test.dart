import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/data/database/app_database.dart';

void main() {
  late AppDatabase db;
  late CountLineItemsDao dao;
  late int orderId;

  CountLineItemsCompanion item(
    int sheet,
    String sku, {
    String? barcode,
    String? category,
    int? size,
    int expected = 5,
    int actual = 0,
    DateTime? scannedAt,
  }) => CountLineItemsCompanion.insert(
    orderId: orderId,
    sheetIndex: sheet,
    sku: sku,
    description: 'Desc $sku',
    barcode: Value(barcode),
    categoryName: Value(category),
    sizeInches: Value(size),
    expectedQty: expected,
    actualQty: Value(actual),
    lastScannedAt: Value(scannedAt),
  );

  List<String> skus(List<CountLineItem> rows) => [for (final r in rows) r.sku];

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.countLineItemsDao;
    orderId = await db
        .into(db.countOrders)
        .insert(
          CountOrdersCompanion.insert(
            title: 'T',
            countDate: '2026-11-30',
            location: 'L',
            counterName: 'C',
          ),
        );
    await db.batch(
      (b) => b.insertAll(db.countLineItems, [
        item(1, 'A', category: 'Tyres', size: 15, actual: 0),
        item(
          2,
          'B_X',
          category: 'Tyres',
          size: 17,
          actual: 3,
          scannedAt: DateTime(2026, 1, 1),
        ),
        item(
          3,
          'C',
          category: 'Rims',
          size: 15,
          actual: 5,
          scannedAt: DateTime(2026, 1, 3),
        ),
        item(
          4,
          'D',
          barcode: '600123',
          actual: 9,
          scannedAt: DateTime(2026, 1, 2),
        ),
      ]),
    );
  });

  tearDown(() => db.close());

  test('status filters', () async {
    Future<List<String>> by(LineItemStatusFilter s) async =>
        skus(await dao.getLineItems(orderId, LineItemQuery(status: s)));
    expect(await by(LineItemStatusFilter.all), ['A', 'B_X', 'C', 'D']);
    expect(await by(LineItemStatusFilter.uncounted), ['A']);
    expect(await by(LineItemStatusFilter.under), ['B_X']);
    expect(await by(LineItemStatusFilter.over), ['D']);
    expect(await by(LineItemStatusFilter.matched), ['C']);
  });

  test('category, size and escaped search filters', () async {
    expect(
      skus(
        await dao.getLineItems(
          orderId,
          const LineItemQuery(categoryName: 'Tyres', sizeInches: 15),
        ),
      ),
      ['A'],
    );
    expect(
      skus(
        await dao.getLineItems(
          orderId,
          const LineItemQuery(searchText: '0012'),
        ),
      ),
      ['D'],
    );
    // '_' must be literal, not a single-char wildcard.
    expect(
      skus(
        await dao.getLineItems(orderId, const LineItemQuery(searchText: 'B_')),
      ),
      ['B_X'],
    );
  });

  test('sort options', () async {
    Future<List<String>> by(LineItemSort s) async =>
        skus(await dao.getLineItems(orderId, LineItemQuery(sort: s)));
    expect(await by(LineItemSort.sizeInchesAsc), ['A', 'C', 'B_X', 'D']);
    expect(await by(LineItemSort.sizeInchesDesc), ['B_X', 'A', 'C', 'D']);
    expect(await by(LineItemSort.discrepanciesFirst), ['A', 'D', 'B_X', 'C']);
    expect(await by(LineItemSort.lastScannedDesc), ['C', 'D', 'B_X', 'A']);
  });

  test('distinct helpers and cascade delete', () async {
    expect(await dao.getDistinctCategoryNames(orderId), ['Rims', 'Tyres']);
    expect(await dao.getDistinctSizeInches(orderId), [15, 17]);

    await (db.delete(db.countOrders)..where((o) => o.id.equals(orderId))).go();
    expect(await db.select(db.countLineItems).get(), isEmpty);
  });

  test('progress overall and per size', () async {
    final p = await dao.watchProgress(orderId).first;
    expect(
      [p.countedSkus, p.totalSkus, p.scannedUnits, p.expectedUnits],
      [3, 4, 17, 20],
    );
    final sizes = await dao.watchSizeProgress(orderId).first;
    expect(sizes.keys, [15, 17]);
    expect([sizes[15]!.countedSkus, sizes[15]!.totalSkus], [1, 2]);
    expect([sizes[17]!.countedSkus, sizes[17]!.totalSkus], [1, 1]);
  });

  test('quantity updates never go negative and stamp lastScannedAt', () async {
    final a = (await dao.getLineItems(orderId)).first;
    await dao.adjustActualQty(a.id, -1);
    expect((await dao.getLineItems(orderId)).first.actualQty, 0);

    await dao.adjustActualQty(a.id, 2);
    await dao.setActualQty(a.id, -4);
    final updated = (await dao.getLineItems(orderId)).first;
    expect(updated.actualQty, 0);
    expect(updated.lastScannedAt, isNotNull);
  });

  test('scan counts the first unfilled line with the barcode', () async {
    await db.into(db.countLineItems).insert(item(5, 'E', barcode: '600123'));

    final scanned = await dao.scanBarcode(orderId, ' 600123 ');
    expect([scanned!.sku, scanned.actualQty], ['E', 1]);
    expect(await dao.scanBarcode(orderId, '999'), isNull);
  });

  test('batch scans fill duplicate barcode lines in order', () async {
    await db.into(db.countLineItems).insert(item(5, 'E', barcode: '600123'));

    final found = await dao.findLinesByBarcodes(orderId, ['600123', 'x']);
    expect(found.keys, ['600123']);
    expect(found['600123']!.sku, 'D');

    // D is already over (9/5), so units go to E (0/5) first.
    final updated = await dao.scanBarcodes(orderId, {'600123': 6, 'x': 2});
    final bySku = {for (final l in updated) l.sku: l.actualQty};
    expect(bySku, {'E': 5, 'D': 10});
  });
}
