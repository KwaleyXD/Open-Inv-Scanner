import '../../core/utils/barcode.dart';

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
    required bool manual,
    required Duration minimumDelay,
    required Future<bool> Function(String) onBarcode,
  }) async {
    final now = _now();
    final candidates = _cooldown.observe(codes, now);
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
