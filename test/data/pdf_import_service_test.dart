import 'dart:typed_data';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/services/pdf_import_service.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Builds a count sheet laid out like the ERP export (same column X's).
Uint8List buildSheet(List<List<List<Object>>> pages) {
  final doc = PdfDocument();
  final font = PdfStandardFont(PdfFontFamily.helvetica, 8);
  for (final rows in pages) {
    final g = doc.pages.add().graphics;
    for (final row in rows) {
      final y = (row[0] as num).toDouble();
      for (var i = 1; i < row.length; i += 2) {
        g.drawString(
          row[i + 1] as String,
          font,
          bounds: Rect.fromLTWH((row[i] as num).toDouble(), y, 300, 12),
        );
      }
    }
  }
  final bytes = Uint8List.fromList(doc.saveSync());
  doc.dispose();
  return bytes;
}

const columns = [
  130,
  0,
  'Kauba nr.',
  90,
  'EAN',
  180,
  'Kirjeldus',
  390,
  'Ühiku hind',
  450,
  'Loetud kogus',
];
List<Object> product(
  num y,
  String sku,
  String ean,
  String desc,
  String price,
  String qty,
) => [y, 0, sku, 90, ean, 180, desc, 400, price, 450, qty];
List<List<Object>> pageHeader(String page) => [
  [20, 0, 'Inventuuri loendusleht', 420, '29.11.2026 18:32'],
  [32, 0, 'Klick Eesti AS', 420, 'Lk $page'],
  [44, 420, r'KLICK\HENDRI.NAARITS'],
  [80, 0, 'Kauplus:', 60, 'Tallinn, Järve keskus'],
];

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test(
    'parses metadata, categories across pages and saves the order',
    () async {
      await db
          .into(db.masterItems)
          .insert(
            MasterItemsCompanion.insert(
              barcode: '8806096685792',
              productName: '55" OLED55C61 OLED SmartTV',
              uom: 'TK',
              sellingPriceCents: 129900,
            ),
          );
      final pdf = buildSheet([
        [
          ...pageHeader('1'),
          columns,
          [150, 0, '69014101 TV 55\'\' or more'],
          product(
            165,
            '55NU800B3LA',
            '8806096728390',
            '55" NU800B3 UHD',
            '419,99',
            '1',
          ),
          product(
            180,
            '55QNED86B3B',
            '',
            '55" QNED86 UHD SmartTV',
            '899,99',
            '2',
          ),
        ],
        [
          ...pageHeader('2'),
          columns,
          product(150, 'OLED55C61LA', '8806096685792', '', '1 299,00', '3'),
          [165, 0, '69015101 TV 65" or more'],
          product(
            180,
            'UE65M70HAUXXH',
            '8806097977728',
            'Soundbar 65" kit',
            '589,99',
            '1',
          ),
        ],
      ]);

      final r = await PdfImportService(db).importFromBytes(
        pdf,
        fileName: 'Inventuuri loendusleht - INV26004327 ∙ 1 (LIVE).pdf',
      );

      final m = r.metadata;
      expect(m.pageCount, 2);
      expect(m.documentId, 'INV26004327');
      expect(m.location, 'Tallinn, Järve keskus');
      expect(m.printedAt, DateTime(2026, 11, 29, 18, 32));
      expect(m.counterUsername, r'KLICK\HENDRI.NAARITS');
      expect(r.masterMatchCount, 1);
      expect(r.missingBarcodeCount, 1);

      final order = await db.select(db.countOrders).getSingle();
      expect(order.id, r.orderId);
      expect(order.title, 'INV26004327');
      expect(order.countDate, '2026-11-29T18:32');
      expect(order.location, 'Tallinn, Järve keskus');

      final items = await db.countLineItemsDao.getLineItems(r.orderId);
      expect(
        [
          for (final i in items)
            [
              i.sheetIndex,
              i.sku,
              i.barcode,
              i.description,
              i.categoryCode,
              i.categoryName,
              i.sizeInches,
              i.expectedQty,
            ],
        ],
        [
          [
            0,
            '55NU800B3LA',
            '8806096728390',
            '55" NU800B3 UHD',
            '69014101',
            "TV 55'' or more",
            55,
            1,
          ],
          [
            1,
            '55QNED86B3B',
            null,
            '55" QNED86 UHD SmartTV',
            '69014101',
            "TV 55'' or more",
            55,
            2,
          ],
          // Category carries over the page break; empty description enriched.
          [
            2,
            'OLED55C61LA',
            '8806096685792',
            '55" OLED55C61 OLED SmartTV',
            '69014101',
            "TV 55'' or more",
            55,
            3,
          ],
          // Size only from a leading inch value.
          [
            3,
            'UE65M70HAUXXH',
            '8806097977728',
            'Soundbar 65" kit',
            '69015101',
            'TV 65" or more',
            null,
            1,
          ],
        ],
      );
      expect(
        [for (final l in r.lines) l.unitPriceCents],
        [41999, 89999, 129900, 58999],
      );
      expect(
        [for (final i in items) i.unitPriceCents],
        [41999, 89999, 129900, 58999],
      );
    },
  );

  test(
    'retains UPC and EAN lengths without stripping leading zeroes',
    () async {
      final pdf = buildSheet([
        [
          ...pageHeader('1'),
          columns,
          [150, 0, '69010101 TV 19" or more'],
          product(165, 'A1', '085854220446', '24" TV A', '179,99', '1'),
          product(180, 'B1', '8594213441092', '24" TV B', '179,99', '2'),
          product(195, 'C1', '12345678', 'EAN-8', '9,99', '1'),
          product(210, 'D1', '18594213441099', 'GTIN-14', '9,99', '1'),
          product(225, 'E1', '12345', 'Invalid barcode', '9,99', '1'),
          product(240, 'F1', '195950387032', 'Apple Watch', '289,99', '2'),
        ],
      ]);

      final r = await PdfImportService(db).importFromBytes(pdf);
      final items = await db.countLineItemsDao.getLineItems(r.orderId);
      expect(
        [for (final i in items) i.barcode],
        [
          '085854220446',
          '8594213441092',
          '12345678',
          '18594213441099',
          null,
          '195950387032',
        ],
      );
      final scanned = await db.countLineItemsDao.scanBarcode(
        r.orderId,
        '0195950387032',
      );
      expect(scanned?.sku, 'F1');
      expect(scanned?.actualQty, 1);
    },
  );

  test('imports wrapped Apple Watch descriptions and SKU cells', () async {
    final pdf = buildSheet([
      [
        ...pageHeader('1'),
        columns,
        product(165, 'MJAY4ET/A', '195951217062', 'Ultra 4', '929,99', '2'),
        [177, 180, 'Series 12 GPS 42mm, Space Grey'],
        product(181, 'MJE74ET/A', '195951224923', '', '469,99', '1'),
        [185, 180, 'Sport S/M'],
        product(201, 'MJEA4ET/A', '195951225326', 'Black Sport', '469,99', '1'),
        [217, 0, 'VERONA_2_MESH_GLO'],
        product(221, '', '5904238487037', 'Verona 2 Glow', '129,99', '2'),
        [225, 0, 'W'],
        product(
          241,
          'VIBE_AI_BLACK',
          '5904238487402',
          'Kids Vibe AI',
          '129,99',
          '1',
        ),
      ],
      [
        ...pageHeader('2').take(3),
        product(50, 'NEXT_PAGE', '753759342869', 'Venu 4', '499,99', '1'),
      ],
    ]);
    final result = await PdfImportService(db).importFromBytes(pdf);
    expect(result.lines.map((l) => l.sku), [
      'MJAY4ET/A',
      'MJE74ET/A',
      'MJEA4ET/A',
      'VERONA_2_MESH_GLOW',
      'VIBE_AI_BLACK',
      'NEXT_PAGE',
    ]);
    expect(
      result.lines[1].description,
      'Series 12 GPS 42mm, Space Grey Sport S/M',
    );
    expect(result.lines[1].barcode, '195951224923');
    expect(result.lines[3].barcode, '5904238487037');
    expect(result.lines.map((l) => l.expectedQty), [2, 1, 1, 2, 1, 1]);
  });

  test('throws when the PDF has no count lines', () {
    expect(
      () => PdfImportService(db).importFromBytes(buildSheet([pageHeader('1')])),
      throwsFormatException,
    );
  });
}
