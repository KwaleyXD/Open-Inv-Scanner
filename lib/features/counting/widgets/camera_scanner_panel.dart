import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../counting_providers.dart';

/// Tracks when each barcode was last seen so a code held in view is counted
/// once, while a different code is counted immediately.
class BarcodeCooldown {
  BarcodeCooldown({this.duration = const Duration(milliseconds: 1800)});

  final Duration duration;
  final _lastSeen = <String, DateTime>{};

  /// Returns `true` if [code] should be processed now. Every sighting
  /// restarts its cooldown, so the code must leave the frame for
  /// [duration] before it can count again.
  bool accept(String code, DateTime now) {
    _lastSeen.removeWhere((_, at) => now.difference(at) >= duration * 4);
    final last = _lastSeen[code];
    _lastSeen[code] = now;
    return last == null || now.difference(last) >= duration;
  }

  void clear() => _lastSeen.clear();
}

/// Live camera scanning plus multi-barcode photo capture.
class CameraScannerPanel extends ConsumerStatefulWidget {
  const CameraScannerPanel({
    super.key,
    required this.onBarcode,
    required this.onPhotoBarcodes,
  });

  /// Handles a live scan and returns whether it matched an item.
  final Future<bool> Function(String code) onBarcode;

  /// Handles every barcode found in a captured photo (with repeats).
  final Future<void> Function(List<String> codes) onPhotoBarcodes;

  @override
  ConsumerState<CameraScannerPanel> createState() => _CameraScannerPanelState();
}

class _CameraScannerPanelState extends ConsumerState<CameraScannerPanel> {
  final _controller = MobileScannerController();
  final _cooldown = BarcodeCooldown();
  bool _waitingForTap = false;
  bool _capturing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_waitingForTap || _capturing) return;
    final single = ref.read(cameraScanModeProvider) == CameraScanMode.single;
    final now = DateTime.now();
    final codes = {
      for (final b in capture.barcodes)
        if (b.rawValue?.trim() case final v? when v.isNotEmpty) v,
    }.where((c) => _cooldown.accept(c, now)).toList();

    for (final code in single ? codes.take(1) : codes) {
      final found = await widget.onBarcode(code);
      if (found && single && mounted) {
        setState(() => _waitingForTap = true);
        return;
      }
    }
  }

  void _resume() {
    _cooldown.clear();
    setState(() => _waitingForTap = false);
  }

  Future<void> _scanPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _capturing = true);
    // The camera app needs the camera, so release the live preview first.
    await _controller.stop();
    try {
      final photo = await ImagePicker().pickImage(source: ImageSource.camera);
      if (photo == null) return;
      final capture = await _controller.analyzeImage(photo.path);
      final codes = [
        for (final b in capture?.barcodes ?? const <Barcode>[])
          if (b.rawValue?.trim() case final v? when v.isNotEmpty) v,
      ];
      if (codes.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('No barcodes found in the photo')),
        );
        return;
      }
      await widget.onPhotoBarcodes(codes);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Photo scan failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _capturing = false);
        await _controller.start();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mode = ref.watch(cameraScanModeProvider);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => _CameraError(error: error),
                ),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 240,
                      height: 96,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: scheme.primaryContainer,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                if (_waitingForTap)
                  Material(
                    color: scheme.scrim.withValues(alpha: 0.45),
                    child: InkWell(
                      onTap: _resume,
                      child: Center(
                        child: FilledButton.icon(
                          onPressed: _resume,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Tap to scan next'),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: IconButton.filledTonal(
                    tooltip: 'Torch',
                    icon: const Icon(Icons.flashlight_on_outlined),
                    onPressed: _controller.toggleTorch,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Icon-only segments on narrow phones.
                final compact = constraints.maxWidth < 400;
                return Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<CameraScanMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: CameraScanMode.continuous,
                            icon: const Icon(Icons.all_inclusive),
                            label: compact ? null : const Text('Continuous'),
                            tooltip: 'Continuous',
                          ),
                          ButtonSegment(
                            value: CameraScanMode.single,
                            icon: const Icon(Icons.looks_one_outlined),
                            label: compact ? null : const Text('Single'),
                            tooltip: 'Single',
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) {
                          ref
                              .read(cameraScanModeProvider.notifier)
                              .set(s.first);
                          _resume();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      onPressed: _capturing ? null : _scanPhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Scan Photo'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final message = error.errorCode == MobileScannerErrorCode.permissionDenied
        ? 'Camera permission is needed to scan'
        : 'Camera unavailable (${error.errorCode.name})';
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
