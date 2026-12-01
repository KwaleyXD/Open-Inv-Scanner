import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:inventory_scanner/core/theme/app_theme.dart';
import 'package:inventory_scanner/data/database/app_database.dart';
import 'package:inventory_scanner/data/providers.dart';
import 'package:inventory_scanner/features/counting/camera_scan_gate.dart';
import 'package:inventory_scanner/features/counting/counting_screen.dart';
import 'package:inventory_scanner/features/counting/counting_providers.dart';
import 'package:inventory_scanner/features/counting/scan_feedback.dart';
import 'package:inventory_scanner/features/counting/widgets/camera_scanner_panel.dart';
import 'package:inventory_scanner/features/counting/widgets/count_item_card.dart';
import 'package:inventory_scanner/features/counting/widgets/photo_scan_sheet.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class _FakeScannerPlatform extends MobileScannerPlatform {
  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions options) async =>
      const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.off,
        size: Size(640, 480),
      );
  @override
  Widget buildCameraView() => const SizedBox();
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

class _FakeFeedback implements ScanFeedback {
  final calls = <String>[];

  @override
  Future<void> preload() async {}
  @override
  Future<void> success() async => calls.add('success');
  @override
  Future<void> error() async => calls.add('error');
  @override
  Future<void> notFoundSoft() async => calls.add('soft');
  @override
  Future<void> dispose() async {}
}

void main() {
  late AppDatabase db;
  late int orderId;
  late _FakeFeedback feedback;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    feedback = _FakeFeedback();
    orderId = await db
        .into(db.countOrders)
        .insert(
          CountOrdersCompanion.insert(
            title: 'INV1',
            countDate: '2026-11-30T09:00',
            location: 'L',
            counterName: 'C',
          ),
        );
    Future<void> line(
      int sheet,
      String sku,
      int size,
      String category, {
      String? barcode,
      int actual = 0,
    }) => db
        .into(db.countLineItems)
        .insert(
          CountLineItemsCompanion.insert(
            orderId: orderId,
            sheetIndex: sheet,
            sku: sku,
            description: '$size" TV $sku',
            barcode: Value(barcode),
            categoryName: Value(category),
            sizeInches: Value(size),
            expectedQty: 2,
            actualQty: Value(actual),
          ),
        );
    await line(1, 'SMALL', 32, 'TV 19" or more', barcode: '4006381333931');
    await line(2, 'BIG', 65, 'TV 55" or more', actual: 2);
  });

  tearDown(() => db.close());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          scanFeedbackProvider.overrideWithValue(feedback),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: CountingScreen(orderId: orderId),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<void> settleDb(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
  }

  Color cardColor(WidgetTester tester, String sku) => tester
      .widget<Card>(
        find.descendant(
          of: find.widgetWithText(CountItemCard, sku),
          matching: find.byType(Card),
        ),
      )
      .color!;

  testWidgets('cards show status colors and +/- updates progress', (
    tester,
  ) async {
    await pumpScreen(tester);
    final context = tester.element(find.byType(CountingScreen));
    final status = context.countStatusColors;

    expect(find.text('Scanner'), findsOneWidget);
    expect(find.text('1 (2) | 2 (4)'), findsOneWidget);
    expect(find.text('No barcode'), findsOneWidget);
    expect(find.text('Expected count: 2'), findsNWidgets(2));
    expect(
      cardColor(tester, 'SMALL'),
      Theme.of(context).colorScheme.surfaceContainerLowest,
    );
    expect(cardColor(tester, 'BIG'), status.matchedContainer);

    final big = find.widgetWithText(CountItemCard, 'BIG');
    await tester.tap(
      find.descendant(of: big, matching: find.byTooltip('Increase')),
    );
    await settleDb(tester);
    expect(cardColor(tester, 'BIG'), status.overContainer);
    expect(find.text('1 (2) | 3 (4)'), findsOneWidget);

    await tester.tap(find.descendant(of: big, matching: find.text('3')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('Save'));
    await settleDb(tester);
    expect(cardColor(tester, 'BIG'), status.matchedContainer);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('search and dynamic filter chips narrow the list', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(SearchBar), '4006381');
    await settleDb(tester);
    expect(find.text('SMALL'), findsOneWidget);
    expect(find.text('BIG'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await settleDb(tester);
    await tester.tap(find.byTooltip('Filter & sort'));
    await settleDb(tester);

    expect(find.widgetWithText(FilterChip, 'TV 19" or more'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, '32"  0/1'), findsOneWidget);
    final bigChip = find.widgetWithText(FilterChip, '65"  1/1');
    await tester.ensureVisible(bigChip);
    await tester.pumpAndSettle();
    await tester.tap(bigChip);
    await settleDb(tester);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('BIG'), findsOneWidget);
    expect(find.text('SMALL'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  Future<void> scan(WidgetTester tester, String code) async {
    const keys = {
      '0': LogicalKeyboardKey.digit0,
      '1': LogicalKeyboardKey.digit1,
      '2': LogicalKeyboardKey.digit2,
      '3': LogicalKeyboardKey.digit3,
      '4': LogicalKeyboardKey.digit4,
      '5': LogicalKeyboardKey.digit5,
      '6': LogicalKeyboardKey.digit6,
      '7': LogicalKeyboardKey.digit7,
      '8': LogicalKeyboardKey.digit8,
      '9': LogicalKeyboardKey.digit9,
    };
    for (final c in code.split('')) {
      await tester.sendKeyEvent(keys[c]!);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleDb(tester);
  }

  testWidgets('hardware scan counts and highlights, unknown shows banner', (
    tester,
  ) async {
    await pumpScreen(tester);

    await scan(tester, '4006381333931');
    expect(feedback.calls, ['success']);
    final small = find.widgetWithText(CountItemCard, 'SMALL');
    expect(
      find.descendant(of: small, matching: find.text('1')),
      findsOneWidget,
    );
    expect(tester.widget<CountItemCard>(small).highlighted, isTrue);

    await scan(tester, '1234567');
    expect(feedback.calls, ['success', 'error']);
    expect(find.text('Not on this count sheet'), findsOneWidget);
    expect(find.text('1234567'), findsOneWidget);
    // The unknown code changed nothing.
    expect(find.text('2 (2) | 3 (4)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('photo sheet preselects matches and lists unknown codes', (
    tester,
  ) async {
    final line = (await db.countLineItemsDao.getLineItems(orderId)).first;
    Map<String, int>? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showPhotoScanSheet(
              context,
              counts: {'4006381333931': 2, '999': 1},
              matches: {'4006381333931': line},
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    expect(find.text('999'), findsOneWidget);
    await tester.tap(find.text('Add 2 units'));
    await tester.pumpAndSettle();
    expect(result, {'4006381333931': 2});
  });

  testWidgets(
    'manual camera button stays at the bottom and arms a single scan',
    (tester) async {
      final original = MobileScannerPlatform.instance;
      MobileScannerPlatform.instance = _FakeScannerPlatform();
      addTearDown(() => MobileScannerPlatform.instance = original);
      await pumpScreen(tester);

      expect(find.byTooltip('Tap to scan'), findsNothing);
      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Tap to scan'), findsNothing);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();

      final button = find.byTooltip('Tap to scan');
      expect(button, findsOneWidget);
      final buttonRect = tester.getRect(button);
      final scaffoldRect = tester.getRect(find.byType(Scaffold).first);
      expect(buttonRect.center.dx, closeTo(scaffoldRect.center.dx, 1));
      expect(buttonRect.bottom, greaterThan(scaffoldRect.bottom - 40));
      expect(find.byTooltip('Scan Photo'), findsOneWidget);

      const capture = BarcodeCapture(
        barcodes: [
          Barcode(
            rawValue: '4006381333931',
            corners: [
              Offset(200, 190),
              Offset(440, 190),
              Offset(440, 290),
              Offset(200, 290),
            ],
          ),
        ],
      );
      void detect() => tester
          .widget<MobileScanner>(find.byType(MobileScanner))
          .onDetect!(capture);
      detect();
      await settleDb(tester);
      expect(
        (await db.countLineItemsDao.getLineItems(orderId)).first.actualQty,
        0,
      );

      await tester.tap(button);
      await tester.pump();
      expect(find.byIcon(Icons.center_focus_strong), findsOneWidget);
      detect();
      await settleDb(tester);
      expect(
        (await db.countLineItemsDao.getLineItems(orderId)).first.actualQty,
        1,
      );
      expect(find.byTooltip('Tap to scan'), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      detect();
      await settleDb(tester);
      expect(
        (await db.countLineItemsDao.getLineItems(orderId)).first.actualQty,
        1,
      );

      await tester.tap(find.text('Automatic'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Tap to scan'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'camera manual mode requires a tap and delay slider updates its full range',
    (tester) async {
      final original = MobileScannerPlatform.instance;
      MobileScannerPlatform.instance = _FakeScannerPlatform();
      addTearDown(() => MobileScannerPlatform.instance = original);
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final validScans = <String>[];
      final gate = CameraScanGate();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: CameraScannerPanel(
                gate: gate,
                onGateChanged: () {},
                onBarcode: (code) async {
                  validScans.add(code);
                  return true;
                },
                onPhotoBarcodes: (_) async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();
      const capture = BarcodeCapture(
        barcodes: [
          Barcode(
            rawValue: 'outside',
            corners: [
              Offset(100, 10),
              Offset(500, 10),
              Offset(500, 80),
              Offset(100, 80),
            ],
          ),
          Barcode(
            rawValue: '4006381333931',
            corners: [
              Offset(100, 160),
              Offset(500, 160),
              Offset(500, 300),
              Offset(100, 300),
            ],
          ),
        ],
      );
      const outsideCapture = BarcodeCapture(
        barcodes: [
          Barcode(
            rawValue: 'outside',
            corners: [
              Offset(100, 10),
              Offset(500, 10),
              Offset(500, 80),
              Offset(100, 80),
            ],
          ),
        ],
      );
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        capture,
      );
      await tester.pumpAndSettle();
      expect(validScans, isEmpty);
      gate.arm();
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        outsideCapture,
      );
      await tester.pumpAndSettle();
      expect(validScans, isEmpty);
      expect(gate.isArmed, isTrue);
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        capture,
      );
      await tester.pumpAndSettle();
      expect(validScans, ['4006381333931']);
      expect(gate.isArmed, isFalse);

      tester.widget<Slider>(find.byType(Slider)).onChanged!(0.1);
      await tester.pumpAndSettle();
      expect(
        container.read(cameraScanDelayProvider),
        const Duration(milliseconds: 100),
      );
      expect(find.text('Minimum scan delay: 0.1 s'), findsOneWidget);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(2);
      await tester.pumpAndSettle();
      expect(
        container.read(cameraScanDelayProvider),
        const Duration(seconds: 2),
      );
      expect(find.text('Minimum scan delay: 2.0 s'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
