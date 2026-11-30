import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/services/csv_export_service.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addOrder(String title) => db
      .into(db.countOrders)
      .insert(
        CountOrdersCompanion.insert(
          title: title,
          countDate: '2026-01-08T09:30',
          location: 'L',
          counterName: 'C',
        ),
      );

  Future<void> addLine(
    int orderId,
    int sheet, {
    required int expected,
    int actual = 0,
    String skuPrefix = 'SKU',
    String description = 'D',
    String? barcode,
  }) => db
      .into(db.countLineItems)
      .insert(
        CountLineItemsCompanion.insert(
          orderId: orderId,
          sheetIndex: sheet,
          sku: '$skuPrefix$sheet',
          description: description,
          barcode: Value(barcode),
          categoryName: const Value('TV 55" or more'),
          sizeInches: const Value(55),
          expectedQty: expected,
          actualQty: Value(actual),
        ),
      );

  test('reconciled CSV quotes fields and computes difference', () async {
    final id = await addOrder('INV1');
    await addLine(id, 2, expected: 2, actual: 3, description: '55" TV, black');
    await addLine(id, 1, expected: 4, barcode: '4006381333931');

    final csv = CsvExportService.buildReconciledCsv(
      await db.countLineItemsDao.getLineItems(id),
    );
    expect(csv.split('\r\n'), [
      'SKU,EAN,Description,Category,SizeInches,Expected,Actual,Difference',
      'SKU1,4006381333931,D,"TV 55"" or more",55,4,0,-4',
      'SKU2,,"55"" TV, black","TV 55"" or more",55,2,3,1',
      '',
    ]);
  });

  test('CSV bytes include a UTF-8 BOM', () async {
    final id = await addOrder('INV1');
    await addLine(id, 1, expected: 1, description: 'Teler: õ');

    final bytes = await CsvExportService(db).buildReconciledCsvBytes(id);

    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(utf8.decode(bytes.sublist(3)), contains('Teler: õ'));
  });

  test('text fields beginning with spreadsheet formulas are escaped', () {
    final item = CountLineItem(
      id: 1,
      orderId: 1,
      sheetIndex: 1,
      barcode: null,
      sku: '=2+2',
      description: '+SUM(A1:A2)',
      categoryName: '@category',
      categoryCode: null,
      sizeInches: null,
      expectedQty: 1,
      actualQty: 1,
      lastScannedAt: null,
    );

    expect(
      CsvExportService.buildReconciledCsv([item]),
      contains("'=2+2,,'+SUM(A1:A2),'@category,,1,1,0\r\n"),
    );
  });

  test('file name replaces characters unsafe for a path', () async {
    final id = await addOrder('INV/42');
    final order = await (db.select(
      db.countOrders,
    )..where((order) => order.id.equals(id))).getSingle();

    expect(CsvExportService.fileNameFor(order), 'INV_42_2026-01-08T09_30.csv');
  });
}
