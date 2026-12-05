import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/mark_all_correct_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/count_date.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/services/csv_export_service.dart';
import '../counting/counting_screen.dart';
import '../counting/widgets/order_details_dialog.dart';

enum OrderStatusFilter {
  all('All'),
  inProgress('In progress'),
  completed('Completed');

  const OrderStatusFilter(this.label);
  final String label;

  bool matches(CountOrder order) => switch (this) {
    all => true,
    inProgress => !order.isCompleted,
    completed => order.isCompleted,
  };
}

final orderStatusFilterProvider =
    NotifierProvider<OrderStatusFilterNotifier, OrderStatusFilter>(
      OrderStatusFilterNotifier.new,
    );

class OrderStatusFilterNotifier extends Notifier<OrderStatusFilter> {
  @override
  OrderStatusFilter build() => OrderStatusFilter.all;

  void set(OrderStatusFilter filter) => state = filter;
}

final filteredOrderSummariesProvider =
    Provider<AsyncValue<List<CountOrderSummary>>>((ref) {
      final filter = ref.watch(orderStatusFilterProvider);
      return ref
          .watch(countOrderSummariesProvider)
          .whenData(
            (list) => list.where((s) => filter.matches(s.order)).toList(),
          );
    });

class CountResultsScreen extends ConsumerWidget {
  const CountResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(orderStatusFilterProvider);
    final summaries = ref.watch(filteredOrderSummariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Count results'),
        actions: [
          MenuAnchor(
            alignmentOffset: const Offset(-96, 0),
            menuChildren: [
              for (final f in OrderStatusFilter.values)
                MenuItemButton(
                  leadingIcon: Icon(
                    f == filter
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  onPressed: () =>
                      ref.read(orderStatusFilterProvider.notifier).set(f),
                  child: Text(f.label),
                ),
            ],
            builder: (context, controller, _) => IconButton(
              tooltip: 'Filter',
              isSelected: filter != OrderStatusFilter.all,
              icon: const Icon(Icons.filter_list),
              selectedIcon: const Icon(Icons.filter_list_alt),
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: switch (summaries) {
        AsyncData(value: final list) when list.isEmpty => _EmptyState(
          filtered: filter != OrderStatusFilter.all,
        ),
        AsyncData(value: final list) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) =>
              _OrderCard(key: ValueKey(list[i].order.id), summary: list[i]),
        ),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load counts: $error'),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fact_check_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              filtered ? 'No counts match this filter' : 'No counts yet',
              style: theme.textTheme.titleMedium,
            ),
            if (!filtered) ...[
              const SizedBox(height: 8),
              Text(
                'Import a count sheet to get started.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({super.key, required this.summary});

  final CountOrderSummary summary;

  CountOrder get order => summary.order;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final bytes = await ref
          .read(csvExportServiceProvider)
          .buildInventoryCsvBytes(order.id);
      final uri = await FilePicker.saveFile(
        fileName: CsvExportService.fileNameFor(order),
        bytes: bytes,
        mimeType: 'text/csv',
      );
      if (uri != null && context.mounted) {
        _showMessage(
          context,
          'Exported ${CsvExportService.fileNameFor(order)}',
        );
      }
    } catch (e) {
      if (context.mounted) _showMessage(context, 'Export failed: $e');
    }
  }

  Future<void> _markAllCorrect(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.done_all),
        title: const Text('Mark all correct?'),
        content: Text(
          'Every item in "${order.title}" will be set to its expected '
          'quantity, replacing the counted quantities.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Mark all correct'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(countLineItemsDaoProvider).markAllCorrect(order.id);
    if (context.mounted) _showMessage(context, 'All items marked correct');
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Delete count?'),
        content: Text(
          '"${order.title}" and all its counted quantities will be '
          'permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(countOrdersDaoProvider).deleteOrder(order.id);
    if (context.mounted) _showMessage(context, 'Count deleted');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.countStatusColors;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final progress = summary.totalSkus == 0
        ? 0.0
        : summary.countedSkus / summary.totalSkus;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCountDate(order.countDate),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(order.title, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Export CSV',
                  icon: const Icon(Icons.ios_share),
                  onPressed: () => _export(context, ref),
                ),
                IconButton(
                  tooltip: 'Edit details',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => editOrderDetails(
                    context,
                    ref,
                    order: order,
                    title: 'Edit count',
                    confirmLabel: 'Save',
                    icon: Icons.edit_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.place_outlined, text: order.location),
            const SizedBox(height: 4),
            _InfoRow(icon: Icons.person_outline, text: order.counterName),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${summary.countedSkus} (${summary.totalSkus}) / '
                          '${summary.scannedUnits} (${summary.expectedUnits})',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (order.isCompleted)
                        Chip(
                          avatar: Icon(
                            Icons.check_circle,
                            color: status.onMatchedContainer,
                          ),
                          label: const Text('Done'),
                          labelStyle: TextStyle(
                            color: status.onMatchedContainer,
                          ),
                          backgroundColor: status.matchedContainer,
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  Text('Counted SKUs (total) / units (expected)', style: muted),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 12),
                  if (ref.watch(markAllCorrectEnabledProvider)) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _markAllCorrect(context, ref),
                        icon: const Icon(Icons.done_all),
                        label: const Text('Mark all correct'),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      IconButton.outlined(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, ref),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: status.matchedContainer,
                            foregroundColor: status.onMatchedContainer,
                          ),
                          onPressed: order.isCompleted
                              ? null
                              : () => ref
                                    .read(countOrdersDaoProvider)
                                    .setCompleted(order.id),
                          child: const Text('Mark as done'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CountingScreen(orderId: order.id),
                            ),
                          ),
                          child: const Text('Continue count'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.isEmpty ? '—' : text,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
