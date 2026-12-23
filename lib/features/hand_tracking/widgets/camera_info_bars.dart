import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/default_gesture_templates.dart';
import '../models/gesture_template.dart';
import '../models/scoring_result.dart';
import 'template_guide_painter.dart';

/// Thẻ thông tin khuôn mẫu, đặt NGOÀI khung video: hình khuôn thu nhỏ,
/// tên cử chỉ, điểm live và tiến độ giữ tay.
class PracticeInfoBar extends StatelessWidget {
  const PracticeInfoBar({
    super.key,
    required this.template,
    this.scoreResult,
    this.holdProgress = 0.0,
  });

  final GestureTemplate template;
  final TemplateScoreResult? scoreResult;
  final double holdProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = scoreResult?.percentage ?? 0;
    final badgeColor = (scoreResult?.isPassing ?? false)
        ? const Color(0xFF15803D)
        : (pct >= 60 ? const Color(0xFFB45309) : const Color(0xFF1E293B));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 60,
              height: 68,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: CustomPaint(
                painter: TemplateGuidePainter(template: template, compact: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.tenHienThi,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    template.moTaNgan,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              // Rộng cố định: số đổi từ 0% đến 100% không làm chữ bên cạnh
              // xuống dòng khác đi.
              width: 72,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Thanh tiến độ luôn chiếm chỗ để khung video không bị co giãn.
        LinearProgressIndicator(
          value: holdProgress.clamp(0.0, 1.0),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: const Color(0xFF16A34A),
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
      ],
    );
  }
}

/// Thanh trạng thái đặt NGOÀI khung video: gợi ý chỉnh tay (Luyện tập) hoặc
/// Top 3 dự đoán (Giao tiếp), kèm các nút điều khiển camera ở bên phải.
/// Chiều cao cố định để khung video không nhảy khi nội dung đổi liên tục.
class CameraStatusBar extends StatelessWidget {
  const CameraStatusBar({
    super.key,
    required this.isPractice,
    this.scoreResult,
    this.holdProgress = 0.0,
    this.topPredictions = const [],
    this.actions = const [],
  });

  final bool isPractice;
  final TemplateScoreResult? scoreResult;
  final double holdProgress;
  final List<TemplateScoreResult> topPredictions;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final twoLines = MediaQuery.textScalerOf(context).scale(14) * 1.4 * 2;
    return SizedBox(
      height: math.max(56, twoLines + 12),
      child: Row(
        children: [
          Expanded(
            child: !isPractice && topPredictions.isNotEmpty
                ? _buildPredictions(context)
                : _buildHint(context),
          ),
          for (final action in actions) ...[const SizedBox(width: 6), action],
        ],
      ),
    );
  }

  Widget _buildHint(BuildContext context) {
    final isPassing = isPractice && (scoreResult?.isPassing ?? false);
    final String hint;
    if (isPassing) {
      hint = holdProgress >= 1.0
          ? 'Chính xác! Đã chốt điểm'
          : 'Giữ nguyên tư thế để chốt điểm...';
    } else {
      hint = scoreResult?.primaryHint ?? 'Đưa bàn tay vào khung hình camera';
    }

    return Row(
      children: [
        Icon(
          isPassing ? Icons.check_circle : Icons.tips_and_updates,
          color: isPassing ? const Color(0xFF16A34A) : const Color(0xFFD97706),
          size: 22,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPredictions(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final pred in topPredictions.take(3))
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: pred.isPassing
                    ? const Color(0xFF15803D)
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${DefaultGestureTemplates.byId[pred.templateId]?.tenHienThi ?? pred.templateId}'
                ' ${pred.percentage}%',
                style: TextStyle(
                  color: pred.isPassing ? Colors.white : scheme.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
