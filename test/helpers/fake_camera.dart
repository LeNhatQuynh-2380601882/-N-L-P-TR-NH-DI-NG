import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/data/default_gesture_templates.dart';

/// Camera giả 720x480 để kiểm thử giao diện khi camera đang chạy.
class FakeCameraPlatform extends CameraPlatform {
  int openedCount = 0;

  Stream<T> _never<T>() => StreamController<T>.broadcast().stream;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
        CameraDescription(
          name: 'front',
          lensDirection: CameraLensDirection.front,
          sensorOrientation: 270,
        ),
        CameraDescription(
          name: 'back',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
        ),
      ];

  @override
  Future<int> createCameraWithSettings(
    CameraDescription cameraDescription,
    MediaSettings mediaSettings,
  ) async =>
      ++openedCount;

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(
        CameraInitializedEvent(
          cameraId,
          720,
          480,
          ExposureMode.auto,
          false,
          FocusMode.auto,
          false,
        ),
      );

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) => _never();

  @override
  Stream<CameraClosingEvent> onCameraClosing(int cameraId) => _never();

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      _never();

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int cameraId, {
    CameraImageStreamOptions? options,
  }) =>
      _never();

  @override
  Future<void> dispose(int cameraId) async {}

  @override
  Widget buildPreview(int cameraId) => const SizedBox.expand();
}

const _channel = MethodChannel('com.nhom5.handspeak/hand_landmarker');
const _stream = 'com.nhom5.handspeak/hand_landmarker_stream';

/// Gắn camera giả và bộ nhận diện native giả; trả về danh sách lệnh native đã gọi.
(FakeCameraPlatform, List<String>) installFakeCamera(WidgetTester tester) {
  final camera = FakeCameraPlatform();
  final nativeCalls = <String>[];
  CameraPlatform.instance = camera;
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    nativeCalls.add(call.method);
    return call.method == 'initialize' ? true : null;
  });
  messenger.setMockMethodCallHandler(
    const MethodChannel(_stream),
    (_) async => null,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (call) async => call.method == 'requestPermissions' ? {1: 1} : 1,
  );
  addTearDown(() {
    messenger.setMockMethodCallHandler(_channel, null);
    messenger.setMockMethodCallHandler(const MethodChannel(_stream), null);
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      null,
    );
  });
  return (camera, nativeCalls);
}

Future<void> pumpCamera(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Giả lập native trả về 21 điểm khớp của cử chỉ [gestureId] (null: mất tay).
Future<void> emitHand(WidgetTester tester, String? gestureId) async {
  final landmarks = gestureId == null
      ? const <double>[]
      : [
          for (final p
              in DefaultGestureTemplates.byId[gestureId]!.referenceLandmarks)
            ...[0.5 + p.x * 0.15, 0.7 + p.y * 0.1, p.z],
        ];
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _stream,
    const StandardMethodCodec().encodeSuccessEnvelope(landmarks),
    (_) {},
  );
  await tester.pump();
  await tester.pump();
}
