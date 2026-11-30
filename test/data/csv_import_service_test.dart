import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/services/csv_import_service.dart';

void main() {
  late AppDatabase db;
  late CsvImportService service;

  Uint8List csv(String s) => Uint8List.fromList(utf8.encode(s));

  Future<Map<String, MasterItem>> stored() async => {
    for (final i in await db.select(db.masterItems).get()) i.barcode: i,
  };

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = CsvImportService(db);
  });
  tearDown(() => db.close());

  test('parses, trims, skips placeholders and dedupes', () async {
    final count = await service.importMasterItemsFromBytes(
      csv(
        '\uFEFFBarcode;ProductName;UoM;SellingPrice\r\n'
        '_;_HOBBYPHOTO;TK;0\r\n'
        '\r\n'
        ' 111 ; 32" TV Õun ;TK ;17999\r\n'
        '222;"ETS-T40F-TB" cooler;TK;4099\r\n'
        '333;bad price;TK;n/a\r\n'
        '111;32" TV updated;TK;15999\r\n',
      ),
    );

    expect(count, 2);
    final items = await stored();
    expect(items.keys, unorderedEquals(['111', '222']));
    expect(items['111']!.productName, '32" TV updated');
    expect(items['111']!.sellingPriceCents, 15999);
    expect(items['222']!.productName, '"ETS-T40F-TB" cooler');
  });

  test('upsert keeps existing rows; replaceAll clears them', () async {
    const header = 'Barcode;ProductName;UoM;SellingPrice\n';
    await service.importMasterItemsFromBytes(csv('${header}1;A;TK;100\n'));

    await service.importMasterItemsFromBytes(csv('${header}2;B;TK;200\n'));
    expect((await stored()).keys, unorderedEquals(['1', '2']));

    await service.importMasterItemsFromBytes(
      csv('${header}3;C;TK;300\n'),
      mode: MasterImportMode.replaceAll,
    );
    expect((await stored()).keys, ['3']);
  });

  test('rejects an unexpected header', () {
    expect(
      () => service.importMasterItemsFromBytes(csv('EAN;Name\n1;A\n')),
      throwsFormatException,
    );
  });
}
