import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/providers.dart';

enum ScanMode {
  /// Hardware (keyboard wedge) scanner: digits followed by Enter.
  scanner,
  camera,
}

final scanModeProvider = NotifierProvider<ScanModeNotifier, ScanMode>(
  ScanModeNotifier.new,
);

class ScanModeNotifier extends Notifier<ScanMode> {
  @override
  ScanMode build() => ScanMode.scanner;

  void set(ScanMode mode) => state = mode;
}

enum CameraScanMode {
  /// Camera keeps running with duplicate protection and a minimum interval.
  automatic,

  /// Each valid scan, including the first, must be armed with a tap.
  manual,
}

final cameraScanModeProvider =
    NotifierProvider<CameraScanModeNotifier, CameraScanMode>(
      CameraScanModeNotifier.new,
    );

class CameraScanModeNotifier extends Notifier<CameraScanMode> {
  @override
  CameraScanMode build() => CameraScanMode.automatic;

  void set(CameraScanMode mode) => state = mode;
}

final cameraScanDelayProvider =
    NotifierProvider<CameraScanDelayNotifier, Duration>(
      CameraScanDelayNotifier.new,
    );

class CameraScanDelayNotifier extends Notifier<Duration> {
  @override
  Duration build() => const Duration(milliseconds: 1800);

  void setMilliseconds(int value) {
    if (value < 100 || value > 2000) {
      throw RangeError.range(value, 100, 2000, 'value');
    }
    state = Duration(milliseconds: value);
  }
}

/// Search, filter and sort state of the counting screen, per order.
final countingQueryProvider = NotifierProvider.autoDispose
    .family<CountingQueryNotifier, LineItemQuery, int>(
      CountingQueryNotifier.new,
    );

class CountingQueryNotifier extends Notifier<LineItemQuery> {
  CountingQueryNotifier(this.orderId);

  final int orderId;

  @override
  LineItemQuery build() => const LineItemQuery();

  void setSearch(String text) => state = state.copyWith(
    searchText: () => text.trim().isEmpty ? null : text,
  );

  void setStatus(LineItemStatusFilter status) =>
      state = state.copyWith(status: status);

  void setCategory(String? category) =>
      state = state.copyWith(categoryName: () => category);

  void setSize(int? size) => state = state.copyWith(sizeInches: () => size);

  void setSort(LineItemSort sort) => state = state.copyWith(sort: sort);

  /// Clears status, category and size; keeps search text and sort.
  void clearFilters() =>
      state = LineItemQuery(searchText: state.searchText, sort: state.sort);
}

final countingLineItemsProvider = StreamProvider.autoDispose
    .family<List<CountLineItem>, int>((ref, orderId) {
      final query = ref.watch(countingQueryProvider(orderId));
      return ref
          .watch(appDatabaseProvider)
          .countLineItemsDao
          .watchLineItems(orderId, query);
    });

final countingProgressProvider = StreamProvider.autoDispose
    .family<CountProgress, int>(
      (ref, orderId) => ref
          .watch(appDatabaseProvider)
          .countLineItemsDao
          .watchProgress(orderId),
    );

final countingCategoriesProvider = StreamProvider.autoDispose
    .family<List<String>, int>(
      (ref, orderId) => ref
          .watch(appDatabaseProvider)
          .countLineItemsDao
          .watchDistinctCategoryNames(orderId),
    );

final countingSizeProgressProvider = StreamProvider.autoDispose
    .family<Map<int, CountProgress>, int>(
      (ref, orderId) => ref
          .watch(appDatabaseProvider)
          .countLineItemsDao
          .watchSizeProgress(orderId),
    );
