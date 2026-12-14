import '../../../core/models/enums.dart';
import '../data/default_gesture_templates.dart';
import '../models/gesture_template.dart';
import '../models/hand_landmark.dart';
import '../models/scoring_result.dart';
import 'template_scorer.dart';

/// Kết quả nhận diện cử chỉ trên từng khung hình cho màn hình Giao tiếp.
class ClassificationFrameResult {
  const ClassificationFrameResult({
    required this.topPredictions,
    this.stableGestureId,
    required this.stabilityProgress,
  });

  /// Top dự đoán sắp theo điểm giảm dần (tương tự KVSL).
  final List<TemplateScoreResult> topPredictions;

  /// Mã cử chỉ đã ổn định đủ số khung hình liên tiếp (khác null khi sẵn sàng phát TTS/SOS).
  final String? stableGestureId;

  /// Tiến độ giữ ổn định (0.0 .. 1.0) cho cử chỉ dẫn đầu.
  final double stabilityProgress;

  TemplateScoreResult? get best =>
      topPredictions.isEmpty ? null : topPredictions.first;
}

/// Phân loại cử chỉ thời gian thực kèm bộ lọc ổn định qua nhiều khung hình liên tiếp
/// (tránh nhận nhầm khi người dùng đang đổi dáng tay).
class GestureClassifier {
  GestureClassifier({
    List<GestureTemplate>? templates,
    TemplateScorer? scorer,
    this.minConfidence = 0.78,
    this.requiredStableFrames = 5,
  })  : _templates = templates ??
            MaNhanDienAI.all
                .map(DefaultGestureTemplates.findById)
                .whereType<GestureTemplate>()
                .toList(),
        _scorer = scorer ?? const TemplateScorer();

  final List<GestureTemplate> _templates;
  final TemplateScorer _scorer;
  final double minConfidence;
  final int requiredStableFrames;

  String? _lastCandidate;
  int _stableCount = 0;

  void reset() {
    _lastCandidate = null;
    _stableCount = 0;
  }

  ClassificationFrameResult processFrame(List<HandPoint> rawLandmarks) {
    if (rawLandmarks.length < HandLandmarkIndex.count) {
      reset();
      return const ClassificationFrameResult(
        topPredictions: [],
        stabilityProgress: 0.0,
      );
    }

    final ranked = _scorer.rankTemplates(
      rawLandmarks,
      templates: _templates,
      topK: 3,
    );
    if (ranked.isEmpty) {
      reset();
      return const ClassificationFrameResult(
        topPredictions: [],
        stabilityProgress: 0.0,
      );
    }

    final best = ranked.first;
    if (best.overallScore < minConfidence) {
      reset();
      return ClassificationFrameResult(
        topPredictions: ranked,
        stabilityProgress: 0.0,
      );
    }

    if (_lastCandidate == best.templateId) {
      _stableCount++;
    } else {
      _lastCandidate = best.templateId;
      _stableCount = 1;
    }

    final progress = (_stableCount / requiredStableFrames).clamp(0.0, 1.0);
    final isConfirmed = _stableCount >= requiredStableFrames;

    return ClassificationFrameResult(
      topPredictions: ranked,
      stableGestureId: isConfirmed ? best.templateId : null,
      stabilityProgress: progress,
    );
  }
}
