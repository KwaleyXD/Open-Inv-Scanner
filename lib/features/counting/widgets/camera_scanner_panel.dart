import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../camera_scan_gate.dart';
import '../counting_providers.dart';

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
  final _controller = MobileScannerController(detectionTimeoutMs: 100);
  final _gate = CameraScanGate();
  bool _capturing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(
    BarcodeCapture capture,
    Size previewSize,
    Rect guide,
  ) async {
    if (_capturing) return;
    final state = _controller.value;
    final cameraSize = switch (state.deviceOrientation) {
      DeviceOrientation.landscapeLeft ||
      DeviceOrientation.landscapeRight => state.size.flipped,
      DeviceOrientation.portraitUp ||
      DeviceOrientation.portraitDown => state.size,
    };
    final codes = {
      for (final b in capture.barcodes)
        if (barcodeInsideGuide(
          corners: b.corners,
          cameraSize: cameraSize,
          previewSize: previewSize,
          guide: guide,
        ))
          if (b.rawValue?.trim() case final v? when v.isNotEmpty) v,
    };
    final sightedCodes = {
      for (final b in capture.barcodes)
        if (b.rawValue?.trim() case final v? when v.isNotEmpty) v,
    };
    try {
      await _gate.handle(
        codes,
        sightedCodes: sightedCodes,
        manual: ref.read(cameraScanModeProvider) == CameraScanMode.manual,
        minimumDelay: ref.read(cameraScanDelayProvider),
        onBarcode: widget.onBarcode,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Camera scan failed: $e')));
      }
    }
    if (mounted) setState(() {});
  }

  void _arm() => setState(_gate.arm);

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
    final delay = ref.watch(cameraScanDelayProvider);
    final seconds = delay.inMilliseconds / 1000;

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final previewSize = constraints.biggest;
                final guide = Rect.fromCenter(
                  center: previewSize.center(Offset.zero),
                  width: previewSize.width < 240 ? previewSize.width : 240,
                  height: previewSize.height < 96 ? previewSize.height : 96,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: (capture) =>
                          _onDetect(capture, previewSize, guide),
                      errorBuilder: (context, error) =>
                          _CameraError(error: error),
                    ),
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: guide.width,
                          height: guide.height,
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
                    if (mode == CameraScanMode.manual && !_gate.isArmed)
                      Material(
                        color: scheme.scrim.withValues(alpha: 0.45),
                        child: InkWell(
                          onTap: _arm,
                          child: Center(
                            child: FilledButton.icon(
                              onPressed: _arm,
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Tap to scan'),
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
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 400;
                return Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<CameraScanMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: CameraScanMode.automatic,
                            icon: const Icon(Icons.all_inclusive),
                            label: const Text('Automatic'),
                            tooltip: 'Scan automatically',
                          ),
                          ButtonSegment(
                            value: CameraScanMode.manual,
                            icon: const Icon(Icons.looks_one_outlined),
                            label: const Text('Manual'),
                            tooltip: 'Tap before each valid scan',
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) {
                          ref
                              .read(cameraScanModeProvider.notifier)
                              .set(s.first);
                          setState(_gate.disarm);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (compact)
                      IconButton.filledTonal(
                        onPressed: _capturing ? null : _scanPhoto,
                        icon: const Icon(Icons.photo_camera_outlined),
                        tooltip: 'Scan Photo',
                      )
                    else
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Minimum scan delay: ${seconds.toStringAsFixed(1)} s',
                style: theme.textTheme.labelLarge,
              ),
            ),
          ),
          Slider(
            value: seconds,
            min: 0.1,
            max: 2,
            divisions: 19,
            label: '${seconds.toStringAsFixed(1)} s',
            semanticFormatterCallback: (v) => '${v.toStringAsFixed(1)} seconds',
            onChanged: (value) => ref
                .read(cameraScanDelayProvider.notifier)
                .setMilliseconds((value * 1000).round()),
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
