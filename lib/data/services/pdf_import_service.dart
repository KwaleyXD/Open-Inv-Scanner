import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart'
    show PdfDocument, PdfTextExtractor;

import '../../core/utils/count_date.dart';
import '../database/app_database.dart';

/// Header metadata of an `Inventuuri loendusleht` count sheet.
class CountSheetMetadata {
  const CountSheetMetadata({
    required this.pageCount,
    this.documentId,
    this.location,
    this.printedAt,
    this.counterUsername,
  });

  final int pageCount;

  /// e.g. `INV26004327` (from the PDF text, or the file name as fallback).
  final String? documentId;

  /// Store name after `Kauplus:`, e.g. `Tallinn, Järve keskus`.
  final String? location;
  final DateTime? printedAt;

  /// ERP user as printed, e.g. `KLICK\HENDRI.NAARITS`.
  final String? counterUsername;
}

class ParsedCountLine {
  const ParsedCountLine({
    required this.sheetIndex,
    required this.sku,
    required this.description,
    required this.expectedQty,
    this.barcode,
    this.categoryCode,
    this.categoryName,
    this.sizeInches,
    this.unitPriceCents,
  });

  final int sheetIndex;
  final String sku;
  final String? barcode;
  final String description;
  final String? categoryCode;
  final String? categoryName;
  final int? sizeInches;
  final int? unitPriceCents;
  final int expectedQty;

  ParsedCountLine _enrichedWith(MasterItem? master) {
    if (master == null) return this;
    final desc = description.isEmpty ? master.productName : description;
    return ParsedCountLine(
      sheetIndex: sheetIndex,
      sku: sku,
      barcode: barcode,
      description: desc,
      categoryCode: categoryCode,
      categoryName: categoryName,
      sizeInches: sizeInches ?? PdfImportService.parseSizeInches(desc),
      unitPriceCents: unitPriceCents ?? master.sellingPriceCents,
      expectedQty: expectedQty,
    );
  }
}

class ParsedCountSheet {
  const ParsedCountSheet(this.metadata, this.lines);

  final CountSheetMetadata metadata;
  final List<ParsedCountLine> lines;
}

class PdfImportResult {
  const PdfImportResult({
    required this.orderId,
    required this.metadata,
    required this.lines,
    required this.masterMatchCount,
  });

  final int orderId;
  final CountSheetMetadata metadata;
  final List<ParsedCountLine> lines;

  /// Lines whose EAN was found in `MasterItems`.
  final int masterMatchCount;

  int get missingBarcodeCount => lines.where((l) => l.barcode == null).length;
}

/// Imports ERP inventory count sheet PDFs into a new `CountOrder`.
class PdfImportService {
  PdfImportService(this._db);

  final AppDatabase _db;

  static const _rowTolerance = 3.0;
  static const _columnTolerance = 8.0;

  static final _categoryRe = RegExp(r'^(\d{8})\s+(.+)$');
  static final _timestampRe = RegExp(
    r'(\d{2})\.(\d{2})\.(\d{4})\s+(\d{2}):(\d{2})',
  );
  static final _documentIdRe = RegExp(r'INV\d+');
  static final _counterRe = RegExp(
    r'^([A-Z0-9_-]+)[\\ ]([A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)+)$',
  );
  static final _eanRe = RegExp(r'^(?:\d{8}|\d{12,14})$');
  static final _sizeRe = RegExp('^(\\d{2,3})(?:"|\'\'|\u201D|\u2033)');
  // Optional price (`899,99`, `1 299,00`) followed by optional integer qty.
  static final _priceQtyRe = RegExp(
    r'^(?:(\d{1,3}(?:[ \u00A0]\d{3})+|\d+),(\d{2}))?\s*(\d+)?$',
  );

  Future<PdfImportResult> importFromFile(String path) async {
    final sheet = await Isolate.run(
      () => parseCountSheet(
        File(path).readAsBytesSync(),
        fileName: p.basename(path),
      ),
    );
    return _save(sheet);
  }

  Future<PdfImportResult> importFromBytes(
    Uint8List bytes, {
    String? fileName,
  }) async {
    return save(await parseBytesInBackground(bytes, fileName: fileName));
  }

  /// Parses PDF bytes off the UI isolate without touching the database, so
  /// callers can preview the line count before saving.
  static Future<ParsedCountSheet> parseBytesInBackground(
    Uint8List bytes, {
    String? fileName,
  }) => Isolate.run(() => parseCountSheet(bytes, fileName: fileName));

  /// Saves a parsed sheet as a new order. With [replaceExisting], orders
  /// with the same document ID are deleted first in the same transaction.
  Future<PdfImportResult> save(
    ParsedCountSheet sheet, {
    bool replaceExisting = false,
  }) => _save(sheet, replaceExisting: replaceExisting);

  Future<PdfImportResult> _save(
    ParsedCountSheet sheet, {
    bool replaceExisting = false,
  }) async {
    final masters = await _db.findMasterItemsByBarcodes({
      for (final l in sheet.lines)
        if (l.barcode != null) l.barcode!,
    });
    final lines = [
      for (final l in sheet.lines) l._enrichedWith(masters[l.barcode]),
    ];
    final meta = sheet.metadata;

    final orderId = await _db.transaction(() async {
      final documentId = meta.documentId;
      if (replaceExisting && documentId != null) {
        await (_db.delete(
          _db.countOrders,
        )..where((o) => o.title.equals(documentId))).go();
      }
      final id = await _db
          .into(_db.countOrders)
          .insert(
            CountOrdersCompanion.insert(
              title: meta.documentId ?? 'Inventuuri loendusleht',
              countDate: toIsoMinute(meta.printedAt ?? DateTime.now()),
              location: meta.location ?? '',
              counterName: meta.counterUsername ?? '',
            ),
          );
      await _db.batch(
        (b) => b.insertAll(_db.countLineItems, [
          for (final l in lines)
            CountLineItemsCompanion.insert(
              orderId: id,
              sheetIndex: l.sheetIndex,
              barcode: Value(l.barcode),
              sku: l.sku,
              description: l.description,
              categoryCode: Value(l.categoryCode),
              categoryName: Value(l.categoryName),
              sizeInches: Value(l.sizeInches),
              expectedQty: l.expectedQty,
              unitPriceCents: Value(l.unitPriceCents),
            ),
        ]),
      );
      return id;
    });

    return PdfImportResult(
      orderId: orderId,
      metadata: meta,
      lines: lines,
      masterMatchCount: lines
          .where((l) => masters.containsKey(l.barcode))
          .length,
    );
  }

  static int? parseSizeInches(String description) {
    final m = _sizeRe.firstMatch(description.trimLeft());
    return m == null ? null : int.parse(m.group(1)!);
  }

  /// Parses a count sheet PDF. Pure and isolate-safe.
  static ParsedCountSheet parseCountSheet(Uint8List bytes, {String? fileName}) {
    final document = PdfDocument(inputBytes: bytes);
    final List<_Word> words;
    final int pageCount;
    try {
      pageCount = document.pages.count;
      words = [
        for (final line in PdfTextExtractor(document).extractTextLines())
          if (line.wordCollection.isEmpty)
            _Word(
              line.pageIndex,
              line.bounds.left,
              line.bounds.top,
              line.bounds.right,
              line.text.trim(),
            )
          else
            for (final w in line.wordCollection)
              _Word(
                line.pageIndex,
                w.bounds.left,
                w.bounds.top,
                w.bounds.right,
                w.text.trim(),
              ),
      ].where((w) => w.text.isNotEmpty).toList();
    } finally {
      document.dispose();
    }

    final rows = _groupRows(words);
    final headerTopByPage = <int, double>{};
    for (final row in rows) {
      if (_Columns.tryParse(row) != null) {
        headerTopByPage.putIfAbsent(row.page, () => row.top);
      }
    }

    String? location;
    DateTime? printedAt;
    String? counter;
    String? documentId;
    _Columns? columns;
    String? categoryCode;
    String? categoryName;
    final lines = <ParsedCountLine>[];
    final productRows = <_Row>[];

    void flushProducts() {
      if (columns == null || productRows.isEmpty) return;
      for (final row in _mergeProductRows(productRows, columns)) {
        final line = _parseProductRow(row, columns, lines.length);
        if (line == null) continue;
        lines.add(
          ParsedCountLine(
            sheetIndex: line.sheetIndex,
            sku: line.sku,
            barcode: line.barcode,
            description: line.description,
            categoryCode: categoryCode,
            categoryName: categoryName,
            sizeInches: line.sizeInches,
            unitPriceCents: line.unitPriceCents,
            expectedQty: line.expectedQty,
          ),
        );
      }
      productRows.clear();
    }

    for (final row in rows) {
      if (productRows.isNotEmpty && productRows.last.page != row.page) {
        flushProducts();
      }
      final text = row.text;
      documentId ??= _documentIdRe.firstMatch(text)?.group(0);

      final headerTop = headerTopByPage[row.page];
      final isAboveTable = headerTop != null && row.top < headerTop;
      if (row.page == 0 && (isAboveTable || headerTop == null)) {
        if (text.startsWith('Kauplus:')) {
          location ??= text.substring('Kauplus:'.length).trim();
        }
        printedAt ??= _parseTimestamp(text);
        for (final candidate in [text, for (final w in row.words) w.text]) {
          if (counter == null && _counterRe.hasMatch(candidate)) {
            counter = candidate;
          }
        }
      }
      if (isAboveTable) continue;

      final header = _Columns.tryParse(row);
      if (header != null) {
        flushProducts();
        columns = header;
        continue;
      }
      if (columns == null) continue;

      final numericLeft = columns.priceLeft - _columnTolerance;
      final category = _categoryRe.firstMatch(text);
      if (category != null && row.words.every((w) => w.left < numericLeft)) {
        flushProducts();
        categoryCode = category.group(1);
        categoryName = category.group(2)!.trim();
        continue;
      }

      productRows.add(row);
    }
    flushProducts();

    if (lines.isEmpty) {
      throw const FormatException('No count lines found in the PDF.');
    }
    if (documentId == null && fileName != null) {
      documentId = _documentIdRe.firstMatch(fileName)?.group(0);
    }

    return ParsedCountSheet(
      CountSheetMetadata(
        pageCount: pageCount,
        documentId: documentId,
        location: (location?.isEmpty ?? true) ? null : location,
        printedAt: printedAt,
        counterUsername: counter,
      ),
      lines,
    );
  }

  /// Prices/quantities are vertically centered in wrapped cells. Attach the
  /// surrounding text to its nearest numeric row, not to the previous product.
  static List<_Row> _mergeProductRows(List<_Row> rows, _Columns cols) {
    final anchors = [
      for (final row in rows)
        if (row.words.any((w) => w.left >= cols.priceLeft - _columnTolerance) &&
            _priceQtyRe.hasMatch(
              _join([
                for (final w in row.words)
                  if (w.left >= cols.priceLeft - _columnTolerance) w,
              ]),
            ))
          row,
    ];
    final merged = {for (final row in anchors) row: _Row(row.page, row.top)};
    for (final row in rows) {
      if (!merged.containsKey(row) &&
          row.words.any((w) => w.left >= cols.priceLeft - _columnTolerance)) {
        continue;
      }
      _Row? nearest;
      // The ERP's wrapped lines are 8pt apart (up to 3 lines per cell).
      var distance = 9.0;
      for (final anchor in anchors) {
        final delta = (row.top - anchor.top).abs();
        if (delta <= distance) {
          nearest = anchor;
          distance = delta;
        }
      }
      if (nearest != null) merged[nearest]!.words.addAll(row.words);
    }
    return merged.values.toList();
  }

  static ParsedCountLine? _parseProductRow(
    _Row row,
    _Columns cols,
    int sheetIndex,
  ) {
    const tol = _columnTolerance / 2;
    final sku = <_Word>[], ean = <_Word>[], desc = <_Word>[], num = <_Word>[];
    for (final w in row.words) {
      if (w.left < cols.eanLeft - tol) {
        sku.add(w);
      } else if (w.left < cols.descLeft - tol) {
        ean.add(w);
      } else if (w.left < cols.priceLeft - _columnTolerance) {
        desc.add(w);
      } else {
        num.add(w);
      }
    }
    if (sku.isEmpty || num.isEmpty) return null;

    final m = _priceQtyRe.firstMatch(_join(num));
    if (m == null || (m.group(1) == null && m.group(3) == null)) return null;

    final description = _join(desc);
    final eanText = _join(ean).replaceAll(' ', '');
    final barcode = _eanRe.hasMatch(eanText) ? eanText : null;
    if (description.isEmpty && barcode == null) return null;

    final price = m.group(1) == null
        ? null
        : int.parse(m.group(1)!.replaceAll(RegExp(r'[ \u00A0]'), '')) * 100 +
              int.parse(m.group(2)!);

    return ParsedCountLine(
      sheetIndex: sheetIndex,
      sku: _join(sku).replaceAll(RegExp(r'\s+'), ''),
      barcode: barcode,
      description: description,
      sizeInches: parseSizeInches(description),
      unitPriceCents: price,
      expectedQty: int.tryParse(m.group(3) ?? '') ?? 0,
    );
  }

  static DateTime? _parseTimestamp(String text) {
    final m = _timestampRe.firstMatch(text);
    if (m == null) return null;
    int g(int i) => int.parse(m.group(i)!);
    return DateTime(g(3), g(2), g(1), g(4), g(5));
  }

  /// Groups words into visual rows (same page, top within ±3pt), sorted
  /// top-to-bottom, then left-to-right.
  static List<_Row> _groupRows(List<_Word> words) {
    final sorted = [...words]
      ..sort((a, b) {
        final byPage = a.page.compareTo(b.page);
        return byPage != 0 ? byPage : a.top.compareTo(b.top);
      });
    final rows = <_Row>[];
    for (final w in sorted) {
      final last = rows.isEmpty ? null : rows.last;
      if (last != null &&
          last.page == w.page &&
          (w.top - last.top).abs() <= _rowTolerance) {
        last.words.add(w);
      } else {
        rows.add(_Row(w.page, w.top)..words.add(w));
      }
    }
    for (final r in rows) {
      r.words.sort((a, b) => a.left.compareTo(b.left));
    }
    return rows;
  }
}

class _Word {
  const _Word(this.page, this.left, this.top, this.right, this.text);

  final int page;
  final double left;
  final double top;
  final double right;
  final String text;
}

class _Row {
  _Row(this.page, this.top);

  final int page;
  final double top;
  final List<_Word> words = [];

  String get text => _join(words);
}

/// X positions of the table columns, taken from the column header row.
class _Columns {
  const _Columns(this.eanLeft, this.descLeft, this.priceLeft);

  final double eanLeft;
  final double descLeft;
  final double priceLeft;

  static _Columns? tryParse(_Row row) {
    double? leftOf(String text) {
      for (final w in row.words) {
        if (w.text == text) return w.left;
      }
      return null;
    }

    final ean = leftOf('EAN');
    final desc = leftOf('Kirjeldus');
    final price = leftOf('Ühiku') ?? leftOf('hind');
    if (ean == null || desc == null || price == null) return null;
    return _Columns(ean, desc, price);
  }
}

/// Joins sorted words, inserting a space only where there is a visual gap.
String _join(List<_Word> words) {
  final b = StringBuffer();
  _Word? prev;
  for (final w in words) {
    if (prev != null &&
        ((w.top - prev.top).abs() > PdfImportService._rowTolerance ||
            w.left - prev.right > 0.5)) {
      b.write(' ');
    }
    b.write(w.text);
    prev = w;
  }
  return b.toString().trim();
}
