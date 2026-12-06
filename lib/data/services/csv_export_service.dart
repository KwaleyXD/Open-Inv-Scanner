import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../database/app_database.dart';

/// Builds the inventory-system CSV and a separate manual-entry PDF.
class CsvExportService {
  CsvExportService(this._db);

  final AppDatabase _db;

  static const header = [
    'Barcode',
    'ProductName',
    'Inspector',
    'Location',
    'Quantity',
    'UoM',
    'SellingPrice',
  ];

  /// UTF-8 with a BOM so Excel detects the encoding of Estonian characters.
  Future<Uint8List> buildInventoryCsvBytes(int orderId) =>
      _db.transaction(() async {
        final order = await (_db.select(
          _db.countOrders,
        )..where((o) => o.id.equals(orderId))).getSingle();
        final items = await _db.countLineItemsDao.getLineItems(orderId);
        final masters = await _db.findMasterItemsByBarcodes(
          items.map((i) => i.barcode).nonNulls,
        );
        return Uint8List.fromList([
          0xEF,
          0xBB,
          0xBF,
          ...utf8.encode(buildInventoryCsv(order, items, masters)),
        ]);
      });

  /// RFC 4180 CSV, in sheet order. SellingPrice remains in cents.
  static String buildInventoryCsv(
    CountOrder order,
    List<CountLineItem> items,
    Map<String, MasterItem> masters,
  ) {
    items = items.where((i) => !_needsManualEntry(i)).toList();
    final missingPrices = [
      for (final i in items)
        if (masters[i.barcode] == null && i.unitPriceCents == null) i.sku,
    ];
    if (missingPrices.isNotEmpty) {
      throw StateError(
        'Missing selling prices for: ${missingPrices.join(', ')}. '
        'Import Items.csv or reimport the count sheet with the updated app.',
      );
    }

    final buffer = StringBuffer()..write('${header.join(',')}\r\n');
    for (final i in items) {
      final master = masters[i.barcode];
      final price = master?.sellingPriceCents ?? i.unitPriceCents!;
      buffer
        ..write(
          [
            _text(i.barcode!),
            _text(master?.productName ?? i.description),
            _text(order.counterName),
            _text(order.location),
            '${i.actualQty}.0',
            _text(master?.uom ?? 'TK'),
            '$price.0',
          ].join(','),
        )
        ..write('\r\n');
    }
    return buffer.toString();
  }

  static bool _needsManualEntry(CountLineItem i) =>
      i.barcode == null || i.barcode!.trim().isEmpty || i.barcode == '0';

  Future<Uint8List?> buildManualEntriesPdfBytes(int orderId) async {
    final (order, items) = await _db.transaction(() async {
      final order = await (_db.select(
        _db.countOrders,
      )..where((o) => o.id.equals(orderId))).getSingle();
      final items = await _db.countLineItemsDao.getLineItems(orderId);
      return (order, items.where(_needsManualEntry).toList());
    });
    if (items.isEmpty) return null;
    final fontData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    final font = PdfTrueTypeFont(
      fontData.buffer.asUint8List(
        fontData.offsetInBytes,
        fontData.lengthInBytes,
      ),
      10,
    );
    final document = PdfDocument();
    try {
      final grid = PdfGrid();
      grid.columns.add(count: 3);
      grid.style.font = font;
      grid.repeatHeader = true;
      final header = grid.headers.add(1).single;
      for (var i = 0; i < 3; i++) {
        header.cells[i].value = [
          'Product NR',
          'Product name',
          'Counted amount',
        ][i];
      }
      for (final item in items) {
        final row = grid.rows.add();
        row.cells[0].value = item.sku;
        row.cells[1].value = item.description;
        row.cells[2].value = '${item.actualQty}';
      }
      final page = document.pages.add();
      final width = page.getClientSize().width;
      page.graphics.drawString(
        '${order.title} - manual entry\n${order.countDate}\n'
        '${order.location} / ${order.counterName}',
        font,
        bounds: Rect.fromLTWH(0, 0, width, 65),
      );
      grid.draw(
        page: page,
        bounds: Rect.fromLTWH(0, 75, width, 0),
        format: PdfLayoutFormat(layoutType: PdfLayoutType.paginate),
      );
      return Uint8List.fromList(await document.save());
    } finally {
      document.dispose();
    }
  }

  static String manualEntriesFileNameFor(CountOrder order) =>
      '${fileNameFor(order).replaceFirst(RegExp(r'\.csv$'), '')}_manual.pdf';

  static String fileNameFor(CountOrder order) {
    final base = '${order.title}_${order.countDate}'.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]+'),
      '_',
    );
    return '$base.csv';
  }

  static final _formulaStart = RegExp(r'^[=+\-@\t\r]');

  static String _text(String value) {
    final safe = _formulaStart.hasMatch(value) ? "'$value" : value;
    if (!safe.contains(RegExp(r'[",\r\n]'))) return safe;
    return '"${safe.replaceAll('"', '""')}"';
  }
}
