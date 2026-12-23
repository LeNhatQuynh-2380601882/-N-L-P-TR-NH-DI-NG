import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/hand_landmark.dart';
import 'landmark_normalizer.dart';

/// Dịch vụ cầu nối nhận diện 21 điểm khớp bàn tay từ MediaPipe (Android Native)
/// qua MethodChannel/EventChannel, kèm bộ lọc làm mượt EMA và fallback an toàn.
class HandDetectorService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.nhom5.handspeak/hand_landmarker');
  static const EventChannel _eventChannel =
      EventChannel('com.nhom5.handspeak/hand_landmarker_stream');

  final StreamController<List<HandPoint>> _landmarkController =
      StreamController<List<HandPoint>>.broadcast();

  /// Số instance đang dùng chung bộ nhận diện native. Khi chuyển màn hình,
  /// widget mới khởi tạo trước khi widget cũ dispose, nên chỉ instance cuối
  /// cùng mới được đóng model.
  static int _nativeUsers = 0;
  bool _countedAsUser = false;

  StreamSubscription<dynamic>? _nativeSub;
  List<HandPoint>? _smoothedLandmarks;
  bool _isNativeReady = false;
  bool _isProcessingFrame = false;
  String? _statusMessage;

  Stream<List<HandPoint>> get landmarkStream => _landmarkController.stream;

  bool get isNativeReady => _isNativeReady;

  String? get statusMessage => _statusMessage;

  /// Khởi tạo MediaPipe Hand Landmarker phía Android native (nếu khả dụng).
  Future<bool> initialize() async {
    if (!_countedAsUser) {
      _countedAsUser = true;
      _nativeUsers++;
    }
    try {
      final ready = await _methodChannel.invokeMethod<bool>('initialize');
      _isNativeReady = ready ?? false;
      if (_isNativeReady) {
        _statusMessage = 'MediaPipe 21 khớp đã sẵn sàng';
        _nativeSub?.cancel();
        _nativeSub = _eventChannel.receiveBroadcastStream().listen(
          _handleNativeEvent,
          onError: (Object error) {
            debugPrint('HandDetectorService stream error: $error');
          },
        );
      } else {
        _statusMessage =
            'Chưa có model hand_landmarker.task — đang bật chế độ mô phỏng 21 khớp.';
      }
      return _isNativeReady;
    } on MissingPluginException {
      _isNativeReady = false;
      _statusMessage =
          'Chế độ mô phỏng 21 khớp (chưa gắn native MediaPipe trên thiết bị này).';
      return false;
    } on PlatformException catch (e) {
      _isNativeReady = false;
      _statusMessage = e.message ?? 'Không khởi tạo được MediaPipe native.';
      return false;
    }
  }

  /// Gửi khung hình YUV420 từ CameraController sang native MediaPipe (non-blocking).
  Future<void> processCameraImage(
    CameraImage image,
    int rotationDegrees,
  ) async {
    if (!_isNativeReady || _isProcessingFrame) return;
    _isProcessingFrame = true;
    try {
      final yPlane = image.planes.isNotEmpty ? image.planes[0].bytes : Uint8List(0);
      final uPlane = image.planes.length > 1 ? image.planes[1].bytes : Uint8List(0);
      final vPlane = image.planes.length > 2 ? image.planes[2].bytes : Uint8List(0);

      await _methodChannel.invokeMethod<void>('processFrame', {
        'width': image.width,
        'height': image.height,
        'rotation': rotationDegrees,
        'yBytes': yPlane,
        'uBytes': uPlane,
        'vBytes': vPlane,
        'yRowStride': image.planes.isNotEmpty ? image.planes[0].bytesPerRow : 0,
        'uvRowStride': image.planes.length > 1 ? image.planes[1].bytesPerRow : 0,
        'uvPixelStride':
            image.planes.length > 1 ? (image.planes[1].bytesPerPixel ?? 1) : 1,
      });
    } on PlatformException catch (e) {
      debugPrint('HandDetectorService processFrame error: ${e.message}');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Bơm trực tiếp 21 điểm khớp (dùng cho chế độ mô phỏng/kiểm thử trên máy ảo).
  void emitSimulatedLandmarks(List<HandPoint> landmarks) {
    if (_landmarkController.isClosed) return;
    if (landmarks.length < HandLandmarkIndex.count) {
      _smoothedLandmarks = null;
      _landmarkController.add(const []);
      return;
    }
    _smoothedLandmarks =
        LandmarkNormalizer.smoothLandmarks(_smoothedLandmarks, landmarks, alpha: 0.7);
    _landmarkController.add(_smoothedLandmarks!);
  }

  void _handleNativeEvent(dynamic event) {
    if (_landmarkController.isClosed) return;
    if (event is! List || event.length < HandLandmarkIndex.count * 3) {
      _smoothedLandmarks = null;
      _landmarkController.add(const []);
      return;
    }

    final raw = List<HandPoint>.generate(HandLandmarkIndex.count, (i) {
      final base = i * 3;
      return HandPoint(
        (event[base] as num).toDouble(),
        (event[base + 1] as num).toDouble(),
        (event[base + 2] as num).toDouble(),
      );
    });

    _smoothedLandmarks =
        LandmarkNormalizer.smoothLandmarks(_smoothedLandmarks, raw, alpha: 0.55);
    _landmarkController.add(_smoothedLandmarks!);
  }

  Future<void> dispose() async {
    var isLastUser = false;
    if (_countedAsUser) {
      _countedAsUser = false;
      _nativeUsers--;
      isLastUser = _nativeUsers == 0;
    }
    // Gửi lệnh đóng ngay, không chờ hủy stream, để luôn đứng trước lệnh
    // initialize của màn hình mở sau.
    final cancelled = _nativeSub?.cancel();
    _nativeSub = null;
    if (_isNativeReady && isLastUser) {
      try {
        await _methodChannel.invokeMethod<void>('dispose');
      } catch (_) {}
    }
    await cancelled;
    await _landmarkController.close();
  }
}
