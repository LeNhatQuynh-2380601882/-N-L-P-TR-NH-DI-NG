import '../data/default_gesture_templates.dart';
import '../models/gesture_template.dart';
import '../models/hand_landmark.dart';
import '../models/scoring_result.dart';
import 'landmark_normalizer.dart';

/// Động cơ chấm điểm trực tiếp bàn tay người dùng so với khuôn cố định sẵn.
class TemplateScorer {
  const TemplateScorer();

  /// Chấm điểm 21 khớp [rawLandmarks] so với khuôn [template].
  TemplateScoreResult score(
    List<HandPoint> rawLandmarks,
    GestureTemplate template,
  ) {
    if (rawLandmarks.length < HandLandmarkIndex.count) {
      return TemplateScoreResult(
        templateId: template.maNhanDienAI,
        overallScore: 0.0,
        curlScore: 0.0,
        geometryScore: 0.0,
        distanceScore: 0.0,
        passThreshold: template.passThreshold,
        fingerFeedbacks: const {},
        primaryHint: 'Hãy đưa bàn tay vào trong khung hình',
      );
    }

    final normalized = LandmarkNormalizer.normalizeBestHandedness(
      rawLandmarks,
      template.referenceLandmarks,
    );
    final curls = LandmarkNormalizer.computeFingerCurls(normalized);

    // 1. Chấm điểm độ gập từng ngón tay
    final fingerFeedbacks = <FingerType, FingerFeedback>{};
    var weightedCurlSum = 0.0;
    var totalWeight = 0.0;
    FingerFeedback? worstFinger;

    for (final entry in template.fingerRules.entries) {
      final finger = entry.key;
      final rule = entry.value;
      final actual = curls[finger] ?? 0.5;

      double fingerScore;
      String? suggestion;

      if (actual < rule.minCurl) {
        final deficit = rule.minCurl - actual;
        fingerScore = (1.0 - deficit * 2.2).clamp(0.0, 1.0);
        suggestion =
            rule.hintIfTooExtended ?? 'Co ${finger.tenTiengViet.toLowerCase()} lại';
      } else if (actual > rule.maxCurl) {
        final excess = actual - rule.maxCurl;
        fingerScore = (1.0 - excess * 2.2).clamp(0.0, 1.0);
        suggestion =
            rule.hintIfTooCurled ?? 'Duỗi thẳng ${finger.tenTiengViet.toLowerCase()}';
      } else {
        fingerScore = 1.0;
      }

      final feedback = FingerFeedback(
        finger: finger,
        score: fingerScore,
        isCorrect: fingerScore >= 0.78,
        actualCurl: actual,
        expectedMinCurl: rule.minCurl,
        expectedMaxCurl: rule.maxCurl,
        suggestion: suggestion,
      );
      fingerFeedbacks[finger] = feedback;

      weightedCurlSum += fingerScore * rule.weight;
      totalWeight += rule.weight;

      if (!feedback.isCorrect &&
          (worstFinger == null || feedback.score < worstFinger.score)) {
        worstFinger = feedback;
      }
    }

    final curlScore =
        totalWeight > 0 ? (weightedCurlSum / totalWeight).clamp(0.0, 1.0) : 0.0;

    // 2. Chấm điểm khớp hình học 21 điểm chuẩn hóa
    final geometryScore = LandmarkNormalizer.geometrySimilarity(
      normalized,
      template.referenceLandmarks,
    );

    // 3. Chấm điểm khoảng cách đặc trưng (nếu khuôn có ràng buộc chạm đầu ngón)
    var distanceScore = 1.0;
    String? distanceHint;
    if (template.distanceRules.isNotEmpty) {
      var distSum = 0.0;
      var worstDistScore = 1.0;
      for (final rule in template.distanceRules) {
        final d = normalized[rule.landmarkA]
            .distance2DTo(normalized[rule.landmarkB]);
        double s;
        if (d < rule.minDistance) {
          s = (1.0 - (rule.minDistance - d) * 2.0).clamp(0.0, 1.0);
        } else if (d > rule.maxDistance) {
          s = (1.0 - (d - rule.maxDistance) * 1.8).clamp(0.0, 1.0);
        } else {
          s = 1.0;
        }
        distSum += s;
        if (s < 0.75 && s < worstDistScore) {
          worstDistScore = s;
          distanceHint = rule.hint;
        }
      }
      distanceScore = (distSum / template.distanceRules.length).clamp(0.0, 1.0);
    }

    final rawOverall = template.distanceRules.isEmpty
        ? (curlScore * 0.62 + geometryScore * 0.38).clamp(0.0, 1.0)
        : (curlScore * 0.50 + geometryScore * 0.30 + distanceScore * 0.20)
            .clamp(0.0, 1.0);

    // Phạt điểm nếu có ngón tay sai rõ rệt (tránh nắm tay FIST bị chấm đậu thành ONE_FINGER)
    final minFingerScore = fingerFeedbacks.values.isEmpty
        ? 1.0
        : fingerFeedbacks.values
            .map((f) => f.score)
            .reduce((a, b) => a < b ? a : b);
    var penaltyFactor = 1.0;
    if (minFingerScore < 0.55) {
      penaltyFactor = (0.65 + 0.35 * (minFingerScore / 0.55)).clamp(0.60, 1.0);
    }
    if (distanceScore < 0.55) {
      penaltyFactor *= 0.78;
    }

    final overallScore = (rawOverall * penaltyFactor).clamp(0.0, 1.0);

    final primaryHint = overallScore >= template.passThreshold
        ? 'Giữ nguyên tư thế rất tốt!'
        : (distanceHint ??
            worstFinger?.suggestion ??
            'Điều chỉnh bàn tay khớp vào khung mẫu');

    return TemplateScoreResult(
      templateId: template.maNhanDienAI,
      overallScore: overallScore,
      curlScore: curlScore,
      geometryScore: geometryScore,
      distanceScore: distanceScore,
      passThreshold: template.passThreshold,
      fingerFeedbacks: fingerFeedbacks,
      primaryHint: primaryHint,
    );
  }

  /// Chấm điểm bàn tay với nhiều khuôn và trả về Top-K dự đoán cao nhất
  /// (tương tự bảng Top 3 predictions của dự án KVSL).
  List<TemplateScoreResult> rankTemplates(
    List<HandPoint> rawLandmarks, {
    List<GestureTemplate>? templates,
    int topK = 3,
  }) {
    final candidates = templates ?? DefaultGestureTemplates.all;
    final results = candidates.map((t) => score(rawLandmarks, t)).toList()
      ..sort((a, b) => b.overallScore.compareTo(a.overallScore));
    if (results.length <= topK) return results;
    return results.sublist(0, topK);
  }
}
