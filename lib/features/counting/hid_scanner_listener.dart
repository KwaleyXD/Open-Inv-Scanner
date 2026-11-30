import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Collects keyboard-wedge scanner keystrokes into barcodes.
///
/// Scanners type a whole code within a few milliseconds, so characters
/// arriving more than [maxKeyGap] apart start a new code; that keeps
/// stray human key presses from being treated as scans.
class HidScanBuffer {
  HidScanBuffer({
    this.maxKeyGap = const Duration(milliseconds: 60),
    this.minLength = 3,
  });

  final Duration maxKeyGap;
  final int minLength;

  final _buffer = StringBuffer();
  Duration? _lastAt;

  /// Adds a printable character typed at [timeStamp].
  void addCharacter(String char, Duration timeStamp) {
    _expireIfStale(timeStamp);
    _buffer.write(char);
    _lastAt = timeStamp;
  }

  /// Handles Enter. Returns the scanned code, or `null` if the buffered
  /// keys were not a scan.
  String? submit(Duration timeStamp) {
    _expireIfStale(timeStamp);
    final code = _buffer.toString().trim();
    reset();
    return code.length >= minLength ? code : null;
  }

  void reset() {
    _buffer.clear();
    _lastAt = null;
  }

  void _expireIfStale(Duration timeStamp) {
    final last = _lastAt;
    if (last != null && timeStamp - last > maxKeyGap) reset();
  }
}

/// Listens for a hardware barcode scanner while [enabled].
///
/// Uses a plain [FocusNode] (not a text field), so the on-screen keyboard
/// never opens. Focus is reclaimed whenever nothing else on this route is
/// focused, e.g. after the search field is closed.
class HidScannerListener extends StatefulWidget {
  const HidScannerListener({
    super.key,
    required this.enabled,
    required this.onScan,
    required this.child,
    this.maxKeyGap = const Duration(milliseconds: 60),
  });

  final bool enabled;
  final ValueChanged<String> onScan;
  final Widget child;
  final Duration maxKeyGap;

  @override
  State<HidScannerListener> createState() => _HidScannerListenerState();
}

class _HidScannerListenerState extends State<HidScannerListener> {
  final _focusNode = FocusNode(debugLabel: 'HidScanner');
  late HidScanBuffer _buffer = HidScanBuffer(maxKeyGap: widget.maxKeyGap);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_reclaimFocus);
  }

  @override
  void didUpdateWidget(HidScannerListener old) {
    super.didUpdateWidget(old);
    if (old.maxKeyGap != widget.maxKeyGap) {
      _buffer = HidScanBuffer(maxKeyGap: widget.maxKeyGap);
    }
    if (widget.enabled && !old.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reclaimFocus());
    } else if (!widget.enabled) {
      _buffer.reset();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_reclaimFocus);
    _focusNode.dispose();
    super.dispose();
  }

  void _reclaimFocus() {
    if (!mounted || !widget.enabled || _focusNode.hasFocus) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final primary = FocusManager.instance.primaryFocus;
    // A scope node as primary focus means no widget inside it has focus.
    if (primary == null || primary is FocusScopeNode) {
      _focusNode.requestFocus();
    }
  }

  void _onKeyEvent(KeyEvent event) {
    if (!widget.enabled || event is! KeyDownEvent) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final code = _buffer.submit(event.timeStamp);
      if (code != null) widget.onScan(code);
      return;
    }
    final char = event.character;
    if (char != null && char.length == 1 && char.codeUnitAt(0) >= 0x20) {
      _buffer.addCharacter(char, event.timeStamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: widget.enabled,
      onKeyEvent: _onKeyEvent,
      child: widget.child,
    );
  }
}
