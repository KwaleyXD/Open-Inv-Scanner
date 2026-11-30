import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

enum MasterImportMode {
  /// Clears `MasterItems` before inserting.
  replaceAll,

  /// Inserts new barcodes and updates existing ones.
  upsert,
}

/// Imports the master product catalog (`Items.csv`).
///
/// Expected format: UTF-8, `;`-separated, header
/// `Barcode;ProductName;UoM;SellingPrice` with the price in integer cents.
/// Double quotes in product names are literal (e.g. `32" TV`), not CSV
/// quoting, so lines are split on `;` without quote handling.
class CsvImportService {
  CsvImportService(this._db);

  final AppDatabase _db;

  static const expectedHeader = [
    'barcode',
    'productname',
    'uom',
    'sellingprice',
  ];

  Future<int> importMasterItemsFromFile(
    String path, {
    MasterImportMode mode = MasterImportMode.upsert,
  }) async {
    final items = await Isolate.run(() => _parseFile(path));
    return _write(items, mode);
  }

  Future<int> importMasterItemsFromBytes(
    Uint8List bytes, {
    MasterImportMode mode = MasterImportMode.upsert,
  }) async {
    return saveMasterItems(await parseBytesInBackground(bytes), mode: mode);
  }

  /// Parses CSV bytes off the UI isolate without touching the database, so
  /// callers can preview the row count before saving.
  static Future<List<MasterItem>> parseBytesInBackground(Uint8List bytes) =>
      Isolate.run(() => _parseBytes(bytes));

  Future<int> saveMasterItems(
    List<MasterItem> items, {
    MasterImportMode mode = MasterImportMode.upsert,
  }) => _write(items, mode);

  Future<int> _write(List<MasterItem> items, MasterImportMode mode) async {
    await _db.batch((b) {
      if (mode == MasterImportMode.replaceAll) b.deleteAll(_db.masterItems);
      b.insertAllOnConflictUpdate(_db.masterItems, items);
    });
    return items.length;
  }

  // Static so the isolate closures don't capture `this` (and the database).
  static List<MasterItem> _parseFile(String path) =>
      _parseBytes(File(path).readAsBytesSync());

  static List<MasterItem> _parseBytes(Uint8List bytes) =>
      parseMasterItemsCsv(utf8.decode(bytes, allowMalformed: true));

  /// Parses CSV content into unique master items (last occurrence of a
  /// barcode wins). Throws [FormatException] if the header is wrong.
  static List<MasterItem> parseMasterItemsCsv(String content) {
    if (content.startsWith('\uFEFF')) content = content.substring(1);

    final lines = const LineSplitter().convert(content);
    final headerIndex = lines.indexWhere((l) => l.trim().isNotEmpty);
    if (headerIndex == -1) return const [];

    final header = [
      for (final h in lines[headerIndex].split(';')) h.trim().toLowerCase(),
    ];
    if (header.length != expectedHeader.length ||
        !Iterable.generate(header.length)
            .every((i) => header[i] == expectedHeader[i])) {
      throw FormatException(
        'Unexpected Items.csv header. Expected '
        '"Barcode;ProductName;UoM;SellingPrice".',
        lines[headerIndex],
      );
    }

    final byBarcode = <String, MasterItem>{};
    for (var i = headerIndex + 1; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;

      final fields = line.split(';');
      if (fields.length < 4) continue;

      final barcode = fields.first.trim();
      if (barcode.isEmpty || barcode == '_') continue;

      // Tolerate stray `;` inside the product name.
      final uom = fields[fields.length - 2].trim();
      final price = int.tryParse(fields.last.trim());
      if (price == null) continue;
      final productName = fields.sublist(1, fields.length - 2).join(';').trim();

      byBarcode[barcode] = MasterItem(
        barcode: barcode,
        productName: productName,
        uom: uom,
        sellingPriceCents: price,
      );
    }
    return byBarcode.values.toList(growable: false);
  }
}
