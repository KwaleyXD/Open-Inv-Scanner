import 'dart:convert';
import 'dart:typed_data';

import '../database/app_database.dart';

/// Builds the inventory-system CSV for an order, including zero counts.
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
    final missingBarcodes = [
      for (final i in items)
        if (i.barcode == null || i.barcode!.isEmpty) i.sku,
    ];
    if (missingBarcodes.isNotEmpty) {
      throw StateError(
        'Missing barcodes for: ${missingBarcodes.join(', ')}. '
        'Reimport the count sheet with the updated app.',
      );
    }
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
