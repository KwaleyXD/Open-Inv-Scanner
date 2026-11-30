import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';

/// Lets the user confirm the barcodes found in a photo. Returns the
/// selected barcodes with how many times each was seen, or `null` if
/// dismissed.
Future<Map<String, int>?> showPhotoScanSheet(
  BuildContext context, {
  required Map<String, int> counts,
  required Map<String, CountLineItem> matches,
}) {
  return showModalBottomSheet<Map<String, int>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => PhotoScanSheet(counts: counts, matches: matches),
  );
}

class PhotoScanSheet extends StatefulWidget {
  const PhotoScanSheet({
    super.key,
    required this.counts,
    required this.matches,
  });

  final Map<String, int> counts;
  final Map<String, CountLineItem> matches;

  @override
  State<PhotoScanSheet> createState() => _PhotoScanSheetState();
}

class _PhotoScanSheetState extends State<PhotoScanSheet> {
  late final _found = [
    for (final code in widget.counts.keys)
      if (widget.matches.containsKey(code)) code,
  ];
  late final _unknown = [
    for (final code in widget.counts.keys)
      if (!widget.matches.containsKey(code)) code,
  ];
  late final _selected = {..._found};

  int get _selectedUnits =>
      _selected.fold(0, (sum, code) => sum + widget.counts[code]!);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Barcodes in photo', style: theme.textTheme.titleLarge),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (_found.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'None of the barcodes are on this count sheet.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                for (final code in _found)
                  CheckboxListTile(
                    value: _selected.contains(code),
                    onChanged: (checked) => setState(
                      () => checked == true
                          ? _selected.add(code)
                          : _selected.remove(code),
                    ),
                    title: Text(widget.matches[code]!.sku),
                    subtitle: Text(
                      '${widget.matches[code]!.description}\n$code',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    secondary: Text(
                      '+${widget.counts[code]}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                if (_unknown.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                    child: Text(
                      'Not on this count sheet',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
                  for (final code in _unknown)
                    ListTile(
                      leading: Icon(Icons.error_outline, color: scheme.error),
                      title: Text(code),
                      trailing: Text('×${widget.counts[code]}'),
                    ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: FilledButton.icon(
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.of(context).pop({
                      for (final code in _selected) code: widget.counts[code]!,
                    }),
              icon: const Icon(Icons.add),
              label: Text(
                _selected.isEmpty
                    ? 'Nothing selected'
                    : 'Add $_selectedUnits '
                          '${_selectedUnits == 1 ? 'unit' : 'units'}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
