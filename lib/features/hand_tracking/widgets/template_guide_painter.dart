import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/gesture_template.dart';
import '../models/hand_landmark.dart';
import '../models/scoring_result.dart';

/// Vẽ "khuôn cố định sẵn" (Ghost Hand Template + khung căn vị trí) đè mờ lên camera
/// để người dùng dễ dàng đưa bàn tay vào đúng tư thế khi luyện tập.
class TemplateGuidePainter extends CustomPainter {
  const TemplateGuidePainter({
    required this.template,
    this.scoreResult,
    this.compact = false,
  });

  final GestureTemplate template;
  final TemplateScoreResult? scoreResult;

  /// Bản thu nhỏ làm hình mẫu: nét mảnh, lấp đầy ô và không vẽ khung căn.
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final lm = template.referenceLandmarks;
    if (lm.length < HandLandmarkIndex.count) return;

    final guideColor = _resolveGuideColor();

    // 1. Vẽ khung căn vị trí đặt tay (4 góc bo tròn)
    final boxWidth = compact
        ? math.min(size.width, size.height * 0.88)
        : math.min(size.width * 0.72, size.height * 0.62);
    final boxHeight = boxWidth * 1.12;
    final boxRect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.50),
      width: boxWidth,
      height: boxHeight,
    );

    if (!compact) {
      _drawCornerFrame(canvas, boxRect, guideColor.withValues(alpha: 0.85));
    }

    // 2. Chiếu 21 điểm khuôn chuẩn hóa vào giữa khung căn
    // Trong khuôn chuẩn: cổ tay ở (0, 0), ngón giữa duỗi tối đa đến y ~ -2.08
    final scale = boxHeight * 0.34;
    final origin = Offset(boxRect.center.dx, boxRect.bottom - boxHeight * 0.16);

    Offset project(HandPoint p) => Offset(
          origin.dx + p.x * scale,
          origin.dy + p.y * scale,
        );

    final bonePaint = Paint()
      ..color = guideColor.withValues(alpha: compact ? 0.75 : 0.42)
      ..strokeWidth = compact ? 2.5 : 9.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final (a, b) in HandLandmarkIndex.connections) {
      canvas.drawLine(project(lm[a]), project(lm[b]), bonePaint);
    }

    final jointPaint = Paint()
      ..color = guideColor.withValues(alpha: 0.68)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < HandLandmarkIndex.count; i++) {
      final isTip = i == 4 || i == 8 || i == 12 || i == 16 || i == 20;
      final radius = isTip ? 6.5 : 4.0;
      canvas.drawCircle(
        project(lm[i]),
        compact ? radius * 0.35 : radius,
        jointPaint,
      );
    }
  }

  Color _resolveGuideColor() {
    final result = scoreResult;
    if (result == null || result.overallScore <= 0.01) {
      return const Color(0xFF38BDF8); // Xanh dương nhạt: chờ đặt tay
    }
    if (result.isPassing) {
      return const Color(0xFF22C55E); // Xanh lá: khớp khuôn!
    }
    if (result.overallScore >= 0.60) {
      return const Color(0xFFF59E0B); // Vàng: gần khớp
    }
    return const Color(0xFFF87171); // Đỏ nhạt: lệch nhiều
  }

  void _drawCornerFrame(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final corner = math.min(rect.width, rect.height) * 0.12;

    // Top-left
    canvas.drawLine(rect.topLeft, rect.topLeft + Offset(corner, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + Offset(0, corner), paint);
    // Top-right
    canvas.drawLine(rect.topRight, rect.topRight + Offset(-corner, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + Offset(0, corner), paint);
    // Bottom-left
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + Offset(corner, 0), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + Offset(0, -corner), paint);
    // Bottom-right
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(-corner, 0),
      paint,
    );
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(0, -corner),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant TemplateGuidePainter oldDelegate) {
    return oldDelegate.compact != compact ||
        oldDelegate.template.maNhanDienAI != template.maNhanDienAI ||
        oldDelegate.scoreResult?.percentage != scoreResult?.percentage ||
        oldDelegate.scoreResult?.isPassing != scoreResult?.isPassing;
  }
}
