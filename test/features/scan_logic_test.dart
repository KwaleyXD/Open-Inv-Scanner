import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/features/counting/camera_scan_gate.dart';
import 'package:inventory_scanner/features/counting/hid_scanner_listener.dart';

void main() {
  Duration ms(int v) => Duration(milliseconds: v);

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
