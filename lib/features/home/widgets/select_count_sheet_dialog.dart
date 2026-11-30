import 'package:material_ui/material_ui.dart';

import '../../../core/utils/count_date.dart';
import '../../../data/database/app_database.dart';

class SelectCountSheetDialog extends StatelessWidget {
  const SelectCountSheetDialog({super.key, required this.sheets});

  final List<CountOrderSummary> sheets;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.description_outlined),
      title: const Text('Choose count sheet'),
      content: SizedBox(
        width: double.maxFinite,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.5,
          ),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: sheets.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final sheet = sheets[index];
              final order = sheet.order;
              return ListTile(
                title: Text(order.title),
                subtitle: Text(
                  [
                    if (order.location.isNotEmpty) order.location,
                    formatCountDate(order.countDate),
                    '${sheet.countedSkus}/${sheet.totalSkus} items counted'
                        ' | Count #${order.id}',
                  ].join('\n'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pop(order),
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
