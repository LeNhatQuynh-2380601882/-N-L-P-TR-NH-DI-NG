import 'dart:math' as math;

/// Một điểm khớp bàn tay 3D theo chuẩn 21 điểm của MediaPipe (giống KVSL).
class HandPoint {
  const HandPoint(this.x, this.y, [this.z = 0.0]);

  final double x;
  final double y;
  final double z;

  HandPoint operator -(HandPoint other) =>
      HandPoint(x - other.x, y - other.y, z - other.z);

  HandPoint operator +(HandPoint other) =>
      HandPoint(x + other.x, y + other.y, z + other.z);

  HandPoint scale(double factor) =>
      HandPoint(x * factor, y * factor, z * factor);

  double get length2D => math.sqrt(x * x + y * y);

  double get length3D => math.sqrt(x * x + y * y + z * z);

  double distance2DTo(HandPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  double distance3DTo(HandPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    final dz = z - other.z;
    return math.sqrt(dx * dx + dy * dy + dz * dz);
  }

  double dot2D(HandPoint other) => x * other.x + y * other.y;

  double dot3D(HandPoint other) => x * other.x + y * other.y + z * other.z;
}

/// 5 ngón tay theo chuẩn MediaPipe Hand Landmarker.
enum FingerType {
  thumb('Ngón cái'),
  indexFinger('Ngón trỏ'),
  middle('Ngón giữa'),
  ring('Ngón áp út'),
  pinky('Ngón út');

  const FingerType(this.tenTiengViet);

  final String tenTiengViet;
}

/// Chỉ số 21 điểm khớp bàn tay MediaPipe.
abstract final class HandLandmarkIndex {
  static const int count = 21;

  static const int wrist = 0;

  static const int thumbCmc = 1;
  static const int thumbMcp = 2;
  static const int thumbIp = 3;
  static const int thumbTip = 4;

  static const int indexMcp = 5;
  static const int indexPip = 6;
  static const int indexDip = 7;
  static const int indexTip = 8;

  static const int middleMcp = 9;
  static const int middlePip = 10;
  static const int middleDip = 11;
  static const int middleTip = 12;

  static const int ringMcp = 13;
  static const int ringPip = 14;
  static const int ringDip = 15;
  static const int ringTip = 16;

  static const int pinkyMcp = 17;
  static const int pinkyPip = 18;
  static const int pinkyDip = 19;
  static const int pinkyTip = 20;

  static const Map<FingerType, List<int>> fingerJoints = {
    FingerType.thumb: [thumbCmc, thumbMcp, thumbIp, thumbTip],
    FingerType.indexFinger: [indexMcp, indexPip, indexDip, indexTip],
    FingerType.middle: [middleMcp, middlePip, middleDip, middleTip],
    FingerType.ring: [ringMcp, ringPip, ringDip, ringTip],
    FingerType.pinky: [pinkyMcp, pinkyPip, pinkyDip, pinkyTip],
  };

  /// Các cặp cạnh nối chuẩn MediaPipe HAND_CONNECTIONS (giống KVSL).
  static const List<(int, int)> connections = [
    // Lòng bàn tay
    (wrist, thumbCmc),
    (wrist, indexMcp),
    (wrist, pinkyMcp),
    (indexMcp, middleMcp),
    (middleMcp, ringMcp),
    (ringMcp, pinkyMcp),
    // Ngón cái
    (thumbCmc, thumbMcp),
    (thumbMcp, thumbIp),
    (thumbIp, thumbTip),
    // Ngón trỏ
    (indexMcp, indexPip),
    (indexPip, indexDip),
    (indexDip, indexTip),
    // Ngón giữa
    (middleMcp, middlePip),
    (middlePip, middleDip),
    (middleDip, middleTip),
    // Ngón áp út
    (ringMcp, ringPip),
    (ringPip, ringDip),
    (ringDip, ringTip),
    // Ngón út
    (pinkyMcp, pinkyPip),
    (pinkyPip, pinkyDip),
    (pinkyDip, pinkyTip),
  ];

  /// Xác định một điểm khớp thuộc ngón nào (null nếu thuộc cổ tay).
  static FingerType? fingerOfLandmark(int index) {
    if (index >= 1 && index <= 4) return FingerType.thumb;
    if (index >= 5 && index <= 8) return FingerType.indexFinger;
    if (index >= 9 && index <= 12) return FingerType.middle;
    if (index >= 13 && index <= 16) return FingerType.ring;
    if (index >= 17 && index <= 20) return FingerType.pinky;
    return null;
  }

  /// Xác định cạnh nối thuộc ngón nào (null nếu là cạnh lòng bàn tay).
  static FingerType? fingerOfConnection(int start, int end) {
    final fStart = fingerOfLandmark(start);
    final fEnd = fingerOfLandmark(end);
    if (fStart != null && fStart == fEnd) return fStart;
    return null;
  }
}
