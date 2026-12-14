import 'hand_landmark.dart';

/// Quy tắc độ gập (curl) kỳ vọng của một ngón tay trong khuôn chuẩn.
/// Giá trị curl nằm trong [0.0, 1.0]:
/// - 0.0: duỗi thẳng hoàn toàn
/// - 1.0: gập sát vào lòng bàn tay
class FingerCurlRule {
  const FingerCurlRule({
    required this.minCurl,
    required this.maxCurl,
    this.weight = 1.0,
    this.hintIfTooCurled,
    this.hintIfTooExtended,
  });

  final double minCurl;
  final double maxCurl;
  final double weight;
  final String? hintIfTooCurled;
  final String? hintIfTooExtended;

  /// Tạo quy tắc cho ngón cần duỗi thẳng.
  const FingerCurlRule.extended({
    this.maxCurl = 0.32,
    this.weight = 1.0,
    String? hint,
  })  : minCurl = 0.0,
        hintIfTooCurled = hint,
        hintIfTooExtended = null;

  /// Tạo quy tắc cho ngón cần co/gập lại.
  const FingerCurlRule.curled({
    this.minCurl = 0.58,
    this.weight = 1.0,
    String? hint,
  })  : maxCurl = 1.0,
        hintIfTooCurled = null,
        hintIfTooExtended = hint;

  /// Tạo quy tắc cho ngón cong vừa (ví dụ chữ C hoặc OK).
  const FingerCurlRule.curved({
    this.minCurl = 0.25,
    this.maxCurl = 0.72,
    this.weight = 1.0,
    this.hintIfTooCurled,
    this.hintIfTooExtended,
  });
}

/// Quy tắc khoảng cách giữa 2 khớp đã chuẩn hóa (theo độ dài bàn tay 0->9).
class LandmarkDistanceRule {
  const LandmarkDistanceRule({
    required this.landmarkA,
    required this.landmarkB,
    required this.maxDistance,
    this.minDistance = 0.0,
    required this.hint,
  });

  final int landmarkA;
  final int landmarkB;
  final double minDistance;
  final double maxDistance;
  final String hint;
}

/// Khuôn cố định sẵn cho một cử chỉ bàn tay.
class GestureTemplate {
  const GestureTemplate({
    required this.maNhanDienAI,
    required this.tenHienThi,
    required this.moTaNgan,
    required this.referenceLandmarks,
    required this.fingerRules,
    this.distanceRules = const [],
    this.passThreshold = 0.80,
  });

  final String maNhanDienAI;
  final String tenHienThi;
  final String moTaNgan;

  /// 21 điểm chuẩn hóa (cổ tay ở (0, 0), độ dài 0->9 = 1.0, hướng lên trên).
  /// Dùng để vẽ bóng khuôn mẫu (Ghost Overlay) và chấm điểm hình học.
  final List<HandPoint> referenceLandmarks;

  /// Quy tắc độ gập của 5 ngón tay.
  final Map<FingerType, FingerCurlRule> fingerRules;

  /// Ràng buộc khoảng cách đặc biệt (ví dụ chạm đầu ngón cái & ngón trỏ).
  final List<LandmarkDistanceRule> distanceRules;

  /// Ngưỡng đạt chuẩn (mặc định 0.80 = 80%, tương đồng CONFIDENCE_THRESHOLD của KVSL).
  final double passThreshold;
}
