import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/services/csv_import_service.dart';
import '../../../data/services/pdf_import_service.dart';
import 'import_file_dialog.dart';

/// Returns a success message, or `null` if cancelled.
Future<String?> showImportMasterDataDialog(
  BuildContext context,
  WidgetRef ref,
) {
  final service = ref.read(csvImportServiceProvider);
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ImportFileDialog<List<MasterItem>>(
      title: 'Import master data',
      icon: Icons.inventory_2_outlined,
      extension: 'csv',
      parse: (bytes, _) => CsvImportService.parseBytesInBackground(bytes),
      count: (items) => items.length,
      replaceHint:
          'Replace clears the existing catalog. Import adds new and updates '
          'existing barcodes.',
      onReplace: (items) async {
        final n = await service.saveMasterItems(
          items,
          mode: MasterImportMode.replaceAll,
        );
        return 'Master data replaced: $n items';
      },
      onImport: (items) async {
        final n = await service.saveMasterItems(items);
        return 'Master data imported: $n items';
      },
    ),
  );
}

/// Returns a success message, or `null` if cancelled.
Future<String?> showImportCountSheetDialog(
  BuildContext context,
  WidgetRef ref,
) {
  final service = ref.read(pdfImportServiceProvider);
  String describe(PdfImportResult r) =>
      '${r.metadata.documentId ?? 'Count sheet'}: ${r.lines.length} lines, '
      '${r.masterMatchCount} matched to master data';

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ImportFileDialog<ParsedCountSheet>(
      title: 'Import count sheet',
      icon: Icons.picture_as_pdf_outlined,
      extension: 'pdf',
      parse: (bytes, name) =>
          PdfImportService.parseBytesInBackground(bytes, fileName: name),
      count: (sheet) => sheet.lines.length,
      canReplace: (sheet) => sheet.metadata.documentId != null,
      replaceHint:
          'Replace deletes saved counts with the same document ID. Import '
          'adds a new count.',
      onReplace: (sheet) async =>
          'Replaced ${describe(await service.save(sheet, replaceExisting: true))}',
      onImport: (sheet) async =>
          'Imported ${describe(await service.save(sheet))}',
    ),
  );
}
