import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Giao diện tối giản bao bọc phát còi và rung để dễ kiểm thử.
abstract interface class EmergencyAlertAdapter {
  Future<void> startSiren(String assetPath);
  Future<void> stopSiren();
  Future<bool> hasVibrator();
  Future<void> startVibration(List<int> pattern);
  Future<void> stopVibration();
  Future<void> dispose();
}

class _DeviceEmergencyAdapter implements EmergencyAlertAdapter {
  AudioPlayer? _player;

  AudioPlayer _ensurePlayer() {
    return _player ??= AudioPlayer();
  }

  @override
  Future<void> startSiren(String assetPath) async {
    final player = _ensurePlayer();
    await player.stop();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.play(AssetSource(assetPath), volume: 1.0);
  }

  @override
  Future<void> stopSiren() async {
    final player = _player;
    if (player != null) {
      await player.stop();
    }
  }

  @override
  Future<bool> hasVibrator() async {
    return await Vibration.hasVibrator();
  }

  @override
  Future<void> startVibration(List<int> pattern) async {
    await Vibration.vibrate(pattern: pattern, repeat: 0);
  }

  @override
  Future<void> stopVibration() async {
    await Vibration.cancel();
  }

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player != null) {
      await player.dispose();
    }
  }
}

/// Dịch vụ phát cảnh báo khẩn cấp SOS gồm còi báo động và rung liên tục.
class EmergencyService {
  EmergencyService._({EmergencyAlertAdapter? adapter})
      : _adapter = adapter ?? _DeviceEmergencyAdapter();

  @visibleForTesting
  factory EmergencyService.forTesting(EmergencyAlertAdapter adapter) =>
      EmergencyService._(adapter: adapter);

  static final EmergencyService instance = EmergencyService._();

  static const String alarmSoundAsset = 'sounds/sos_alarm.wav';
  static const List<int> vibrationPattern = [0, 600, 200, 600, 200, 600];

  final EmergencyAlertAdapter _adapter;
  final ValueNotifier<bool> activeNotifier = ValueNotifier<bool>(false);

  bool get isActive => activeNotifier.value;

  /// Kích hoạt còi báo động SOS và rung máy cho tới khi gọi [stop].
  Future<void> trigger() async {
    activeNotifier.value = true;

    try {
      await _adapter.startSiren(alarmSoundAsset);
    } on MissingPluginException catch (e) {
      debugPrint('AudioPlayer không khả dụng trên môi trường hiện tại: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể phát còi SOS: $e');
    } catch (e) {
      debugPrint('Lỗi phát còi SOS: $e');
    }

    try {
      final coRung = await _adapter.hasVibrator();
      if (coRung) {
        await _adapter.startVibration(vibrationPattern);
      }
    } on MissingPluginException catch (e) {
      debugPrint('Vibration không khả dụng trên môi trường hiện tại: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể rung cảnh báo SOS: $e');
    } catch (e) {
      debugPrint('Lỗi rung cảnh báo SOS: $e');
    }
  }

  /// Tắt còi báo động và dừng rung SOS.
  Future<void> stop() async {
    activeNotifier.value = false;

    try {
      await _adapter.stopSiren();
    } on MissingPluginException catch (e) {
      debugPrint('AudioPlayer không khả dụng khi dừng còi: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể dừng còi SOS: $e');
    } catch (e) {
      debugPrint('Lỗi dừng còi SOS: $e');
    }

    try {
      await _adapter.stopVibration();
    } on MissingPluginException catch (e) {
      debugPrint('Vibration không khả dụng khi dừng rung: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể dừng rung SOS: $e');
    } catch (e) {
      debugPrint('Lỗi dừng rung SOS: $e');
    }
  }

  /// Giải phóng tài nguyên phát âm thanh.
  Future<void> dispose() async {
    await stop();
    await _adapter.dispose();
  }
}
