import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/services/csv_export_service.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late int orderId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    orderId = await db
        .into(db.countOrders)
        .insert(
          CountOrdersCompanion.insert(
            title: 'INV/42',
            countDate: '2026-01-08T09:30',
            location: 'MYYGISAAL - KEYBOARDS',
            counterName: 'INNO',
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> addLine(
    int sheet, {
    String? barcode = '8887910072448',
    String description = 'PDF description',
    int? price = 9999,
    int actual = 0,
  }) => db
      .into(db.countLineItems)
      .insert(
        CountLineItemsCompanion.insert(
          orderId: orderId,
          sheetIndex: sheet,
          sku: 'SKU$sheet',
          description: description,
          barcode: Value(barcode),
          unitPriceCents: Value(price),
          expectedQty: 7,
          actualQty: Value(actual),
        ),
      );

  Future<String> export() async {
    final bytes = await CsvExportService(db).buildInventoryCsvBytes(orderId);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    return utf8.decode(bytes.sublist(3));
  }

  test('matches inventory CSV columns, catalog values and cents', () async {
    await db
        .into(db.masterItems)
        .insert(
          MasterItemsCompanion.insert(
            barcode: '8887910072448',
            productName: 'BlackWidow V4 X SWE (Green Switch)',
            uom: 'TK',
            sellingPriceCents: 14999,
          ),
        );
    await addLine(2, barcode: '195950387032', actual: 2);
    await addLine(1, actual: 1);
    await addLine(3, barcode: '0001234567890', description: '55" TV, õ');

    expect((await export()).split('\r\n'), [
      'Barcode,ProductName,Inspector,Location,Quantity,UoM,SellingPrice',
      '8887910072448,BlackWidow V4 X SWE (Green Switch),INNO,MYYGISAAL - KEYBOARDS,1.0,TK,14999.0',
      '195950387032,PDF description,INNO,MYYGISAAL - KEYBOARDS,2.0,TK,9999.0',
      '0001234567890,"55"" TV, õ",INNO,MYYGISAAL - KEYBOARDS,0.0,TK,9999.0',
      '',
    ]);
  });

  test(
    'UPC catalog match keeps original EAN spelling and catalog unit',
    () async {
      await db
          .into(db.masterItems)
          .insert(
            MasterItemsCompanion.insert(
              barcode: '195950387032',
              productName: 'Watch',
              uom: 'PCS',
              sellingPriceCents: 28999,
            ),
          );
      await addLine(1, barcode: '0195950387032', price: null);
      expect(
        await export(),
        contains(
          '0195950387032,Watch,INNO,MYYGISAAL - KEYBOARDS,0.0,PCS,28999.0\r\n',
        ),
      );
    },
  );

  test('quotes metadata and protects formula-like text fields', () async {
    await (db.update(db.countOrders)..where((o) => o.id.equals(orderId))).write(
      const CountOrdersCompanion(
        counterName: Value('@counter'),
        location: Value('Tallinn,\nJärve'),
      ),
    );
    await addLine(1, description: '+SUM(A1:A2)');
    expect(
      await export(),
      contains(
        '8887910072448,\'+SUM(A1:A2),\'@counter,"Tallinn,\nJärve",0.0,TK,9999.0',
      ),
    );
  });

  test('exports barcode-less products only in the manual-entry PDF', () async {
    await addLine(2, barcode: '', description: 'Empty barcode', actual: 2);
    await addLine(1, barcode: null, description: 'No barcode', actual: 1);
    await addLine(3);
    await addLine(4, barcode: '0', description: 'Zero barcode', price: null);

    expect((await export()).split('\r\n'), [
      'Barcode,ProductName,Inspector,Location,Quantity,UoM,SellingPrice',
      '8887910072448,PDF description,INNO,MYYGISAAL - KEYBOARDS,0.0,TK,9999.0',
      '',
    ]);
    final bytes = await CsvExportService(db)
        .buildManualEntriesPdfBytes(orderId);
    final document = PdfDocument(inputBytes: bytes!);
    try {
      final text = PdfTextExtractor(document).extractText();
      expect(text, contains('SKU1'));
      expect(text, contains('No barcode'));
      expect(text, contains('Empty barcode'));
      expect(text, contains('Zero barcode'));
      expect(text, isNot(contains('PDF description')));
    } finally {
      document.dispose();
    }
  });

  test('missing price fails even when the barcode is missing', () async {
    await addLine(1, barcode: null, price: null);
    await addLine(2, price: null);
    await expectLater(
      export(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('Missing selling prices for: SKU2'),
        ),
      ),
    );
  });

  test(
    'manual PDF paginates and includes the final counted quantity',
    () async {
      for (var i = 1; i <= 100; i++) {
        await addLine(
          i,
          barcode: null,
          description: 'Product $i',
          actual: 1234,
        );
      }
      final bytes = await CsvExportService(db)
          .buildManualEntriesPdfBytes(orderId);
      final document = PdfDocument(inputBytes: bytes!);
      try {
        expect(document.pages.count, greaterThan(1));
        final text = PdfTextExtractor(document).extractText();
        expect(text, contains('SKU100'));
        expect(text, contains('Product 100'));
        expect(text, contains('1234'));
      } finally {
        document.dispose();
      }
    },
  );

  test('no manual PDF is produced when every product has an EAN', () async {
    await addLine(1);
    expect(
      await CsvExportService(db).buildManualEntriesPdfBytes(orderId),
      isNull,
    );
  });

  test('file name replaces characters unsafe for a path', () async {
    final order = await db.select(db.countOrders).getSingle();
    expect(CsvExportService.fileNameFor(order), 'INV_42_2026-01-08T09_30.csv');
  });
}
