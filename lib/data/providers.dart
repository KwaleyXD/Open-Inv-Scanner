import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'services/csv_export_service.dart';
import 'services/csv_import_service.dart';
import 'services/pdf_import_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final csvImportServiceProvider = Provider(
  (ref) => CsvImportService(ref.watch(appDatabaseProvider)),
);

final pdfImportServiceProvider = Provider(
  (ref) => PdfImportService(ref.watch(appDatabaseProvider)),
);

final csvExportServiceProvider = Provider(
  (ref) => CsvExportService(ref.watch(appDatabaseProvider)),
);

final countOrdersDaoProvider = Provider(
  (ref) => ref.watch(appDatabaseProvider).countOrdersDao,
);

final countLineItemsDaoProvider = Provider(
  (ref) => ref.watch(appDatabaseProvider).countLineItemsDao,
);

final countOrderSummariesProvider = StreamProvider<List<CountOrderSummary>>(
  (ref) => ref.watch(countOrdersDaoProvider).watchOrderSummaries(),
);
