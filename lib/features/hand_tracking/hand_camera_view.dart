import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/models/models.dart';
import 'data/default_gesture_templates.dart';
import 'models/gesture_template.dart';
import 'models/hand_landmark.dart';
import 'models/scoring_result.dart';
import 'services/gesture_classifier.dart';
import 'services/hand_detector_service.dart';
import 'services/template_scorer.dart';
import 'widgets/camera_info_bars.dart';
import 'widgets/hand_skeleton_painter.dart';
import 'widgets/template_guide_painter.dart';

typedef GestureDetectedCallback = void Function(String maNhanDienAI);

/// Dữ liệu nhận diện của một khung hình.
class _HandFrame {
  const _HandFrame({
    this.landmarks = const [],
    this.score,
    this.topPredictions = const [],
    this.holdProgress = 0.0,
  });

  final List<HandPoint> landmarks;
  final TemplateScoreResult? score;
  final List<TemplateScoreResult> topPredictions;
  final double holdProgress;

  bool get hasHand => landmarks.length >= HandLandmarkIndex.count;
}

/// Widget camera nhận diện 21 điểm khớp bàn tay, vẽ khung xương trực tiếp
/// và hỗ trợ 2 chế độ:
/// 1. **Giao tiếp** (`targetTemplate == null`): nhận diện cử chỉ ổn định -> gọi [onGestureDetected].
/// 2. **Luyện tập theo khuôn** (`targetTemplate != null`): vẽ bóng khuôn cố định sẵn,
///    chấm điểm live 0-100%, tô màu xanh/đỏ từng ngón tay và gọi [onTemplatePassed] khi giữ đạt chuẩn.
///
/// Trên video chỉ vẽ khung xương (hoặc bóng khuôn khi chưa thấy tay). Mọi chữ,
/// điểm số và nút bấm nằm ngoài khung video để không che bàn tay.
class HandCameraView extends StatefulWidget {
  const HandCameraView({
    super.key,
    required this.onGestureDetected,
    this.targetTemplate,
    this.onScoreChanged,
    this.onTemplatePassed,
    this.holdDuration = const Duration(milliseconds: 1200),
    this.enableSimulatorFallback = true,
  });

  final GestureDetectedCallback onGestureDetected;

  /// Khuôn cố định sẵn dùng cho chế độ luyện tập & chấm điểm trực tiếp.
  final GestureTemplate? targetTemplate;

  /// Callback trả kết quả chấm điểm trên từng khung hình.
  /// Trả `null` khi không còn thấy bàn tay.
  final ValueChanged<TemplateScoreResult?>? onScoreChanged;

  /// Callback được gọi khi người dùng giữ cử chỉ khớp khuôn >= ngưỡng trong [holdDuration].
  final ValueChanged<TemplateScoreResult>? onTemplatePassed;

  /// Thời gian cần giữ đúng tư thế để chốt điểm đạt chuẩn.
  final Duration holdDuration;

  /// Hiện thanh mô phỏng cử chỉ 21 khớp khi chưa có camera thật / model native (hữu ích khi test).
  final bool enableSimulatorFallback;

  @override
  State<HandCameraView> createState() => _HandCameraViewState();
}

class _HandCameraViewState extends State<HandCameraView>
    with WidgetsBindingObserver {
  final HandDetectorService _detector = HandDetectorService();
  final TemplateScorer _scorer = const TemplateScorer();
  final GestureClassifier _classifier = GestureClassifier();

  CameraController? _cameraController;
  List<CameraDescription> _cameras = const [];
  int _selectedCameraIdx = 0;

  StreamSubscription<List<HandPoint>>? _landmarkSub;

  /// Đổi theo từng khung hình; chỉ phần nào lắng nghe mới dựng lại,
  /// không setState cả widget (tránh dựng lại CameraPreview ~30 lần/giây).
  final ValueNotifier<_HandFrame> _frame = ValueNotifier(const _HandFrame());

  /// Tăng mỗi lần mở/đóng camera để bỏ kết quả của lần mở đã cũ.
  int _cameraSession = 0;
  bool _startingCamera = false;
  bool _resumeCameraLater = false;

  bool _initializing = true;
  bool _permissionDenied = false;
  bool _permissionPermanentlyDenied = false;
  String? _cameraError;
  bool _showSimulatorBar = false;

  DateTime? _passHoldStartedAt;
  bool _hasTriggeredPassForCurrentTemplate = false;

  @override
  void initState() {
    super.initState();
    _showSimulatorBar = widget.enableSimulatorFallback;
    WidgetsBinding.instance.addObserver(this);
    _landmarkSub = _detector.landmarkStream.listen(_onLandmarksUpdated);
    _initPipeline();
  }

  @override
  void didUpdateWidget(covariant HandCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetTemplate?.maNhanDienAI !=
        widget.targetTemplate?.maNhanDienAI) {
      // Khung hình camera kế tiếp sẽ được chấm theo khuôn mới.
      _resetTemplateProgress();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      if (_cameraController == null && !_startingCamera) return;
      _resumeCameraLater = true;
      _disposeCamera();
      _frame.value = const _HandFrame();
      setState(() => _initializing = true);
    } else if (state == AppLifecycleState.resumed) {
      if (_resumeCameraLater) {
        _startCamera(_selectedCameraIdx);
      } else if (_permissionDenied) {
        _retryIfPermissionGranted();
      }
    }
  }

  /// Người dùng vừa quay lại từ Cài đặt: nếu đã cấp quyền thì mở camera luôn.
  Future<void> _retryIfPermissionGranted() async {
    final granted = await Permission.camera.isGranted;
    if (mounted && granted && _permissionDenied) await _initPipeline();
  }

  Future<void> _initPipeline() async {
    setState(() {
      _initializing = true;
      _cameraError = null;
      _permissionDenied = false;
      _permissionPermanentlyDenied = false;
    });

    final nativeReady = await _detector.initialize();
    if (!mounted) return;
    if (!nativeReady && widget.enableSimulatorFallback) {
      _showSimulatorBar = true;
    }

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (!status.isGranted) {
        setState(() {
          _initializing = false;
          _permissionDenied = true;
          _permissionPermanentlyDenied = status.isPermanentlyDenied;
        });
        return;
      }

      _cameras = await availableCameras();
      if (!mounted) return;
      if (_cameras.isEmpty) {
        setState(() {
          _initializing = false;
          _cameraError = 'Không tìm thấy camera trên thiết bị.';
          _showSimulatorBar = widget.enableSimulatorFallback;
        });
        return;
      }

      // Ưu tiên camera trước để người dùng nhìn thấy tay mình giống gương (như KVSL)
      final frontIdx = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _selectedCameraIdx = frontIdx >= 0 ? frontIdx : 0;
      await _startCamera(_selectedCameraIdx);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _cameraError = 'Camera không khả dụng trên môi trường này.';
        _showSimulatorBar = widget.enableSimulatorFallback;
      });
    }
  }

  Future<void> _startCamera(int index) async {
    if (index < 0 || index >= _cameras.length) return;
    _resumeCameraLater = false;
    final closing = _disposeCamera();
    final session = _cameraSession;
    _startingCamera = true;
    _frame.value = const _HandFrame();
    setState(() => _initializing = true);
    await closing;
    if (!mounted || session != _cameraSession) return;

    final description = _cameras[index];
    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await controller.initialize();
      if (!mounted || session != _cameraSession) {
        await controller.dispose();
        return;
      }

      if (_detector.isNativeReady) {
        await controller.startImageStream((CameraImage image) {
          _detector.processCameraImage(
            image,
            _rotationDegrees(description, controller.value.deviceOrientation),
          );
        });
        if (!mounted || session != _cameraSession) {
          await controller.dispose();
          return;
        }
      }

      setState(() {
        _cameraController = controller;
        _startingCamera = false;
        _initializing = false;
        _cameraError = null;
        if (_detector.isNativeReady) {
          _showSimulatorBar = false;
        }
      });
    } catch (e) {
      await controller.dispose();
      if (!mounted || session != _cameraSession) return;
      setState(() {
        _startingCamera = false;
        _initializing = false;
        _cameraError = 'Không mở được camera: $e';
        _showSimulatorBar = widget.enableSimulatorFallback;
      });
    }
  }

  /// Góc cần xoay ảnh cảm biến để bàn tay đứng thẳng theo hướng đang cầm máy.
  static int _rotationDegrees(
    CameraDescription camera,
    DeviceOrientation orientation,
  ) {
    final device = switch (orientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 90,
      DeviceOrientation.portraitDown => 180,
      DeviceOrientation.landscapeRight => 270,
    };
    return camera.lensDirection == CameraLensDirection.front
        ? (camera.sensorOrientation + device) % 360
        : (camera.sensorOrientation - device + 360) % 360;
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _startingCamera) return;
    _selectedCameraIdx = (_selectedCameraIdx + 1) % _cameras.length;
    await _startCamera(_selectedCameraIdx);
  }

  Future<void> _disposeCamera() async {
    _cameraSession++;
    _startingCamera = false;
    final controller = _cameraController;
    _cameraController = null;
    if (controller == null) return;
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      await controller.dispose();
    } catch (_) {}
  }

  void _resetTemplateProgress() {
    _passHoldStartedAt = null;
    _hasTriggeredPassForCurrentTemplate = false;
    _frame.value = const _HandFrame();
  }

  void _onLandmarksUpdated(List<HandPoint> landmarks) {
    if (!mounted) return;
    final target = widget.targetTemplate;

    if (landmarks.length < HandLandmarkIndex.count) {
      _classifier.reset();
      _passHoldStartedAt = null;
      if (_frame.value.hasHand) {
        _frame.value = const _HandFrame();
        widget.onScoreChanged?.call(null);
      }
      return;
    }

    if (target != null) {
      // Chế độ Luyện tập & Chấm điểm theo khuôn cố định sẵn
      final score = _scorer.score(landmarks, target);
      widget.onScoreChanged?.call(score);

      var progress = 0.0;
      if (score.isPassing) {
        final now = DateTime.now();
        _passHoldStartedAt ??= now;
        final elapsedMs = now.difference(_passHoldStartedAt!).inMilliseconds;
        progress =
            (elapsedMs / widget.holdDuration.inMilliseconds).clamp(0.0, 1.0);
        if (progress >= 1.0 && !_hasTriggeredPassForCurrentTemplate) {
          _hasTriggeredPassForCurrentTemplate = true;
          widget.onTemplatePassed?.call(score);
          widget.onGestureDetected(target.maNhanDienAI);
        }
      } else {
        _passHoldStartedAt = null;
      }

      _frame.value = _HandFrame(
        landmarks: landmarks,
        score: score,
        holdProgress: progress,
      );
    } else {
      // Chế độ Giao tiếp: phân loại cử chỉ + lọc ổn định N khung hình
      final classification = _classifier.processFrame(landmarks);
      if (classification.stableGestureId != null) {
        widget.onGestureDetected(classification.stableGestureId!);
      }
      _frame.value = _HandFrame(
        landmarks: landmarks,
        topPredictions: classification.topPredictions,
      );
    }
  }

  /// Bơm 21 điểm mô phỏng của một cử chỉ để xem trực tiếp khung xương,
  /// thanh điểm khuôn chuẩn và gọi callback (hữu ích khi test/máy ảo).
  void _simulateGesture(String maNhanDienAI) {
    final template = DefaultGestureTemplates.findById(maNhanDienAI);
    if (template != null) {
      // Chiếu khuôn chuẩn hóa về hệ tọa độ màn hình [0..1]
      final projected = template.referenceLandmarks
          .map((p) => HandPoint(0.5 + p.x * 0.22, 0.78 + p.y * 0.22, p.z))
          .toList();
      _detector.emitSimulatedLandmarks(projected);

      final target = widget.targetTemplate;
      if (target != null) {
        final score = _scorer.score(projected, target);
        widget.onScoreChanged?.call(score);
        _frame.value = _HandFrame(
          landmarks: projected,
          score: score,
          holdProgress: score.isPassing ? 1.0 : 0.0,
        );
        if (score.isPassing && !_hasTriggeredPassForCurrentTemplate) {
          _hasTriggeredPassForCurrentTemplate = true;
          widget.onTemplatePassed?.call(score);
          widget.onGestureDetected(target.maNhanDienAI);
        }
        return;
      }
    }
    widget.onGestureDetected(maNhanDienAI);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _landmarkSub?.cancel();
    _disposeCamera();
    _detector.dispose();
    _frame.dispose();
    super.dispose();
  }

  bool get _isFrontCamera {
    if (_cameras.isEmpty || _selectedCameraIdx >= _cameras.length) return true;
    return _cameras[_selectedCameraIdx].lensDirection ==
        CameraLensDirection.front;
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.targetTemplate;
    final showSimulator = widget.enableSimulatorFallback && _showSimulatorBar;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Màn hình ngang (tablet, điện thoại xoay ngang): đưa thông tin sang
        // bên phải để video giữ được chiều cao.
        final sideBySide = template != null &&
            constraints.maxWidth >= 560 &&
            constraints.maxWidth > constraints.maxHeight * 1.2;

        final Widget content;
        if (sideBySide) {
          content = Row(
            children: [
              Expanded(child: _buildVideoArea(context)),
              const SizedBox(width: 12),
              SizedBox(
                width: 280,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildInfoBar(template),
                      const SizedBox(height: 8),
                      _buildStatusBar(),
                    ],
                  ),
                ),
              ),
            ],
          );
        } else {
          content = Column(
            children: [
              if (template != null) ...[
                _buildInfoBar(template),
                const SizedBox(height: 8),
              ],
              Expanded(child: _buildVideoArea(context)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: template == null ? 12 : 0,
                ),
                child: _buildStatusBar(),
              ),
            ],
          );
        }

        return Column(
          children: [
            Expanded(child: content),
            if (showSimulator) _buildSimulatorPanel(context),
          ],
        );
      },
    );
  }

  /// Vùng video: chỉ có hình camera và nét vẽ bàn tay.
  Widget _buildVideoArea(BuildContext context) {
    return ClipRRect(
      key: const ValueKey('camera-video-area'),
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: const Color(0xFF0F172A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildCameraLayer(context),
            RepaintBoundary(child: _buildHandLayer()),
          ],
        ),
      ),
    );
  }

  Widget _buildHandLayer() {
    final controller = _cameraController;
    final template = widget.targetTemplate;

    return ValueListenableBuilder<_HandFrame>(
      valueListenable: _frame,
      builder: (context, frame, _) {
        if (frame.hasHand) {
          return CustomPaint(
            painter: HandSkeletonPainter(
              landmarks: frame.landmarks,
              scoreResult: frame.score,
              mirrorX: _isFrontCamera && _detector.isNativeReady,
              imageSize:
                  controller == null ? null : _uprightPreviewSize(controller.value),
            ),
          );
        }
        // Bóng khuôn chỉ hiện khi camera chạy mà chưa thấy tay; thấy tay rồi
        // thì nhường chỗ cho khung xương, hình mẫu vẫn còn ở thẻ thông tin.
        if (template != null && controller != null) {
          return CustomPaint(painter: TemplateGuidePainter(template: template));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildInfoBar(GestureTemplate template) {
    return ValueListenableBuilder<_HandFrame>(
      valueListenable: _frame,
      builder: (context, frame, _) => PracticeInfoBar(
        template: template,
        scoreResult: frame.score,
        holdProgress: frame.holdProgress,
      ),
    );
  }

  Widget _buildStatusBar() {
    final actions = _buildCameraActions();
    return ValueListenableBuilder<_HandFrame>(
      valueListenable: _frame,
      builder: (context, frame, _) => CameraStatusBar(
        isPractice: widget.targetTemplate != null,
        scoreResult: frame.score,
        holdProgress: frame.holdProgress,
        topPredictions: frame.topPredictions,
        actions: actions,
      ),
    );
  }

  /// Kích thước khung hình theo chiều đang cầm máy (previewSize luôn là ngang).
  static Size _uprightPreviewSize(CameraValue value) {
    final size = value.previewSize ?? const Size(1280, 720);
    final landscape = value.deviceOrientation == DeviceOrientation.landscapeLeft ||
        value.deviceOrientation == DeviceOrientation.landscapeRight;
    return landscape ? size : size.flipped;
  }

  Widget _buildCameraLayer(BuildContext context) {
    if (_permissionDenied) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off, size: 56, color: Colors.white70),
              const SizedBox(height: 12),
              const Text(
                'Ứng dụng cần quyền Camera để nhận diện bàn tay.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _permissionPermanentlyDenied
                    ? openAppSettings
                    : _initPipeline,
                icon: const Icon(Icons.settings),
                label: Text(
                  _permissionPermanentlyDenied
                      ? 'Mở Cài đặt ứng dụng'
                      : 'Cấp quyền Camera',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final controller = _cameraController;
    if (controller != null && controller.value.isInitialized) {
      return ValueListenableBuilder<CameraValue>(
        valueListenable: controller,
        builder: (context, value, preview) => FittedBox(
          fit: BoxFit.cover,
          child: SizedBox.fromSize(
            size: _uprightPreviewSize(value),
            child: preview,
          ),
        ),
        child: CameraPreview(controller),
      );
    }

    if (_initializing) {
      return const Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF38BDF8)),
              SizedBox(height: 12),
              Text(
                'Đang khởi động camera nhận diện 21 khớp...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pan_tool_alt, size: 48, color: Color(0xFF38BDF8)),
            const SizedBox(height: 10),
            Text(
              _cameraError ?? 'Chế độ mô phỏng khung xương 21 khớp',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            if (_detector.statusMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                _detector.statusMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCameraActions() {
    // Khi nhận diện thật đang chạy, bản release không cần nút mô phỏng.
    final showSimulatorToggle = widget.enableSimulatorFallback &&
        (kDebugMode || !_detector.isNativeReady || _cameraController == null);

    return [
      if (_cameras.length >= 2)
        IconButton.filledTonal(
          tooltip: 'Đổi camera trước/sau',
          onPressed: _switchCamera,
          icon: const Icon(Icons.cameraswitch),
        ),
      if (showSimulatorToggle)
        IconButton.filledTonal(
          tooltip: _showSimulatorBar
              ? 'Ẩn thanh mô phỏng'
              : 'Hiện thanh mô phỏng 21 khớp',
          onPressed: () =>
              setState(() => _showSimulatorBar = !_showSimulatorBar),
          icon: Icon(
            _showSimulatorBar ? Icons.keyboard_arrow_down : Icons.tune,
          ),
        ),
    ];
  }

  Widget _buildSimulatorPanel(BuildContext context) {
    final codes = widget.targetTemplate != null
        ? {
            ...MaNhanDienAI.all,
            widget.targetTemplate!.maNhanDienAI,
          }.toList()
        : MaNhanDienAI.all;

    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Mô phỏng cử chỉ 21 khớp (dùng khi kiểm thử không có camera/model):',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          // Một hàng cuộn ngang để không lấn chiều cao của video.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final ma in codes)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: OutlinedButton(
                      onPressed: () => _simulateGesture(ma),
                      child: Text(ma),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
