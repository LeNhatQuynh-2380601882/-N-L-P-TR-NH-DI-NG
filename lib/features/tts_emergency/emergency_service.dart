import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

/// Dịch vụ báo động khẩn cấp (SOS): phát còi báo động từ `assets/sounds/sos_alarm.wav`
/// kết hợp rung theo nhịp, và hỗ trợ dừng ngay qua [stop].
class EmergencyService {
  EmergencyService._();

  /// Constructor dành cho subclass/mock trong unit test.
  @visibleForTesting
  EmergencyService.protected();

  static final EmergencyService instance = EmergencyService._();

  static const String alarmAsset = 'sounds/sos_alarm.wav';

  AudioPlayer? _player;
  bool _isActive = false;

  bool get isActive => _isActive;

  Future<void> trigger() async {
    _isActive = true;

    // 1. Phát còi báo động bằng audioplayers
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(1.0);
      await player.play(AssetSource(alarmAsset));
    } catch (e) {
      debugPrint('Phát còi SOS thất bại: $e');
    }

    // 2. Rung máy theo nhịp khẩn cấp
    try {
      final coRung = await Vibration.hasVibrator();
      if (coRung == true) {
        await Vibration.vibrate(pattern: const [0, 600, 200, 600, 200, 600]);
      }
    } catch (e) {
      debugPrint('Rung SOS thất bại: $e');
    }
  }

  Future<void> stop() async {
    _isActive = false;
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('Dừng còi SOS thất bại: $e');
    }
    try {
      await Vibration.cancel();
    } catch (e) {
      debugPrint('Hủy rung SOS thất bại: $e');
    }
  }
}
