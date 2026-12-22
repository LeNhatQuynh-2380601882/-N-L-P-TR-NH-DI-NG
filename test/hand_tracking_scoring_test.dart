import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/models/enums.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/data/default_gesture_templates.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/models/hand_landmark.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/services/gesture_classifier.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/services/landmark_normalizer.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/services/template_scorer.dart';

List<HandPoint> _transformHand(
  List<HandPoint> points, {
  double offsetX = 0.0,
  double offsetY = 0.0,
  double scale = 1.0,
  bool mirrorX = false,
}) {
  final sign = mirrorX ? -1.0 : 1.0;
  return points
      .map(
        (p) => HandPoint(
          offsetX + p.x * scale * sign,
          offsetY + p.y * scale,
          p.z * scale,
        ),
      )
      .toList();
}

void main() {
  group('LandmarkNormalizer', () {
    test('chuẩn hóa bất biến theo vị trí và khoảng cách camera', () {
      final base = DefaultGestureTemplates.openPalm.referenceLandmarks;
      final shiftedScaled = _transformHand(
        base,
        offsetX: 0.42,
        offsetY: 0.78,
        scale: 0.19,
      );

      final normBase = LandmarkNormalizer.normalize(base);
      final normTransformed = LandmarkNormalizer.normalize(shiftedScaled);

      expect(normTransformed.length, HandLandmarkIndex.count);
      for (var i = 0; i < HandLandmarkIndex.count; i++) {
        expect(normTransformed[i].x, closeTo(normBase[i].x, 1e-5));
        expect(normTransformed[i].y, closeTo(normBase[i].y, 1e-5));
      }
    });

    test('interpolateSequence nội suy đúng 60 khung hình (chuẩn KVSL)', () {
      final hand = DefaultGestureTemplates.oneFinger.referenceLandmarks;
      final shortSeq = List<List<HandPoint>>.generate(18, (_) => hand);
      final interpolated =
          LandmarkNormalizer.interpolateSequence(shortSeq, targetLen: 60);
      expect(interpolated.length, 60);
    });
  });

  group('TemplateScorer', () {
    const scorer = TemplateScorer();

    test('chấm điểm >= 90% cho tất cả khuôn chuẩn kể cả khi dịch, co giãn, lật tay trái/phải', () {
      for (final template in DefaultGestureTemplates.all) {
        final simulatedRight = _transformHand(
          template.referenceLandmarks,
          offsetX: 0.55,
          offsetY: 0.80,
          scale: 0.22,
        );
        final simulatedLeft = _transformHand(
          template.referenceLandmarks,
          offsetX: 0.45,
          offsetY: 0.75,
          scale: 0.16,
          mirrorX: true,
        );

        final resRight = scorer.score(simulatedRight, template);
        final resLeft = scorer.score(simulatedLeft, template);

        expect(
          resRight.isPassing,
          isTrue,
          reason: '${template.maNhanDienAI} (tay phải) chỉ đạt ${resRight.percentage}%',
        );
        expect(resRight.percentage, greaterThanOrEqualTo(90));
        expect(
          resLeft.isPassing,
          isTrue,
          reason: '${template.maNhanDienAI} (tay trái) chỉ đạt ${resLeft.percentage}%',
        );
      }
    });

    test('phát hiện sai cử chỉ và trả gợi ý chỉnh ngón tay tiếng Việt', () {
      final fistHand = _transformHand(
        DefaultGestureTemplates.fist.referenceLandmarks,
        offsetX: 0.5,
        offsetY: 0.8,
        scale: 0.2,
      );

      final result = scorer.score(fistHand, DefaultGestureTemplates.oneFinger);
      expect(result.isPassing, isFalse);
      expect(result.fingerFeedbacks[FingerType.indexFinger]?.isCorrect, isFalse);
      expect(result.primaryHint, contains('ngón trỏ'));
    });

    test('rankTemplates xếp đúng khuôn khớp nhất lên Top 1', () {
      final twoHand = _transformHand(
        DefaultGestureTemplates.twoFingers.referenceLandmarks,
        offsetX: 0.5,
        offsetY: 0.78,
        scale: 0.22,
      );

      final ranked = scorer.rankTemplates(twoHand, topK: 3);
      expect(ranked.length, 3);
      expect(ranked.first.templateId, MaNhanDienAI.twoFingers);
    });
  });

  group('GestureClassifier', () {
    test('chỉ xác nhận cử chỉ sau đủ số khung hình ổn định liên tiếp', () {
      final classifier = GestureClassifier(requiredStableFrames: 4);
      final palmHand = _transformHand(
        DefaultGestureTemplates.openPalm.referenceLandmarks,
        offsetX: 0.5,
        offsetY: 0.8,
        scale: 0.2,
      );

      for (var i = 0; i < 3; i++) {
        final frame = classifier.processFrame(palmHand);
        expect(frame.stableGestureId, isNull);
        expect(frame.stabilityProgress, closeTo((i + 1) / 4, 1e-6));
      }

      final confirmed = classifier.processFrame(palmHand);
      expect(confirmed.stableGestureId, MaNhanDienAI.openPalm);
      expect(confirmed.stabilityProgress, 1.0);
    });
  });
}
