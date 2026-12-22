import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/database/seed_data.dart';
import 'package:handspeak_mobile_app/core/models/models.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/communication_screen.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/emergency_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/gesture_communication_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/tts_service.dart';

class _FakeTtsService extends TtsService {
  _FakeTtsService() : super.protected();

  final List<String> spokenTexts = [];
  int stopCount = 0;

  @override
  Future<void> speak(
    String text, {
    double speechRate = 0.5,
    String languageCode = 'vi-VN',
  }) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

class _FakeEmergencyService extends EmergencyService {
  _FakeEmergencyService() : super.protected();

  int triggerCount = 0;
  int stopCount = 0;

  @override
  Future<void> trigger() async {
    triggerCount++;
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

void main() {
  KyHieu? findSeedSign(String maAI) {
    for (final s in SeedData.kyHieu) {
      if (s.maNhanDienAI == maAI) return s;
    }
    return null;
  }

  group('GestureCommunicationService', () {
    test('chặn đọc lặp trong 3 giây cooldown và cho phép sau 3 giây', () async {
      var now = DateTime(2026, 12, 17, 10, 0, 0);
      final tts = _FakeTtsService();
      final sos = _FakeEmergencyService();
      final history = <LichSuGiaoTiep>[];

      final service = GestureCommunicationService(
        tts: tts,
        emergency: sos,
        lookupSign: (ma) async => findSeedSign(ma),
        lookupConfig: (_, _) async => null,
        saveHistory: (r) async => history.add(r),
        clock: () => now,
      );

      final r1 = await service.handle(MaNhanDienAI.oneFinger);
      expect(r1, isNotNull);
      expect(r1!.cauThoai, 'Tôi cần uống nước');
      expect(r1.daKichHoatSOS, isFalse);
      expect(tts.spokenTexts.length, 1);
      expect(sos.triggerCount, 0);
      expect(history.length, 1);

      // Trong vòng 2 giây -> phải bị chặn bởi cooldown
      now = now.add(const Duration(seconds: 2));
      final r2 = await service.handle(MaNhanDienAI.twoFingers);
      expect(r2, isNull);
      expect(tts.spokenTexts.length, 1);

      // Sau 3 giây -> cho phép xử lý lại
      now = now.add(const Duration(seconds: 2));
      final r3 = await service.handle(MaNhanDienAI.twoFingers);
      expect(r3, isNotNull);
      expect(r3!.cauThoai, 'Hãy gọi người thân giúp tôi');
      expect(tts.spokenTexts.length, 2);
      expect(history.length, 2);
    });

    test('bỏ qua cử chỉ khi người dùng đã tắt TrangThaiSuDung = false',
        () async {
      final tts = _FakeTtsService();
      final sos = _FakeEmergencyService();

      final service = GestureCommunicationService(
        tts: tts,
        emergency: sos,
        lookupSign: (ma) async => findSeedSign(ma),
        lookupConfig: (uid, kid) async => CauHinhCuChi(
          maNguoiDung: uid,
          maKyHieu: kid,
          cauThoaiTuyChinh: 'Không được phát',
          trangThaiSuDung: false,
        ),
        saveHistory: (_) async {},
      );

      final result = await service.handle(MaNhanDienAI.oneFinger);
      expect(result, isNull);
      expect(tts.spokenTexts, isEmpty);
      expect(sos.triggerCount, 0);
    });

    test('ưu tiên CauThoaiTuyChinh và kích hoạt SOS khi FIST hoặc BatCanhBaoSOS',
        () async {
      final tts = _FakeTtsService();
      final sos = _FakeEmergencyService();
      final history = <LichSuGiaoTiep>[];

      final service = GestureCommunicationService(
        tts: tts,
        emergency: sos,
        lookupSign: (ma) async => findSeedSign(ma),
        lookupConfig: (uid, kid) async => CauHinhCuChi(
          maNguoiDung: uid,
          maKyHieu: kid,
          cauThoaiTuyChinh: 'Tôi đang đau đầu, gọi bác sĩ!',
          batCanhBaoSOS: true,
          trangThaiSuDung: true,
        ),
        saveHistory: (r) async => history.add(r),
      );

      final result = await service.handle(MaNhanDienAI.twoFingers);
      expect(result, isNotNull);
      expect(result!.cauThoai, 'Tôi đang đau đầu, gọi bác sĩ!');
      expect(result.daKichHoatSOS, isTrue);
      expect(sos.triggerCount, 1);
      expect(history.single.daKichHoatSOS, isTrue);

      await service.stopSos();
      expect(sos.stopCount, 1);
      expect(tts.stopCount, 1);
    });
  });

  group('CommunicationScreen widget', () {
    testWidgets('bấm SOS khẩn cấp bật cảnh báo và bấm Tắt báo động SOS để dừng',
        (tester) async {
      final tts = _FakeTtsService();
      final sos = _FakeEmergencyService();
      final service = GestureCommunicationService(
        tts: tts,
        emergency: sos,
        lookupSign: (ma) async => findSeedSign(ma),
        lookupConfig: (_, _) async => null,
        saveHistory: (_) async {},
      );

      await tester.pumpWidget(
        MaterialApp(home: CommunicationScreen(service: service)),
      );
      await tester.pump();

      expect(find.text('SOS khẩn cấp'), findsOneWidget);
      await tester.tap(find.text('SOS khẩn cấp'));
      await tester.pump();

      expect(sos.triggerCount, 1);
      expect(find.text('Tắt báo động SOS'), findsOneWidget);

      await tester.tap(find.text('Tắt báo động SOS'));
      await tester.pump();

      expect(sos.stopCount, greaterThanOrEqualTo(1));
      expect(find.text('Tắt báo động SOS'), findsNothing);
      expect(find.text('Đọc lại'), findsOneWidget);
    });
  });
}
