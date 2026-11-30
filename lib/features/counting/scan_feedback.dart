import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Audible/haptic confirmation for scans.
abstract interface class ScanFeedback {
  Future<void> preload();

  /// Short tick for a counted item.
  Future<void> success();

  /// Loud beep for an unknown hardware-scanner code.
  Future<void> error();

  /// Quiet cue for an unknown camera code (no beep).
  Future<void> notFoundSoft();

  Future<void> dispose();
}

final scanFeedbackProvider = Provider<ScanFeedback>((ref) {
  final feedback = AudioScanFeedback();
  ref.onDispose(feedback.dispose);
  return feedback;
});

class AudioScanFeedback implements ScanFeedback {
  static const _tick = 'sounds/scan_tick.mp3';
  static const _beep = 'sounds/error_beep.mp3';

  AudioPlayer? _tickPlayer;
  AudioPlayer? _beepPlayer;
  Future<void>? _loading;

  @override
  Future<void> preload() => _loading ??= _load();

  Future<void> _load() async {
    // Mix with other audio instead of pausing the user's music.
    final context = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
    ).build();
    Future<AudioPlayer> create(String asset) async {
      final player = AudioPlayer();
      await player.setAudioContext(context);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(asset));
      return player;
    }

    _tickPlayer = await create(_tick);
    _beepPlayer = await create(_beep);
  }

  Future<void> _play(AudioPlayer? Function() player) async {
    try {
      await preload();
      final p = player();
      if (p == null) return;
      await p.stop();
      await p.resume();
    } catch (_) {
      // Sound is best effort; counting must never fail because of it.
    }
  }

  @override
  Future<void> success() async {
    await HapticFeedback.selectionClick();
    await _play(() => _tickPlayer);
  }

  @override
  Future<void> error() async {
    await HapticFeedback.heavyImpact();
    await _play(() => _beepPlayer);
  }

  @override
  Future<void> notFoundSoft() => HapticFeedback.lightImpact();

  @override
  Future<void> dispose() async {
    await _tickPlayer?.dispose();
    await _beepPlayer?.dispose();
  }
}
