import 'dart:math' as math;
import 'dart:ui';

import '../../core/utils/barcode.dart';

/// Whether at least 80% of a detected barcode lies inside the preview guide.
bool barcodeInsideGuide({
  required List<Offset> corners,
  required Size cameraSize,
  required Size previewSize,
  required Rect guide,
}) {
  if (corners.length != 4 ||
      cameraSize.isEmpty ||
      previewSize.isEmpty ||
      !cameraSize.width.isFinite ||
      !cameraSize.height.isFinite ||
      !previewSize.width.isFinite ||
      !previewSize.height.isFinite ||
      corners.any((p) => !p.dx.isFinite || !p.dy.isFinite)) {
    return false;
  }

  // MobileScanner centers its camera texture using BoxFit.cover.
  final scale = math.max(
    previewSize.width / cameraSize.width,
    previewSize.height / cameraSize.height,
  );
  final offset = Offset(
    (previewSize.width - cameraSize.width * scale) / 2,
    (previewSize.height - cameraSize.height * scale) / 2,
  );
  final polygon = [for (final p in corners) p * scale + offset];
  final area = _polygonArea(polygon);
  if (area <= 0 || !area.isFinite) return false;

  var clipped = polygon;
  for (final (axis, boundary, keepGreater) in [
    (0, guide.left, true),
    (0, guide.right, false),
    (1, guide.top, true),
    (1, guide.bottom, false),
  ]) {
    if (clipped.isEmpty) return false;
    final next = <Offset>[];
    double coordinate(Offset p) => axis == 0 ? p.dx : p.dy;
    bool inside(Offset p) =>
        keepGreater ? coordinate(p) >= boundary : coordinate(p) <= boundary;
    var previous = clipped.last;
    for (final current in clipped) {
      if (inside(current) != inside(previous)) {
        final fraction =
            (boundary - coordinate(previous)) /
            (coordinate(current) - coordinate(previous));
        next.add(previous + (current - previous) * fraction);
      }
      if (inside(current)) next.add(current);
      previous = current;
    }
    clipped = next;
  }
  return _polygonArea(clipped) >= area * 0.8;
}

double _polygonArea(List<Offset> points) {
  if (points.length < 3) return 0;
  final origin = points.first;
  var twiceArea = 0.0;
  for (var i = 1; i < points.length - 1; i++) {
    final a = points[i] - origin;
    final b = points[i + 1] - origin;
    twiceArea += a.dx * b.dy - a.dy * b.dx;
  }
  return twiceArea.abs() / 2;
}

/// Requires a code to disappear for [duration] before it can count again.
class BarcodeCooldown {
  BarcodeCooldown({this.duration = const Duration(milliseconds: 1800)});

  final Duration duration;
  final _lastSeen = <String, DateTime>{};

  String _key(String code) =>
      barcodeVariants(code)
          .firstWhere((v) => v.length == 12, orElse: () => code);

  /// Updates tracked sightings without consuming codes not yet processed.
  List<String> observe(Iterable<String> codes, DateTime now) {
    _lastSeen.removeWhere((_, at) => now.difference(at) >= duration);
    final available = <String>[];
    final seen = <String>{};
    for (final code in codes) {
      final key = _key(code);
      if (!seen.add(key)) continue;
      if (_lastSeen.containsKey(key)) {
        _lastSeen[key] = now;
      } else {
        available.add(code);
      }
    }
    return available;
  }

  bool accept(String code, DateTime now) {
    final available = observe([code], now).isNotEmpty;
    _lastSeen[_key(code)] = now;
    return available;
  }

  void clear() => _lastSeen.clear();
}

/// Serializes live scans and measures the interval from the last valid result.
class CameraScanGate {
  CameraScanGate({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final _cooldown = BarcodeCooldown();
  DateTime? _lastValidAt;
  bool _processing = false;
  bool _armed = false;

  bool get isArmed => _armed;

  void arm() {
    _armed = true;
    _cooldown.clear();
  }

  void disarm() => _armed = false;

  Future<void> handle(
    Iterable<String> codes, {
    Iterable<String> sightedCodes = const [],
    required bool manual,
    required Duration minimumDelay,
    required Future<bool> Function(String) onBarcode,
  }) async {
    final now = _now();
    final eligible = codes.toSet();
    final candidates = _cooldown
        .observe([...eligible, ...sightedCodes], now)
        .where(eligible.contains);
    if (_processing || (manual && !_armed)) return;
    final last = _lastValidAt;
    if (last != null && now.difference(last) < minimumDelay) return;

    _processing = true;
    try {
      for (final code in candidates) {
        if (!_cooldown.accept(code, _now())) continue;
        if (await onBarcode(code)) {
          _lastValidAt = _now();
          if (manual) _armed = false;
          return;
        }
      }
    } finally {
      _processing = false;
    }
  }
}
