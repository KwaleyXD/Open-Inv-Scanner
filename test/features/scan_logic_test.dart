import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/features/counting/camera_scan_gate.dart';
import 'package:inventory_scanner/features/counting/hid_scanner_listener.dart';

void main() {
  Duration ms(int v) => Duration(milliseconds: v);

  List<Offset> corners(Rect rect) => [
    rect.topLeft,
    rect.topRight,
    rect.bottomRight,
    rect.bottomLeft,
  ];

  test('live guide requires at least 80% of the barcode area', () {
    bool inside(Rect barcode) => barcodeInsideGuide(
      corners: corners(barcode),
      cameraSize: const Size(200, 200),
      previewSize: const Size(200, 200),
      guide: const Rect.fromLTWH(50, 50, 100, 100),
    );

    expect(inside(const Rect.fromLTWH(50, 50, 100, 100)), isTrue);
    expect(inside(const Rect.fromLTWH(30, 50, 100, 100)), isTrue);
    expect(inside(const Rect.fromLTWH(29, 50, 100, 100)), isFalse);
    expect(inside(const Rect.fromLTWH(40, 40, 100, 100)), isTrue);
    expect(inside(const Rect.fromLTWH(39, 39, 100, 100)), isFalse);
    expect(inside(const Rect.fromLTWH(160, 50, 30, 30)), isFalse);
  });

  test(
    'guide overlap uses the rotated barcode shape, not its bounding box',
    () {
      const guide = Rect.fromLTWH(0, 0, 100, 100);
      bool inside(List<Offset> points) => barcodeInsideGuide(
        corners: points,
        cameraSize: const Size(100, 100),
        previewSize: const Size(100, 100),
        guide: guide,
      );

      expect(
        inside(const [
          Offset(-20, 50),
          Offset(50, -20),
          Offset(120, 50),
          Offset(50, 120),
        ]),
        isTrue,
      );
      expect(
        inside(const [
          Offset(-50, 50),
          Offset(50, -50),
          Offset(150, 50),
          Offset(50, 150),
        ]),
        isFalse,
      );
    },
  );

  test('guide mapping accounts for cover cropping and missing geometry', () {
    bool inside(List<Offset> points, Size camera) => barcodeInsideGuide(
      corners: points,
      cameraSize: camera,
      previewSize: const Size(400, 200),
      guide: const Rect.fromLTWH(80, 52, 240, 96),
    );

    expect(
      inside(
        corners(const Rect.fromLTWH(80, 152, 240, 96)),
        const Size(400, 400),
      ),
      isTrue,
    );
    expect(
      inside(
        corners(const Rect.fromLTWH(80, 52, 240, 96)),
        const Size(400, 400),
      ),
      isFalse,
    );
    expect(
      inside(
        corners(const Rect.fromLTWH(160, 104, 480, 192)),
        const Size(800, 400),
      ),
      isTrue,
    );
    expect(inside(const [], const Size(400, 400)), isFalse);
    expect(inside(corners(Rect.zero), const Size(400, 400)), isFalse);
    expect(
      inside(corners(const Rect.fromLTWH(1, 1, 10, 10)), Size.zero),
      isFalse,
    );
  });

  test('out-of-guide sightings keep the automatic cooldown active', () async {
    var now = DateTime(2026);
    final gate = CameraScanGate(now: () => now);
    final scanned = <String>[];
    Future<void> detect(List<String> eligible, List<String> sighted) =>
        gate.handle(
          eligible,
          sightedCodes: sighted,
          manual: false,
          minimumDelay: ms(100),
          onBarcode: (code) async {
            scanned.add(code);
            return true;
          },
        );
    await detect(['A'], ['A']);
    now = now.add(ms(1000));
    await detect([], ['A']);
    now = now.add(ms(1000));
    await detect(['A'], ['A']);
    expect(scanned, ['A']);
    now = now.add(ms(1800));
    await detect(['A'], ['A']);
    expect(scanned, ['A', 'A']);
  });

  test('HID buffer accepts fast keystrokes and drops slow typing', () {
    final buffer = HidScanBuffer();
    for (final (i, c) in '4006381'.split('').indexed) {
      buffer.addCharacter(c, ms(1000 + i * 8));
    }
    expect(buffer.submit(ms(1060)), '4006381');

    // A human typing: each key is >60ms apart, so only the last survives.
    buffer
      ..addCharacter('1', ms(2000))
      ..addCharacter('2', ms(2200))
      ..addCharacter('3', ms(2400));
    expect(buffer.submit(ms(2420)), isNull);

    // Enter long after the last key is not part of a scan.
    buffer
      ..addCharacter('7', ms(3000))
      ..addCharacter('8', ms(3010))
      ..addCharacter('9', ms(3020));
    expect(buffer.submit(ms(3500)), isNull);
  });

  test('camera cooldown is per barcode and restarts while in view', () {
    final cooldown = BarcodeCooldown();
    final t0 = DateTime(2026);
    DateTime at(int v) => t0.add(ms(v));

    expect(cooldown.accept('A', at(0)), isTrue);
    expect(cooldown.accept('B', at(100)), isTrue);
    expect(cooldown.accept('A', at(1000)), isFalse);
    // Still in view at 1000ms, so the cooldown runs until 2800ms.
    expect(cooldown.accept('A', at(2000)), isFalse);
    expect(cooldown.accept('A', at(3900)), isTrue);
  });

  test(
    'automatic scans respect both delay endpoints without losing pending codes',
    () async {
      for (final delayMs in [100, 2000]) {
        var now = DateTime(2026);
        final gate = CameraScanGate(now: () => now);
        final scanned = <String>[];
        Future<void> detect(List<String> codes) => gate.handle(
          codes,
          manual: false,
          minimumDelay: ms(delayMs),
          onBarcode: (code) async {
            scanned.add(code);
            return code != 'unknown';
          },
        );
        await detect(['unknown', 'A', 'B']);
        expect(scanned, ['unknown', 'A']);
        now = now.add(ms(delayMs - 1));
        await detect(['B']);
        expect(scanned, ['unknown', 'A']);
        now = now.add(ms(1));
        await detect(['B']);
        expect(scanned, ['unknown', 'A', 'B']);
      }
    },
  );

  test(
    'a held barcode cannot repeat or bypass protection through its UPC alias',
    () async {
      var now = DateTime(2026);
      final gate = CameraScanGate(now: () => now);
      final scanned = <String>[];
      Future<void> detect(String code) => gate.handle(
        [code],
        manual: false,
        minimumDelay: ms(100),
        onBarcode: (code) async {
          scanned.add(code);
          return true;
        },
      );
      await detect('195950387032');
      for (var i = 0; i < 10; i++) {
        now = now.add(ms(500));
        await detect('0195950387032');
      }
      expect(scanned, ['195950387032']);
      now = now.add(ms(1800));
      await detect('195950387032');
      expect(scanned.length, 2);
    },
  );

  test(
    'manual scans require a tap for the first and each later valid scan',
    () async {
      var now = DateTime(2026);
      final gate = CameraScanGate(now: () => now);
      final scanned = <String>[];
      Future<void> detect(List<String> codes) => gate.handle(
        codes,
        manual: true,
        minimumDelay: ms(100),
        onBarcode: (code) async {
          scanned.add(code);
          return code != 'unknown';
        },
      );
      await detect(['A']);
      expect(scanned, isEmpty);
      gate.arm();
      await detect(['unknown', 'A', 'B']);
      expect(scanned, ['unknown', 'A']);
      expect(gate.isArmed, isFalse);
      now = now.add(ms(100));
      await detect(['B']);
      expect(scanned, ['unknown', 'A']);
      gate.arm();
      await detect(['A']);
      expect(scanned, ['unknown', 'A', 'A']);
      gate.arm();
      now = now.add(ms(99));
      await detect(['B']);
      expect(scanned.length, 3);
      now = now.add(ms(1));
      await detect(['B']);
      expect(scanned.last, 'B');
      expect(scanned.length, 4);
    },
  );

  test(
    'overlapping captures serialize and delay starts after a valid result',
    () async {
      var now = DateTime(2026);
      final gate = CameraScanGate(now: () => now);
      final pending = Completer<bool>();
      final scanned = <String>[];
      Future<void> detect(String code) => gate.handle(
        [code],
        manual: false,
        minimumDelay: ms(100),
        onBarcode: (code) {
          scanned.add(code);
          return code == 'A' ? pending.future : Future.value(true);
        },
      );
      final first = detect('A');
      now = now.add(ms(500));
      await detect('B');
      expect(scanned, ['A']);
      pending.complete(true);
      await first;
      await detect('B');
      expect(scanned, ['A']);
      now = now.add(ms(100));
      await detect('B');
      expect(scanned, ['A', 'B']);
    },
  );

  test(
    'a failed scan releases the gate without consuming the valid-scan delay',
    () async {
      final gate = CameraScanGate(now: () => DateTime(2026));
      await expectLater(
        gate.handle(
          ['A'],
          manual: false,
          minimumDelay: ms(2000),
          onBarcode: (_) async => throw StateError('Database unavailable'),
        ),
        throwsStateError,
      );
      var scanned = false;
      await gate.handle(
        ['B'],
        manual: false,
        minimumDelay: ms(2000),
        onBarcode: (_) async => scanned = true,
      );
      expect(scanned, isTrue);
    },
  );
}
