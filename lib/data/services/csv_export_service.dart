import 'dart:convert';
import 'dart:typed_data';

import '../database/app_database.dart';

/// Builds the reconciled count CSV for an order.
class CsvExportService {
  CsvExportService(this._db);

  final AppDatabase _db;

  static const header = [
    'SKU',
    'EAN',
    'Description',
    'Category',
    'SizeInches',
    'Expected',
    'Actual',
    'Difference',
  ];

  /// UTF-8 with a BOM so Excel detects the encoding of Estonian characters.
  Future<Uint8List> buildReconciledCsvBytes(int orderId) async {
    final items = await _db.countLineItemsDao.getLineItems(orderId);
    return Uint8List.fromList([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(buildReconciledCsv(items)),
    ]);
  }

  /// RFC 4180 CSV (comma separated, CRLF line endings), in sheet order.
  static String buildReconciledCsv(List<CountLineItem> items) {
    final buffer = StringBuffer()..write('${header.join(',')}\r\n');
    for (final i in items) {
      buffer
        ..write(
          [
            _text(i.sku),
            _text(i.barcode ?? ''),
            _text(i.description),
            _text(i.categoryName ?? ''),
            i.sizeInches?.toString() ?? '',
            i.expectedQty,
            i.actualQty,
            i.actualQty - i.expectedQty,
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
