import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../counting_providers.dart';

Future<void> showCountFilterSheet(BuildContext context, int orderId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => CountFilterSheet(orderId: orderId),
  );
}

const _statusLabels = {
  LineItemStatusFilter.all: 'All',
  LineItemStatusFilter.uncounted: 'Uncounted',
  LineItemStatusFilter.under: 'Under',
  LineItemStatusFilter.over: 'Over',
  LineItemStatusFilter.matched: 'Matched',
};

const _sortLabels = {
  LineItemSort.sheetIndexAsc: 'Sheet order',
  LineItemSort.sizeInchesAsc: 'Size: Small → Large',
  LineItemSort.sizeInchesDesc: 'Size: Large → Small',
  LineItemSort.discrepanciesFirst: 'Discrepancies first',
  LineItemSort.lastScannedDesc: 'Recently scanned',
};

/// Filters apply live; categories and sizes come from the order's lines.
class CountFilterSheet extends ConsumerWidget {
  const CountFilterSheet({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final query = ref.watch(countingQueryProvider(orderId));
    final notifier = ref.read(countingQueryProvider(orderId).notifier);
    final categories =
        ref.watch(countingCategoriesProvider(orderId)).value ?? const [];
    final sizes =
        ref.watch(countingSizeProgressProvider(orderId)).value ?? const {};

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter & sort',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: query.hasFilters ? notifier.clearFilters : null,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                _Section(
                  title: 'Count status',
                  children: [
                    for (final MapEntry(key: status, value: label)
                        in _statusLabels.entries)
                      FilterChip(
                        label: Text(label),
                        selected: query.status == status,
                        onSelected: (_) => notifier.setStatus(status),
                      ),
                  ],
                ),
                if (categories.isNotEmpty)
                  _Section(
                    title: 'Category / Group',
                    children: [
                      for (final category in categories)
                        FilterChip(
                          label: Text(category),
                          selected: query.categoryName == category,
                          onSelected: (selected) =>
                              notifier.setCategory(selected ? category : null),
                        ),
                    ],
                  ),
                if (sizes.isNotEmpty)
                  _Section(
                    title: 'TV / Screen size',
                    children: [
                      for (final MapEntry(key: size, value: progress)
                          in sizes.entries)
                        FilterChip(
                          label: Text(
                            '$size"  ${progress.countedSkus}/'
                            '${progress.totalSkus}',
                          ),
                          selected: query.sizeInches == size,
                          onSelected: (selected) =>
                              notifier.setSize(selected ? size : null),
                        ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                  child: Text('Sort order', style: theme.textTheme.titleSmall),
                ),
                RadioGroup<LineItemSort>(
                  groupValue: query.sort,
                  onChanged: (sort) {
                    if (sort != null) notifier.setSort(sort);
                  },
                  child: Column(
                    children: [
                      for (final MapEntry(key: sort, value: label)
                          in _sortLabels.entries)
                        RadioListTile<LineItemSort>(
                          value: sort,
                          title: Text(label),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}
