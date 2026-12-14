import 'package:flutter/material.dart';

import '../models/gesture_template.dart';
import '../models/scoring_result.dart';

/// Thanh hiển thị điểm chấm trực tiếp (0-100%), tiến độ giữ ổn định,
/// gợi ý chỉnh từng ngón tay và Top 3 dự đoán (lấy cảm hứng từ KVSL).
class LiveScoreOverlay extends StatelessWidget {
  const LiveScoreOverlay({
    super.key,
    this.targetTemplate,
    this.scoreResult,
    this.holdProgress = 0.0,
    this.topPredictions = const [],
  });

  final GestureTemplate? targetTemplate;
  final TemplateScoreResult? scoreResult;
  final double holdProgress;
  final List<TemplateScoreResult> topPredictions;

  @override
  Widget build(BuildContext context) {
    if (targetTemplate == null && topPredictions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (targetTemplate != null) _buildTemplateHeader(context),
          const Spacer(),
          if (targetTemplate != null)
            _buildHintBanner(context)
          else if (topPredictions.isNotEmpty)
            _buildTopPredictionsBar(context),
        ],
      ),
    );
  }

  Widget _buildTemplateHeader(BuildContext context) {
    final pct = scoreResult?.percentage ?? 0;
    final isPassing = scoreResult?.isPassing ?? false;
    final badgeColor = isPassing
        ? const Color(0xFF16A34A)
        : (pct >= 60 ? const Color(0xFFD97706) : const Color(0xFF1E293B));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPassing ? const Color(0xFF4ADE80) : Colors.white24,
          width: isPassing ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Khuôn mẫu: ${targetTemplate!.tenHienThi}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      targetTemplate!.moTaNgan,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (holdProgress > 0.01) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: holdProgress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF4ADE80),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              holdProgress >= 1.0
                  ? 'Chính xác! Đã chốt điểm'
                  : 'Giữ nguyên tư thế để chốt điểm...',
              style: const TextStyle(
                color: Color(0xFF86EFAC),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHintBanner(BuildContext context) {
    final isPassing = scoreResult?.isPassing ?? false;
    final hint = scoreResult?.primaryHint ??
        'Đưa bàn tay vào khung và khớp theo bóng khuôn mẫu';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isPassing
            ? const Color(0xFF15803D).withValues(alpha: 0.90)
            : Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isPassing ? Icons.check_circle : Icons.tips_and_updates,
            color: isPassing ? Colors.white : const Color(0xFFFACC15),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hint,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPredictionsBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final pred in topPredictions.take(3))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: pred.isPassing
                    ? const Color(0xFF16A34A)
                    : Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${pred.templateId}: ${pred.percentage}%',
                style: const TextStyle(
                  color: Colors.white,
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
