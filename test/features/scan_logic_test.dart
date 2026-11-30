import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_scanner/features/counting/hid_scanner_listener.dart';
import 'package:inventory_scanner/features/counting/widgets/camera_scanner_panel.dart';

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
}
