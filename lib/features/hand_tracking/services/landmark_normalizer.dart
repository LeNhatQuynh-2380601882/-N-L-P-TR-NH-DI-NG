import 'dart:math' as math;

import '../models/hand_landmark.dart';

/// Chuẩn hóa 21 điểm khớp bàn tay (bất biến theo vị trí & khoảng cách camera),
/// tính góc gập (curl) 5 ngón tay, làm mượt khung hình và nội suy chuỗi 60 frame (từ KVSL).
abstract final class LandmarkNormalizer {
  /// Chuẩn hóa 21 điểm về gốc cổ tay (0, 0, 0) và tỷ lệ theo độ dài lòng bàn tay (0 -> 9).
  /// Nếu [mirrorX] = true, đảo trục X để chuẩn hóa tay trái/phải về cùng một khuôn.
  static List<HandPoint> normalize(
    List<HandPoint> raw, {
    bool mirrorX = false,
  }) {
    if (raw.length < HandLandmarkIndex.count) return const [];

    final wrist = raw[HandLandmarkIndex.wrist];
    final middleMcp = raw[HandLandmarkIndex.middleMcp];
    var scale = wrist.distance2DTo(middleMcp);
    if (scale < 1e-4) {
      scale = wrist.distance2DTo(raw[HandLandmarkIndex.indexMcp]);
    }
    if (scale < 1e-4) scale = 1.0;

    final signX = mirrorX ? -1.0 : 1.0;
    return List<HandPoint>.generate(HandLandmarkIndex.count, (i) {
      final p = raw[i];
      return HandPoint(
        ((p.x - wrist.x) / scale) * signX,
        (p.y - wrist.y) / scale,
        (p.z - wrist.z) / scale,
      );
    });
  }

  /// Tự động chọn hướng (nguyên bản hoặc lật gương trục X) khớp nhất với khuôn chuẩn
  /// để người dùng dùng tay trái hay tay phải đều được chấm điểm công bằng.
  static List<HandPoint> normalizeBestHandedness(
    List<HandPoint> raw,
    List<HandPoint> reference,
  ) {
    final normal = normalize(raw, mirrorX: false);
    final mirrored = normalize(raw, mirrorX: true);
    if (normal.isEmpty || reference.length < HandLandmarkIndex.count) {
      return normal;
    }

    final simNormal = geometrySimilarity(normal, reference);
    final simMirrored = geometrySimilarity(mirrored, reference);
    return simMirrored > simNormal ? mirrored : normal;
  }

  /// Làm mượt tọa độ giữa 2 khung hình liên tiếp bằng EMA (Exponential Moving Average)
  /// giúp khung xương vẽ trên camera mượt, không bị rung giật.
  static List<HandPoint> smoothLandmarks(
    List<HandPoint>? previous,
    List<HandPoint> current, {
    double alpha = 0.55,
  }) {
    if (previous == null ||
        previous.length != current.length ||
        current.isEmpty) {
      return current;
    }
    final clampedAlpha = alpha.clamp(0.1, 1.0);
    final inv = 1.0 - clampedAlpha;
    return List<HandPoint>.generate(current.length, (i) {
      final p = previous[i];
      final c = current[i];
      return HandPoint(
        p.x * inv + c.x * clampedAlpha,
        p.y * inv + c.y * clampedAlpha,
        p.z * inv + c.z * clampedAlpha,
      );
    });
  }

  /// Tính độ gập (curl) trong [0.0, 1.0] cho từng ngón tay:
  /// - 0.0: duỗi thẳng hoàn toàn (góc khớp ~ 180°)
  /// - 1.0: gập sát hoàn toàn (góc khớp nhỏ / đầu ngón thu gần lòng bàn tay)
  static Map<FingerType, double> computeFingerCurls(List<HandPoint> landmarks) {
    if (landmarks.length < HandLandmarkIndex.count) return const {};

    final wrist = landmarks[HandLandmarkIndex.wrist];
    final palmSize =
        math.max(wrist.distance2DTo(landmarks[HandLandmarkIndex.middleMcp]), 1e-4);

    return {
      FingerType.thumb: _computeThumbCurl(landmarks, palmSize),
      FingerType.indexFinger: _computeRegularFingerCurl(
        landmarks,
        HandLandmarkIndex.indexMcp,
        HandLandmarkIndex.indexPip,
        HandLandmarkIndex.indexDip,
        HandLandmarkIndex.indexTip,
        palmSize,
      ),
      FingerType.middle: _computeRegularFingerCurl(
        landmarks,
        HandLandmarkIndex.middleMcp,
        HandLandmarkIndex.middlePip,
        HandLandmarkIndex.middleDip,
        HandLandmarkIndex.middleTip,
        palmSize,
      ),
      FingerType.ring: _computeRegularFingerCurl(
        landmarks,
        HandLandmarkIndex.ringMcp,
        HandLandmarkIndex.ringPip,
        HandLandmarkIndex.ringDip,
        HandLandmarkIndex.ringTip,
        palmSize,
      ),
      FingerType.pinky: _computeRegularFingerCurl(
        landmarks,
        HandLandmarkIndex.pinkyMcp,
        HandLandmarkIndex.pinkyPip,
        HandLandmarkIndex.pinkyDip,
        HandLandmarkIndex.pinkyTip,
        palmSize,
      ),
    };
  }

  static double _computeThumbCurl(List<HandPoint> lm, double palmSize) {
    final angleMcp = jointAngleDegrees(
      lm[HandLandmarkIndex.thumbCmc],
      lm[HandLandmarkIndex.thumbMcp],
      lm[HandLandmarkIndex.thumbIp],
    );
    final angleIp = jointAngleDegrees(
      lm[HandLandmarkIndex.thumbMcp],
      lm[HandLandmarkIndex.thumbIp],
      lm[HandLandmarkIndex.thumbTip],
    );
    // Khi duỗi thẳng: góc ~ 165-180°; khi co vào lòng bàn tay: góc ~ 95-130°
    final angleCurl = (((175.0 - angleMcp) / 75.0).clamp(0.0, 1.0) * 0.45 +
            ((175.0 - angleIp) / 80.0).clamp(0.0, 1.0) * 0.55)
        .clamp(0.0, 1.0);

    // Kết hợp khoảng cách từ đầu ngón cái đến gốc ngón út (17)
    final tipToPinkyMcp =
        lm[HandLandmarkIndex.thumbTip].distance2DTo(lm[HandLandmarkIndex.pinkyMcp]) /
            palmSize;
    // Xa (~1.25+) -> duỗi; gần (~0.45) -> co vào lòng bàn tay
    final distCurl = ((1.20 - tipToPinkyMcp) / 0.75).clamp(0.0, 1.0);

    return (angleCurl * 0.55 + distCurl * 0.45).clamp(0.0, 1.0);
  }

  static double _computeRegularFingerCurl(
    List<HandPoint> lm,
    int mcpIdx,
    int pipIdx,
    int dipIdx,
    int tipIdx,
    double palmSize,
  ) {
    final anglePip = jointAngleDegrees(lm[mcpIdx], lm[pipIdx], lm[dipIdx]);
    final angleDip = jointAngleDegrees(lm[pipIdx], lm[dipIdx], lm[tipIdx]);

    // Góc 175° -> curl 0.0; góc <= 55° -> curl 1.0
    final pipCurl = ((175.0 - anglePip) / 120.0).clamp(0.0, 1.0);
    final dipCurl = ((175.0 - angleDip) / 120.0).clamp(0.0, 1.0);
    final angleCurl = pipCurl * 0.65 + dipCurl * 0.35;

    // Tỷ lệ khoảng cách đầu ngón -> cổ tay so với khớp gốc -> cổ tay
    final wrist = lm[HandLandmarkIndex.wrist];
    final tipDist = lm[tipIdx].distance2DTo(wrist) / palmSize;
    final mcpDist = lm[mcpIdx].distance2DTo(wrist) / palmSize;
    // Khi duỗi: tipDist - mcpDist >= 0.70; khi gập: tipDist <= mcpDist + 0.05
    final extensionRatio = ((tipDist - mcpDist) / 0.75).clamp(0.0, 1.0);
    final distCurl = 1.0 - extensionRatio;

    return (angleCurl * 0.60 + distCurl * 0.40).clamp(0.0, 1.0);
  }

  /// Tính góc (độ, 0..180) tại đỉnh [b] tạo bởi hai đoạn [a->b] và [c->b].
  static double jointAngleDegrees(HandPoint a, HandPoint b, HandPoint c) {
    final v1 = a - b;
    final v2 = c - b;
    final mag = v1.length2D * v2.length2D;
    if (mag < 1e-6) return 180.0;
    final cosAngle = (v1.dot2D(v2) / mag).clamp(-1.0, 1.0);
    return math.acos(cosAngle) * (180.0 / math.pi);
  }

  /// Tính độ tương đồng hình học (0.0..1.0) giữa 2 bộ 21 điểm đã chuẩn hóa
  /// kết hợp Cosine Similarity và khoảng cách Euclidean trung bình.
  static double geometrySimilarity(
    List<HandPoint> normalizedA,
    List<HandPoint> normalizedB,
  ) {
    if (normalizedA.length < HandLandmarkIndex.count ||
        normalizedB.length < HandLandmarkIndex.count) {
      return 0.0;
    }

    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    var sumDist = 0.0;

    for (var i = 1; i < HandLandmarkIndex.count; i++) {
      final a = normalizedA[i];
      final b = normalizedB[i];
      dot += a.x * b.x + a.y * b.y;
      normA += a.x * a.x + a.y * a.y;
      normB += b.x * b.x + b.y * b.y;
      sumDist += a.distance2DTo(b);
    }

    final denom = math.sqrt(normA) * math.sqrt(normB);
    final cosine = denom > 1e-6 ? ((dot / denom) + 1.0) / 2.0 : 0.0;
    final meanDist = sumDist / (HandLandmarkIndex.count - 1);
    final distScore = math.exp(-1.35 * meanDist);

    return (cosine * 0.45 + distScore * 0.55).clamp(0.0, 1.0);
  }

  /// Nội suy chuỗi khung hình về đúng [targetLen] frame (mặc định 60 — lấy từ KVSL `skeleton.py`)
  /// để sẵn sàng mở rộng nhận diện/chấm điểm ký hiệu động.
  static List<List<HandPoint>> interpolateSequence(
    List<List<HandPoint>> sequence, {
    int targetLen = 60,
  }) {
    if (sequence.isEmpty || targetLen <= 0) return const [];
    if (sequence.length == 1) {
      return List<List<HandPoint>>.filled(targetLen, sequence.first);
    }
    final lastIdx = sequence.length - 1;
    return List<List<HandPoint>>.generate(targetLen, (i) {
      final idx = ((i * lastIdx) / (targetLen - 1)).round().clamp(0, lastIdx);
      return sequence[idx];
    });
  }
}
