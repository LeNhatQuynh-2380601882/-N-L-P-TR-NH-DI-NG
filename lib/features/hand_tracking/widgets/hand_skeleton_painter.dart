import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/hand_landmark.dart';
import '../models/scoring_result.dart';

/// Vẽ khung xương 21 điểm bàn tay trực tiếp đè lên camera (lấy cảm hứng từ KVSL
/// và nâng cấp tô màu xanh/vàng/đỏ theo độ chính xác từng ngón tay).
class HandSkeletonPainter extends CustomPainter {
  const HandSkeletonPainter({
    required this.landmarks,
    this.scoreResult,
    this.mirrorX = true,
    this.imageSize,
  });

  /// 21 điểm trong hệ tọa độ chuẩn hóa [0..1] của khung hình camera.
  final List<HandPoint> landmarks;

  /// Nếu có kết quả chấm điểm theo khuôn, tô màu từng ngón theo mức độ chính xác.
  final TemplateScoreResult? scoreResult;

  /// Lật ngang cho camera trước.
  final bool mirrorX;

  /// Kích thước khung hình camera (đã xoay đứng). Video hiển thị kiểu
  /// `BoxFit.cover` nên bị cắt mép; cần kích thước này để khung xương khớp
  /// đúng bàn tay. `null` nghĩa là khung hình trùng với vùng vẽ (mô phỏng).
  final Size? imageSize;

  /// Đổi điểm chuẩn hóa [0..1] của khung hình sang tọa độ vùng vẽ.
  static Offset mapToCanvas(
    HandPoint p,
    Size canvas, {
    Size? imageSize,
    bool mirrorX = false,
  }) {
    final source = imageSize ?? canvas;
    final scale =
        math.max(canvas.width / source.width, canvas.height / source.height);
    final width = source.width * scale;
    final height = source.height * scale;
    return Offset(
      (canvas.width - width) / 2 + (mirrorX ? 1.0 - p.x : p.x) * width,
      (canvas.height - height) / 2 + p.y * height,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.length < HandLandmarkIndex.count) return;

    Offset toOffset(HandPoint p) =>
        mapToCanvas(p, size, imageSize: imageSize, mirrorX: mirrorX);

    // 1. Vẽ các đường nối khung xương
    for (final (startIdx, endIdx) in HandLandmarkIndex.connections) {
      final finger = HandLandmarkIndex.fingerOfConnection(startIdx, endIdx);
      final color = _colorForFinger(finger);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        toOffset(landmarks[startIdx]),
        toOffset(landmarks[endIdx]),
        paint,
      );
    }

    // 2. Vẽ 21 điểm khớp
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < HandLandmarkIndex.count; i++) {
      final pos = toOffset(landmarks[i]);
      final finger = HandLandmarkIndex.fingerOfLandmark(i);
      final isTip = i == 4 || i == 8 || i == 12 || i == 16 || i == 20;
      final radius = isTip ? 6.5 : (i == 0 ? 7.0 : 4.5);

      final fillPaint = Paint()
        ..color = _colorForFinger(finger)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(pos, radius, fillPaint);
      canvas.drawCircle(pos, radius, borderPaint);
    }
  }

  Color _colorForFinger(FingerType? finger) {
    final result = scoreResult;
    if (result == null) {
      // Chế độ Giao tiếp (màu sáng tương phản cao giống KVSL)
      return finger == null ? const Color(0xFF38BDF8) : const Color(0xFFA3E635);
    }
    if (finger == null) {
      return result.isPassing
          ? const Color(0xFF22C55E)
          : const Color(0xFF38BDF8);
    }
    final fb = result.fingerFeedbacks[finger];
    if (fb == null) return const Color(0xFF38BDF8);
    if (fb.isCorrect) return const Color(0xFF22C55E); // Xanh lá: đạt
    if (fb.score >= 0.55) return const Color(0xFFF59E0B); // Vàng: gần đạt
    return const Color(0xFFEF4444); // Đỏ: cần chỉnh
  }

  @override
  bool shouldRepaint(covariant HandSkeletonPainter oldDelegate) {
    return oldDelegate.landmarks != landmarks ||
        oldDelegate.scoreResult != scoreResult ||
        oldDelegate.mirrorX != mirrorX ||
        oldDelegate.imageSize != imageSize;
  }
}
