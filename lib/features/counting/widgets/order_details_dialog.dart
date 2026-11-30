import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/count_date.dart';
import '../../../data/database/app_database.dart';
import '../../../data/providers.dart';

class OrderDetails {
  const OrderDetails({
    required this.title,
    required this.countDate,
    required this.location,
    required this.counterName,
  });

  final String title;

  /// Stored ISO form, see `count_date.dart`.
  final String countDate;
  final String location;
  final String counterName;
}

/// Shows editable order details and saves them. Returns `true` if saved.
Future<bool> editOrderDetails(
  BuildContext context,
  WidgetRef ref, {
  required CountOrder order,
  required String title,
  required String confirmLabel,
  required IconData icon,
}) async {
  final dao = ref.read(countOrdersDaoProvider);
  final details = await showDialog<OrderDetails>(
    context: context,
    builder: (_) => OrderDetailsDialog(
      order: order,
      title: title,
      confirmLabel: confirmLabel,
      icon: icon,
    ),
  );
  if (details == null) return false;
  await dao.updateDetails(
    order.id,
    title: details.title,
    countDate: details.countDate,
    location: details.location,
    counterName: details.counterName,
  );
  return true;
}

class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({
    super.key,
    required this.order,
    required this.title,
    required this.confirmLabel,
    required this.icon,
  });

  final CountOrder order;
  final String title;
  final String confirmLabel;
  final IconData icon;

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.order.title);
  late final _date = TextEditingController(
    text: formatCountDate(widget.order.countDate),
  );
  late final _location = TextEditingController(text: widget.order.location);
  late final _counter = TextEditingController(text: widget.order.counterName);

  @override
  void dispose() {
    for (final c in [_title, _date, _location, _counter]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _pickDate() async {
    final current =
        DateTime.tryParse(parseCountDate(_date.text) ?? '') ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (!mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time?.hour ?? current.hour,
      time?.minute ?? current.minute,
    );
    _date.text = formatCountDate(toIsoMinute(picked));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      OrderDetails(
        title: _title.text.trim(),
        countDate: parseCountDate(_date.text)!,
        location: _location.text.trim(),
        counterName: _counter.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(widget.icon),
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'File name'),
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _date,
              decoration: InputDecoration(
                labelText: 'Count date',
                hintText: 'dd.MM.yyyy HH:mm',
                suffixIcon: IconButton(
                  tooltip: 'Pick date',
                  icon: const Icon(Icons.calendar_today_outlined),
                  onPressed: _pickDate,
                ),
              ),
              keyboardType: TextInputType.datetime,
              textInputAction: TextInputAction.next,
              validator: (v) => parseCountDate(v ?? '') == null
                  ? 'Use dd.MM.yyyy HH:mm'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Location'),
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _counter,
              decoration: const InputDecoration(labelText: 'Name of counter'),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: _required,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
