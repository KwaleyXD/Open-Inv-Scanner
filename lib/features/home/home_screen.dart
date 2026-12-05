import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/mark_all_correct_provider.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../counting/counting_screen.dart';
import '../counting/widgets/order_details_dialog.dart';
import '../results/count_results_screen.dart';
import 'widgets/import_dialogs.dart';
import 'widgets/select_count_sheet_dialog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showMessage(BuildContext context, String? message) {
    if (message == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startCounting(BuildContext context, WidgetRef ref) async {
    final List<CountOrderSummary> sheets;
    try {
      sheets = await ref.read(countOrdersDaoProvider).getOrderSummaries();
    } catch (e) {
      if (context.mounted) {
        _showMessage(context, 'Could not load count sheets: $e');
      }
      return;
    }
    if (!context.mounted) return;
    if (sheets.isEmpty) {
      _showMessage(context, 'Import a count sheet first');
      return;
    }
    final order = sheets.length == 1
        ? sheets.single.order
        : await showDialog<CountOrder>(
            context: context,
            builder: (_) => SelectCountSheetDialog(sheets: sheets),
          );
    if (order == null || !context.mounted) return;
    final saved = await editOrderDetails(
      context,
      ref,
      order: order,
      title: 'Start counting',
      confirmLabel: 'Start',
      icon: Icons.qr_code_scanner,
    );
    if (!saved || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CountingScreen(orderId: order.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = [
      _ActionTile(
        icon: Icons.inventory_2_outlined,
        label: 'Import master data',
        onPressed: () async {
          final message = await showImportMasterDataDialog(context, ref);
          if (context.mounted) _showMessage(context, message);
        },
      ),
      _ActionTile(
        icon: Icons.picture_as_pdf_outlined,
        label: 'Import count sheet',
        onPressed: () async {
          final message = await showImportCountSheetDialog(context, ref);
          if (context.mounted) _showMessage(context, message);
        },
      ),
      _ActionTile(
        icon: Icons.qr_code_scanner,
        label: 'Start counting',
        onPressed: () => _startCounting(context, ref),
      ),
      _ActionTile(
        icon: Icons.fact_check_outlined,
        label: 'View count results',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CountResultsScreen()),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Scanner')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: tiles,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showSettings(context),
                      icon: const Icon(Icons.settings_outlined),
                      label: const Text('Settings'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _SettingsSheet(),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.all(16),
          textStyle: theme.textTheme.titleMedium,
          iconSize: 48,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: theme.textTheme.titleLarge),
            const SizedBox(height: 24),
            Text('Theme', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_outlined),
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                ],
                selected: {ref.watch(themeModeProvider)},
                onSelectionChanged: (s) =>
                    ref.read(themeModeProvider.notifier).setThemeMode(s.first),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark all correct button'),
              subtitle: const Text(
                'Show a button on each count result to set every quantity '
                'to its expected value',
              ),
              value: ref.watch(markAllCorrectEnabledProvider),
              onChanged: ref.read(markAllCorrectEnabledProvider.notifier).set,
            ),
          ],
        ),
      ),
    );
  }
}
