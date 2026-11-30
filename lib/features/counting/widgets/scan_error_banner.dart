import 'package:material_ui/material_ui.dart';

/// Compact error card for a hardware-scanned code that is not in the order.
class ScanErrorBanner extends StatelessWidget {
  const ScanErrorBanner({
    super.key,
    required this.barcode,
    required this.onDismiss,
  });

  final String barcode;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.errorContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Not on this count sheet',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  SelectableText(
                    barcode,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onErrorContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              color: scheme.onErrorContainer,
              icon: const Icon(Icons.close),
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}
