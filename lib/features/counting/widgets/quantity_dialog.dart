import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for a whole quantity. Returns `null` if cancelled.
Future<int?> showQuantityDialog(
  BuildContext context, {
  required String title,
  required int initial,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _QuantityDialog(title: title, initial: initial),
  );
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.title, required this.initial});

  final String title;
  final int initial;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final _controller = TextEditingController(text: '${widget.initial}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.initial}'.length,
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _value => int.tryParse(_controller.text);

  void _submit() {
    final value = _value;
    if (value != null) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.dialpad),
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
        decoration: const InputDecoration(labelText: 'Actual count'),
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _value == null ? null : _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
