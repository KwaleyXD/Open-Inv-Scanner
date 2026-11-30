import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Shared pick → parse → preview → save flow for the import dialogs.
///
/// Pops with the success message returned by [onReplace] / [onImport].
class ImportFileDialog<T> extends StatefulWidget {
  const ImportFileDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.extension,
    required this.parse,
    required this.count,
    required this.onReplace,
    required this.onImport,
    this.canReplace,
    this.replaceHint,
  });

  final String title;
  final IconData icon;
  final String extension;
  final Future<T> Function(Uint8List bytes, String fileName) parse;
  final int Function(T parsed) count;
  final Future<String> Function(T parsed) onReplace;
  final Future<String> Function(T parsed) onImport;
  final bool Function(T parsed)? canReplace;
  final String? replaceHint;

  @override
  State<ImportFileDialog<T>> createState() => _ImportFileDialogState<T>();
}

class _ImportFileDialogState<T> extends State<ImportFileDialog<T>> {
  final _fileName = TextEditingController();
  final _total = TextEditingController();
  T? _parsed;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _fileName.dispose();
    _total.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [widget.extension],
    );
    if (file == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _parsed = null;
      _fileName.text = file.name;
      _total.clear();
    });
    try {
      final parsed = await widget.parse(await file.readAsBytes(), file.name);
      if (!mounted) return;
      setState(() {
        _parsed = parsed;
        _total.text = '${widget.count(parsed)}';
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not read file: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(Future<String> Function(T parsed) action) async {
    final parsed = _parsed as T;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await action(parsed);
      if (mounted) Navigator.of(context).pop(message);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Import failed: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsed = _parsed;
    final ready = !_busy && parsed != null && widget.count(parsed) > 0;
    final canReplace = ready && (widget.canReplace?.call(parsed as T) ?? true);

    return AlertDialog(
      icon: Icon(widget.icon),
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _fileName,
            readOnly: true,
            onTap: _busy ? null : _pick,
            decoration: InputDecoration(
              labelText: 'File name',
              hintText: 'Choose a .${widget.extension} file',
              suffixIcon: IconButton(
                tooltip: 'Choose file',
                icon: const Icon(Icons.folder_open_outlined),
                onPressed: _busy ? null : _pick,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _total,
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Total'),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (widget.replaceHint != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.replaceHint!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.tonal(
          onPressed: canReplace ? () => _save(widget.onReplace) : null,
          child: const Text('Replace'),
        ),
        FilledButton(
          onPressed: ready ? () => _save(widget.onImport) : null,
          child: const Text('Import'),
        ),
      ],
    );
  }
}
