import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/models/models.dart';
import 'package:handspeak_mobile_app/core/session/session.dart';
import 'package:handspeak_mobile_app/features/auth_custom_gesture/auth_custom_gesture_screen.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/hand_camera_view.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/models/hand_landmark.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/services/template_scorer.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/widgets/hand_skeleton_painter.dart';
import 'package:handspeak_mobile_app/features/quiz_history/quiz_screen.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/communication_screen.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/emergency_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/gesture_communication_service.dart';
import 'package:handspeak_mobile_app/features/tts_emergency/tts_service.dart';

import 'helpers/fake_camera.dart';

class _FakeTts extends TtsService {
  _FakeTts() : super.protected();

  @override
  Future<void> speak(
    String text, {
    double speechRate = 0.5,
    String languageCode = 'vi-VN',
  }) async {}

  @override
  Future<void> stop() async {}
}

class _FakeEmergency extends EmergencyService {
  _FakeEmergency() : super.protected();

  int triggerCount = 0;

  @override
  Future<void> trigger() async => triggerCount++;

  @override
  Future<void> stop() async {}
}

final _videoArea = find.byKey(const ValueKey('camera-video-area'));

/// Không chữ, nút hay thẻ nào được giao với vùng video.
void _expectNothingCoversVideo(WidgetTester tester) {
  final video = tester.getRect(_videoArea);
  expect(video.height, greaterThan(120), reason: 'video quá thấp: $video');
  for (final finder in [find.byType(Text), find.byType(IconButton)]) {
    for (final element in finder.evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));
      expect(
        rect.deflate(0.5).overlaps(video),
        isFalse,
        reason: '${element.widget} đè lên video',
      );
    }
  }
}

void _useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<HandCameraView> _openPractice(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: QuizScreen()));
  final start = find.byIcon(Icons.videocam);
  while (start.evaluate().isEmpty) {
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pump();
  }
  await tester.ensureVisible(start.first);
  await tester.pump();
  await tester.tap(start.first);
  await pumpCamera(tester);
  return tester.widget<HandCameraView>(find.byType(HandCameraView));
}

void main() {
  for (final size in const [
    Size(320, 640),
    Size(360, 740),
    Size(740, 360),
    Size(1024, 700),
  ]) {
    testWidgets('Luyện tập $size: không gì đè lên video, video không co giãn',
        (tester) async {
      _useScreen(tester, size);
      installFakeCamera(tester);
      final view = await _openPractice(tester);
      _expectNothingCoversVideo(tester);
      final before = tester.getRect(_videoArea);

      // Thấy tay nhưng sai cử chỉ -> có gợi ý chỉnh ngón.
      final target = view.targetTemplate!.maNhanDienAI;
      await emitHand(tester, target == 'FIST' ? 'OPEN_PALM' : 'FIST');
      _expectNothingCoversVideo(tester);
      expect(tester.getRect(_videoArea), before);

      // Giữ đúng cử chỉ đến khi đạt -> hiện băng báo đạt.
      await emitHand(tester, null);
      final hand = view.targetTemplate!.referenceLandmarks;
      view.onTemplatePassed!(
        const TemplateScorer().score(hand, view.targetTemplate!),
      );
      await tester.pump();
      expect(find.textContaining('Chính xác!'), findsOneWidget);
      _expectNothingCoversVideo(tester);
      expect(tester.getRect(_videoArea), before);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Thực hành (2/5)'), findsOneWidget);
    });

    testWidgets('Giao tiếp $size: không gì đè lên video', (tester) async {
      _useScreen(tester, size);
      installFakeCamera(tester);
      await tester.pumpWidget(const MaterialApp(home: CommunicationScreen()));
      await pumpCamera(tester);
      final before = tester.getRect(_videoArea);
      await emitHand(tester, 'TWO_FINGERS');
      expect(find.textContaining('Hai ngón tay'), findsOneWidget);
      _expectNothingCoversVideo(tester);
      expect(tester.getRect(_videoArea), before);
    });
  }

  test('Khung xương khớp với video bị cắt mép kiểu BoxFit.cover', () {
    // Video 480x720 phủ vùng 480x360: cắt trên/dưới mỗi bên 180.
    Offset map(double x, double y, {bool mirror = false}) =>
        HandSkeletonPainter.mapToCanvas(
          HandPoint(x, y, 0),
          const Size(480, 360),
          imageSize: const Size(480, 720),
          mirrorX: mirror,
        );
    expect(map(0.5, 0.5), const Offset(240, 180));
    expect(map(0.25, 0.25), const Offset(120, 0));
    expect(map(0.25, 0.75, mirror: true), const Offset(360, 360));
  });

  testWidgets('Quay lại app từ nền thì camera tự mở lại', (tester) async {
    final (camera, _) = installFakeCamera(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HandCameraView(onGestureDetected: (_) {})),
      ),
    );
    await pumpCamera(tester);
    expect(camera.openedCount, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await pumpCamera(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpCamera(tester);
    expect(camera.openedCount, 2);
  });

  testWidgets('Chuyển giữa 2 màn hình camera không đóng nhầm model native',
      (tester) async {
    final (_, nativeCalls) = installFakeCamera(tester);
    Widget page(String key) => MaterialApp(
          home: Scaffold(
            body: HandCameraView(key: ValueKey(key), onGestureDetected: (_) {}),
          ),
        );
    await tester.pumpWidget(page('a'));
    await pumpCamera(tester);
    await tester.pumpWidget(page('b'));
    await pumpCamera(tester);
    expect(nativeCalls, isNot(contains('dispose')));

    await tester.pumpWidget(const SizedBox());
    await pumpCamera(tester);
    expect(nativeCalls.last, 'dispose');
  });

  testWidgets('SOS vẫn còn nút tắt khi làm cử chỉ khác, không lưu trùng',
      (tester) async {
    installFakeCamera(tester);
    var now = DateTime(2026, 12, 23, 20);
    final saved = <LichSuGiaoTiep>[];
    final emergency = _FakeEmergency();
    final service = GestureCommunicationService(
      tts: _FakeTts(),
      emergency: emergency,
      lookupConfig: (_, _) async => null,
      saveHistory: (record) async => saved.add(record),
      clock: () => now,
    );
    await tester.pumpWidget(
      MaterialApp(home: CommunicationScreen(service: service)),
    );
    await pumpCamera(tester);
    final view = tester.widget<HandCameraView>(find.byType(HandCameraView));

    // Nhiều khung hình liên tiếp của cùng một lần giữ tay.
    view.onGestureDetected('FIST');
    view.onGestureDetected('FIST');
    await pumpCamera(tester);
    expect(saved.length, 1);
    expect(find.byIcon(Icons.notifications_off), findsOneWidget);

    now = now.add(const Duration(seconds: 4));
    view.onGestureDetected('FIST');
    await pumpCamera(tester);
    expect(emergency.triggerCount, 1);

    view.onGestureDetected('OPEN_PALM');
    await pumpCamera(tester);
    expect(saved.length, 2);
    expect(find.byIcon(Icons.notifications_off), findsOneWidget);
  });

  testWidgets('Kéo tốc độ đọc áp dụng cho toàn app', (tester) async {
    Session.instance.currentUser = null;
    addTearDown(() => Session.instance.currentUser = null);
    await tester.pumpWidget(
      const MaterialApp(home: AuthCustomGestureScreen()),
    );
    await tester.scrollUntilVisible(find.byType(Slider), 100);
    await tester.drag(find.byType(Slider), const Offset(500, 0));
    await tester.pump();
    expect(Session.instance.currentUser?.tocDoDocTTS, 1.0);
  });
}
