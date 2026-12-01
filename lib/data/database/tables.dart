import 'package:drift/drift.dart';

/// Product master data imported from the client's item list.
class MasterItems extends Table {
  TextColumn get barcode => text()();
  TextColumn get productName => text()();
  TextColumn get uom => text()();
  IntColumn get sellingPriceCents => integer()();

  @override
  Set<Column<Object>> get primaryKey => {barcode};
}

class CountOrders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get countDate => text()();
  TextColumn get location => text()();
  TextColumn get counterName => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'idx_count_line_items_barcode', columns: {#barcode})
@TableIndex(name: 'idx_count_line_items_order_id', columns: {#orderId})
class CountLineItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId =>
      integer().references(CountOrders, #id, onDelete: KeyAction.cascade)();
  IntColumn get sheetIndex => integer()();
  TextColumn get barcode => text().nullable()();
  TextColumn get sku => text()();
  TextColumn get description => text()();
  TextColumn get categoryCode => text().nullable()();
  TextColumn get categoryName => text().nullable()();
  IntColumn get sizeInches => integer().nullable()();
  IntColumn get expectedQty => integer()();
  IntColumn get unitPriceCents => integer().nullable()();
  IntColumn get actualQty => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastScannedAt => dateTime().nullable()();
}
