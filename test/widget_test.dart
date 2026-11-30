import 'package:dynamic_color_testing/dynamic_color_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:inventory_scanner/core/theme/app_theme.dart';
import 'package:inventory_scanner/core/theme/theme_mode_provider.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/providers.dart';
import 'package:inventory_scanner/features/results/count_results_screen.dart';
import 'package:inventory_scanner/main.dart';

void main() {
  setUp(() => DynamicColorTestingUtils.setMockDynamicColors());

  Future<BuildContext> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: InventoryScannerApp()));
    await tester.pumpAndSettle();
    return tester.element(find.text('Inventory Scanner'));
  }

  Future<void> setMode(
    WidgetTester tester,
    BuildContext context,
    ThemeMode mode,
  ) async {
    ProviderScope.containerOf(context)
        .read(themeModeProvider.notifier)
        .setThemeMode(mode);
    await tester.pumpAndSettle();
  }

  testWidgets('uses the system palette for light and dark themes', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    DynamicColorTestingUtils.setMockDynamicColors(
      corePalette: SampleCorePalettes.green,
    );
    final context = await pumpApp(tester);

    expect(
      Theme.of(context).colorScheme,
      SampleColorSchemes.green(Brightness.light),
    );
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      Theme.of(context).colorScheme,
      SampleColorSchemes.green(Brightness.dark),
    );

    await setMode(tester, context, ThemeMode.light);
    var theme = Theme.of(context);
    expect(theme.colorScheme, SampleColorSchemes.green(Brightness.light));
    expect(
      theme.extension<CountStatusColors>()!.matchedContainer,
      CountStatusColors.light.matchedContainer,
    );
    expect(
      theme.extension<CountStatusColors>()!.overContainer,
      CountStatusColors.light.overContainer,
    );

    await setMode(tester, context, ThemeMode.dark);
    theme = Theme.of(context);
    expect(theme.colorScheme, SampleColorSchemes.green(Brightness.dark));
    expect(
      theme.extension<CountStatusColors>()!.matchedContainer,
      CountStatusColors.dark.matchedContainer,
    );
    expect(
      theme.extension<CountStatusColors>()!.overContainer,
      CountStatusColors.dark.overContainer,
    );
  });

  testWidgets('uses the desktop accent when no core palette is available', (
    tester,
  ) async {
    DynamicColorTestingUtils.setMockDynamicColors(accentColor: Colors.blue);
    final context = await pumpApp(tester);

    await setMode(tester, context, ThemeMode.light);
    expect(
      Theme.of(context).colorScheme,
      ColorScheme.fromSeed(seedColor: Colors.blue),
    );
    await setMode(tester, context, ThemeMode.dark);
    expect(
      Theme.of(context).colorScheme,
      ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
    );
  });

  testWidgets('falls back to the existing palette without dynamic colors', (
    tester,
  ) async {
    final context = await pumpApp(tester);

    await setMode(tester, context, ThemeMode.light);
    expect(
      Theme.of(context).colorScheme,
      ColorScheme.fromSeed(seedColor: AppTheme.seedColor),
    );
    await setMode(tester, context, ThemeMode.dark);
    expect(
      Theme.of(context).colorScheme,
      ColorScheme.fromSeed(
        seedColor: AppTheme.seedColor,
        brightness: Brightness.dark,
      ),
    );
  });

  testWidgets('refreshes the palette on resume without leaving the route', (
    tester,
  ) async {
    DynamicColorTestingUtils.setMockDynamicColors(
      corePalette: SampleCorePalettes.green,
    );
    final context = await pumpApp(tester);
    await setMode(tester, context, ThemeMode.light);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Active count')),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Active count'))).colorScheme,
      SampleColorSchemes.green(Brightness.light),
    );

    DynamicColorTestingUtils.setMockDynamicColors(
      corePalette: SampleCorePalettes.orange,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Active count'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Active count'))).colorScheme,
      SampleColorSchemes.orange(Brightness.light),
    );
  });

  testWidgets('home shows action tiles and switches theme mode', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: InventoryScannerApp()));

    final context = tester.element(find.text('Inventory Scanner'));
    expect(Theme.of(context).useMaterial3, isTrue);
    expect(context.countStatusColors, isNotNull);
    for (final label in [
      'Import master data',
      'Import count sheet',
      'Start counting',
      'View count results',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.ensureVisible(find.text('Settings'));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(context);
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('results card shows progress and filters by status', (
    tester,
  ) async {
    CountOrderSummary summary(int id, {required bool done}) =>
        CountOrderSummary(
          order: CountOrder(
            id: id,
            title: 'INV$id',
            countDate: '2026-01-08T09:30',
            location: 'Store $id',
            counterName: 'Counter',
            isCompleted: done,
            createdAt: DateTime(2026),
          ),
          totalSkus: 35,
          countedSkus: 12,
          scannedUnits: 40,
          expectedUnits: 90,
        );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          countOrderSummariesProvider.overrideWith(
            (ref) =>
                Stream.value([summary(1, done: false), summary(2, done: true)]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const CountResultsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('INV1'), findsOneWidget);
    expect(find.text('INV2'), findsOneWidget);
    expect(find.text('08.01.2026 09:30'), findsNWidgets(2));
    expect(find.text('12 (35) / 40 (90)'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('INV1'), findsNothing);
    expect(find.text('INV2'), findsOneWidget);
  });
}
