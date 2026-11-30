import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/database/app_database.dart';

class CountItemCard extends StatelessWidget {
  const CountItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEditQuantity,
    this.highlighted = false,
  });

  final CountLineItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEditQuantity;

  /// Briefly set after a scan so the matched card stands out.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.countStatusColors;
    final actual = item.actualQty;
    final expected = item.expectedQty;

    final (Color background, Color foreground, Color muted) = actual > expected
        ? (
            status.overContainer,
            status.onOverContainer,
            status.onOverContainer.withValues(alpha: 0.75),
          )
        : actual == expected
        ? (
            status.matchedContainer,
            status.onMatchedContainer,
            status.onMatchedContainer.withValues(alpha: 0.75),
          )
        : (
            scheme.surfaceContainerLowest,
            scheme.onSurface,
            scheme.onSurfaceVariant,
          );

    final barcode = item.barcode;
    final meta = [
      ?item.categoryName,
      if (item.sizeInches != null) '${item.sizeInches}"',
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      color: background,
      elevation: highlighted ? 4 : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: highlighted
            ? BorderSide(color: scheme.primary, width: 3)
            : BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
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
                        barcode ?? 'No barcode',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: muted,
                          fontStyle: barcode == null ? FontStyle.italic : null,
                        ),
                      ),
                      Text(
                        item.sku,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Expected count: $expected',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.description,
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    meta,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Decrease',
                  icon: const Icon(Icons.remove),
                  onPressed: actual > 0 ? onDecrement : null,
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  onPressed: onEditQuantity,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    foregroundColor: foreground,
                    side: BorderSide(color: muted),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  child: Text(
                    '$actual',
                    semanticsLabel: 'Actual count $actual',
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  tooltip: 'Increase',
                  icon: const Icon(Icons.add),
                  onPressed: onIncrement,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
