import 'hand_landmark.dart';

/// Phản hồi chấm điểm chi tiết cho từng ngón tay.
class FingerFeedback {
  const FingerFeedback({
    required this.finger,
    required this.score,
    required this.isCorrect,
    required this.actualCurl,
    required this.expectedMinCurl,
    required this.expectedMaxCurl,
    this.suggestion,
  });

  final FingerType finger;
  final double score; // 0.0 - 1.0
  final bool isCorrect;
  final double actualCurl;
  final double expectedMinCurl;
  final double expectedMaxCurl;
  final String? suggestion;
}

/// Kết quả chấm điểm trực tiếp khi so khớp bàn tay người dùng với khuôn cố định.
class TemplateScoreResult {
  const TemplateScoreResult({
    required this.templateId,
    required this.overallScore,
    required this.curlScore,
    required this.geometryScore,
    required this.distanceScore,
    required this.passThreshold,
    required this.fingerFeedbacks,
    required this.primaryHint,
  });

  final String templateId;
  final double overallScore; // 0.0 - 1.0
  final double curlScore;
  final double geometryScore;
  final double distanceScore;
  final double passThreshold;
  final Map<FingerType, FingerFeedback> fingerFeedbacks;
  final String primaryHint;

  int get percentage => (overallScore * 100).round().clamp(0, 100);

  bool get isPassing => overallScore >= passThreshold;
}
