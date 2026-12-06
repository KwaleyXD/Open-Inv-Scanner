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

  test(
    'exact catalog names allow alternate EANs in scans and photos',
    () async {
      await db.batch((b) {
        b.insertAll(db.masterItems, [
          MasterItemsCompanion.insert(
            barcode: '600123',
            productName: 'Same product',
            uom: 'TK',
            sellingPriceCents: 100,
          ),
          MasterItemsCompanion.insert(
            barcode: '600124',
            productName: 'Same product',
            uom: 'TK',
            sellingPriceCents: 100,
          ),
          MasterItemsCompanion.insert(
            barcode: '600125',
            productName: 'same product',
            uom: 'TK',
            sellingPriceCents: 100,
          ),
        ]);
      });
      final match = await dao.scanBarcode(orderId, '600124');
      expect(match!.sku, 'D');
      expect(match.actualQty, 10);
      final photos = await dao.findLinesByBarcodes(orderId, [
        '600124',
        '600125',
      ]);
      expect(photos['600124']!.sku, 'D');
      expect(photos.containsKey('600125'), isFalse);
      expect(await dao.scanBarcode(orderId, '600125'), isNull);
    },
  );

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

  test('UPC and zero-prefixed EAN scans match in both directions', () async {
    await db.batch(
      (b) => b.insertAll(db.countLineItems, [
        item(5, 'Watch', barcode: '195950387032'),
        item(6, 'Other watch', barcode: '0195951224923'),
      ]),
    );
    expect((await dao.scanBarcode(orderId, ' 0195950387032 '))?.sku, 'Watch');
    expect(
      (await dao.scanBarcode(orderId, '195951224923'))?.sku,
      'Other watch',
    );
    final matches = await dao.findLinesByBarcodes(orderId, [
      '0195950387032',
      '195951224923',
      '00195950387032',
    ]);
    expect(matches.keys, ['0195950387032', '195951224923']);
    final scanned = await dao.scanBarcodes(orderId, {'0195950387032': 2});
    expect(scanned.single.actualQty, 3);
    expect(await dao.scanBarcode(orderId, '00195950387032'), isNull);
  });

  test('catalog barcode aliases prefer an exact match', () async {
    await db.batch(
      (b) => b.insertAll(db.masterItems, [
        MasterItemsCompanion.insert(
          barcode: '195950387032',
          productName: 'UPC',
          uom: 'TK',
          sellingPriceCents: 100,
        ),
        MasterItemsCompanion.insert(
          barcode: '0195950387032',
          productName: 'EAN',
          uom: 'TK',
          sellingPriceCents: 200,
        ),
      ]),
    );
    final found = await db.findMasterItemsByBarcodes([
      '195950387032',
      '0195950387032',
    ]);
    expect(found['195950387032']?.productName, 'UPC');
    expect(found['0195950387032']?.productName, 'EAN');
  });

  test(
    'product codes count only lines without a barcode in every scan path',
    () async {
      await db.batch(
        (b) => b.insertAll(db.countLineItems, [
          item(5, 'GAMING/ABC-123', expected: 1),
          item(6, 'GAMING/ABC-123', expected: 2),
          item(7, 'EMPTY_EAN', barcode: ''),
          item(8, 'HAS_EAN', barcode: '4006381333931'),
          item(9, '600123'),
        ]),
      );
      final first = await dao.scanBarcode(orderId, ' GAMING/ABC-123 ');
      expect(first?.sheetIndex, 5);
      final second = await dao.scanBarcode(orderId, 'GAMING/ABC-123');
      expect(second?.sheetIndex, 6);
      expect(await dao.scanBarcode(orderId, 'HAS_EAN'), isNull);
      expect((await dao.scanBarcode(orderId, 'EMPTY_EAN'))?.sku, 'EMPTY_EAN');
      // A real barcode wins over a different item's product code.
      expect((await dao.scanBarcode(orderId, '600123'))?.sku, 'D');
      final photoMatches = await dao.findLinesByBarcodes(orderId, [
        'GAMING/ABC-123',
        'EMPTY_EAN',
        'HAS_EAN',
        '600123',
      ]);
      expect(photoMatches.keys, ['GAMING/ABC-123', 'EMPTY_EAN', '600123']);
      expect(photoMatches['600123']?.sku, 'D');
      final batch = await dao.scanBarcodes(orderId, {'GAMING/ABC-123': 2});
      expect({for (final l in batch) l.sheetIndex: l.actualQty}, {6: 2, 5: 2});
    },
  );

  test('v1 upgrade preserves existing quantities and order details', () async {
    await db.close();
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
        CREATE TABLE master_items (
          barcode TEXT NOT NULL PRIMARY KEY, product_name TEXT NOT NULL,
          uom TEXT NOT NULL, selling_price_cents INTEGER NOT NULL
        );
        CREATE TABLE count_orders (
          id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
          count_date TEXT NOT NULL, location TEXT NOT NULL,
          counter_name TEXT NOT NULL, is_completed INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
        );
        CREATE TABLE count_line_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL REFERENCES count_orders(id) ON DELETE CASCADE,
          sheet_index INTEGER NOT NULL, barcode TEXT, sku TEXT NOT NULL,
          description TEXT NOT NULL, category_code TEXT, category_name TEXT,
          size_inches INTEGER, expected_qty INTEGER NOT NULL,
          actual_qty INTEGER NOT NULL DEFAULT 0, last_scanned_at INTEGER
        );
        INSERT INTO count_orders (id,title,count_date,location,counter_name)
          VALUES (1,'Saved','2026-12-01','Shop','Counter');
        INSERT INTO count_line_items
          (order_id,sheet_index,barcode,sku,description,expected_qty,actual_qty)
          VALUES (1,0,'195950387032','Watch','Apple Watch',2,1);
        PRAGMA user_version = 1;
      ''');
        },
      ),
    );
    final line = (await db.countLineItemsDao.getLineItems(1)).single;
    expect(line.actualQty, 1);
    expect(line.unitPriceCents, isNull);
    expect((await db.select(db.countOrders).getSingle()).title, 'Saved');
    await db.countLineItemsDao.scanBarcode(1, '0195950387032');
    expect((await db.countLineItemsDao.getLineItems(1)).single.actualQty, 2);
  });
}
