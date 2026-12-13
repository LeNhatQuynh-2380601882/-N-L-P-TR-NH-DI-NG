import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/database/seed_data.dart';
import 'package:handspeak_mobile_app/core/models/models.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/communication_screen.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/emergency_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/gesture_communication_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/tts_service.dart';

class _FakeTtsEngine implements TtsEngine {
  final List<String> spokenTexts = [];
  String? language;
  double? pitch;
  double? volume;
  double? lastSpeechRate;
  int stopCalls = 0;

  @override
  Future<void> setLanguage(String language) async {
    this.language = language;
  }

  @override
  Future<void> setPitch(double pitch) async {
    this.pitch = pitch;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    lastSpeechRate = rate;
  }

  @override
  Future<void> setVolume(double volume) async {
    this.volume = volume;
  }

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

class _FakeEmergencyAdapter implements EmergencyAlertAdapter {
  _FakeEmergencyAdapter({this.vibratorAvailable = true});

  final bool vibratorAvailable;
  final List<String> startedAssets = [];
  final List<List<int>> startedPatterns = [];
  int stopSirenCalls = 0;
  int stopVibrationCalls = 0;

  @override
  Future<void> dispose() async {}

  @override
  Future<bool> hasVibrator() async => vibratorAvailable;

  @override
  Future<void> startSiren(String assetPath) async {
    startedAssets.add(assetPath);
  }

  @override
  Future<void> startVibration(List<int> pattern) async {
    startedPatterns.add(pattern);
  }

  @override
  Future<void> stopSiren() async {
    stopSirenCalls++;
  }

  @override
  Future<void> stopVibration() async {
    stopVibrationCalls++;
  }
}

class _InMemoryGestureStore implements GestureCommunicationStore {
  final Map<int, CauHinhCuChi> configs = {};
  final List<LichSuGiaoTiep> histories = [];

  @override
  Future<CauHinhCuChi?> findCauHinh(int maNguoiDung, int maKyHieu) async {
    final config = configs[maKyHieu];
    if (config != null && config.maNguoiDung == maNguoiDung) return config;
    return null;
  }

  @override
  Future<KyHieu?> findKyHieuByAiCode(String maNhanDienAI) async {
    for (final item in SeedData.kyHieu) {
      if (item.maNhanDienAI == maNhanDienAI) return item;
    }
    return null;
  }

  @override
  Future<void> saveHistory(LichSuGiaoTiep item) async {
    histories.add(item);
  }
}

void main() {
  group('TtsService', () {
    test('khởi tạo vi-VN và đọc với speechRate được giới hạn hợp lệ', () async {
      final engine = _FakeTtsEngine();
      final tts = TtsService.forTesting(engine);

      await tts.speak('Tôi cần uống nước', speechRate: 0.75);
      expect(tts.isInitialized, isTrue);
      expect(engine.language, 'vi-VN');
      expect(engine.pitch, 1.0);
      expect(engine.volume, 1.0);
      expect(engine.lastSpeechRate, 0.75);
      expect(engine.spokenTexts, ['Tôi cần uống nước']);

      await tts.speak('Quá nhanh', speechRate: 2.5);
      expect(engine.lastSpeechRate, TtsService.maxSpeechRate);

      await tts.speak('Quá chậm', speechRate: 0.01);
      expect(engine.lastSpeechRate, TtsService.minSpeechRate);

      await tts.speak('   ');
      expect(engine.spokenTexts.length, 3);
    });
  });

  group('EmergencyService', () {
    test('trigger bật còi + rung và stop tắt cả hai', () async {
      final adapter = _FakeEmergencyAdapter(vibratorAvailable: true);
      final service = EmergencyService.forTesting(adapter);

      expect(service.isActive, isFalse);

      await service.trigger();
      expect(service.isActive, isTrue);
      expect(adapter.startedAssets, [EmergencyService.alarmSoundAsset]);
      expect(adapter.startedPatterns, [EmergencyService.vibrationPattern]);

      await service.stop();
      expect(service.isActive, isFalse);
      expect(adapter.stopSirenCalls, 1);
      expect(adapter.stopVibrationCalls, 1);
    });

    test('vẫn bật còi khi thiết bị không có bộ rung', () async {
      final adapter = _FakeEmergencyAdapter(vibratorAvailable: false);
      final service = EmergencyService.forTesting(adapter);

      await service.trigger();
      expect(service.isActive, isTrue);
      expect(adapter.startedAssets, [EmergencyService.alarmSoundAsset]);
      expect(adapter.startedPatterns, isEmpty);
    });
  });

  group('GestureCommunicationService', () {
    test('áp dụng cooldown 3 giây, tra cấu hình và lưu lịch sử', () async {
      final ttsEngine = _FakeTtsEngine();
      final emergencyAdapter = _FakeEmergencyAdapter();
      final store = _InMemoryGestureStore();
      var currentTime = DateTime(2026, 12, 11, 10, 0, 0);

      final service = GestureCommunicationService(
        tts: TtsService.forTesting(ttsEngine),
        emergency: EmergencyService.forTesting(emergencyAdapter),
        store: store,
        currentUserId: () => 1,
        speechRate: () => 0.65,
        now: () => currentTime,
      );

      final first = await service.handle(MaNhanDienAI.oneFinger);
      expect(first, isNotNull);
      expect(first!.cauThoai, 'Tôi cần uống nước');
      expect(first.daKichHoatSOS, isFalse);
      expect(ttsEngine.lastSpeechRate, 0.65);
      expect(store.histories.length, 1);

      // Trong 3 giây cooldown phải bỏ qua
      currentTime = currentTime.add(const Duration(seconds: 2));
      final blocked = await service.handle(MaNhanDienAI.twoFingers);
      expect(blocked, isNull);
      expect(store.histories.length, 1);

      // Sau 3 giây và có cấu hình tùy chỉnh
      store.configs[2] = const CauHinhCuChi(
        maNguoiDung: 1,
        maKyHieu: 2,
        cauThoaiTuyChinh: 'Tôi đang đau đầu',
        batCanhBaoSOS: false,
        trangThaiSuDung: true,
      );
      currentTime = currentTime.add(const Duration(seconds: 2));
      final custom = await service.handle(MaNhanDienAI.twoFingers);
      expect(custom, isNotNull);
      expect(custom!.cauThoai, 'Tôi đang đau đầu');
      expect(store.histories.length, 2);
      expect(store.histories.last.noiDungDaPhat, 'Tôi đang đau đầu');

      // Cử chỉ bị tắt trạng thái sử dụng thì bỏ qua
      store.configs[3] = const CauHinhCuChi(
        maNguoiDung: 1,
        maKyHieu: 3,
        trangThaiSuDung: false,
      );
      currentTime = currentTime.add(const Duration(seconds: 4));
      final disabled = await service.handle(MaNhanDienAI.threeFingers);
      expect(disabled, isNull);

      // Cử chỉ FIST kích hoạt SOS và có thể tắt báo động
      currentTime = currentTime.add(const Duration(seconds: 4));
      final sos = await service.handle(MaNhanDienAI.fist);
      expect(sos, isNotNull);
      expect(sos!.daKichHoatSOS, isTrue);
      expect(emergencyAdapter.startedAssets.length, 1);
      expect(store.histories.last.daKichHoatSOS, isTrue);

      await service.stopEmergency();
      expect(emergencyAdapter.stopSirenCalls, 1);
      expect(emergencyAdapter.stopVibrationCalls, 1);
      expect(service.isEmergencyActive, isFalse);
    });
  });

  group('CommunicationScreen', () {
    testWidgets('hiển thị chữ lớn, đổi màu khi SOS và tắt báo động bằng nút',
        (tester) async {
      final ttsEngine = _FakeTtsEngine();
      final emergencyAdapter = _FakeEmergencyAdapter();
      final store = _InMemoryGestureStore();
      var currentTime = DateTime(2026, 12, 11, 10, 0, 0);

      final service = GestureCommunicationService(
        tts: TtsService.forTesting(ttsEngine),
        emergency: EmergencyService.forTesting(emergencyAdapter),
        store: store,
        currentUserId: () => 1,
        speechRate: () => 0.5,
        now: () => currentTime,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CommunicationScreen(service: service),
        ),
      );

      expect(find.text('Hãy làm một cử chỉ trước camera'), findsOneWidget);
      expect(find.text('Tắt báo động SOS'), findsNothing);

      // Cử chỉ thường
      await tester.tap(find.text(MaNhanDienAI.oneFinger));
      await tester.pumpAndSettle();

      expect(find.text('Tôi cần uống nước'), findsOneWidget);
      expect(find.text('Đọc lại'), findsOneWidget);
      expect(find.text('Tắt báo động SOS'), findsNothing);

      // Qua cooldown, kích hoạt cử chỉ SOS
      currentTime = currentTime.add(const Duration(seconds: 4));
      await tester.tap(find.text(MaNhanDienAI.fist));
      await tester.pumpAndSettle();

      expect(find.text('CẢNH BÁO KHẨN CẤP SOS'), findsOneWidget);
      expect(find.text('Khẩn cấp, tôi cần giúp đỡ ngay'), findsOneWidget);
      expect(find.text('Tắt báo động SOS'), findsOneWidget);
      expect(service.isEmergencyActive, isTrue);

      // Bấm tắt báo động SOS
      await tester.tap(find.text('Tắt báo động SOS'));
      await tester.pumpAndSettle();

      expect(service.isEmergencyActive, isFalse);
      expect(find.text('Tắt báo động SOS'), findsNothing);
      expect(find.text('CẢNH BÁO KHẨN CẤP SOS'), findsNothing);
      expect(emergencyAdapter.stopSirenCalls, 1);
    });
  });
}
