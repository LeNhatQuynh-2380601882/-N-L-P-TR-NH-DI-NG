import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/hand_camera_view.dart';
import 'package:handspeak_mobile_app/features/quiz_history/history_screen.dart';
import 'package:handspeak_mobile_app/features/quiz_history/quiz_screen.dart';

void main() {
  testWidgets('HandCameraView giả lập cử chỉ gọi đúng callback', (tester) async {
    String? nhanDuoc;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HandCameraView(onGestureDetected: (ma) => nhanDuoc = ma),
        ),
      ),
    );

    // Thanh mô phỏng là một hàng cuộn ngang.
    await tester.ensureVisible(find.text('FIST'));
    await tester.tap(find.text('FIST'));
    await tester.pump();

    expect(nhanDuoc, 'FIST');
  });

  testWidgets('QuizScreen mở trắc nghiệm và chấm điểm câu đầu tiên', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: QuizScreen()));

    expect(find.text('Trắc nghiệm nhận diện ký hiệu'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu trắc nghiệm'));
    await tester.pumpAndSettle();

    expect(find.text('Trắc nghiệm (1/10)'), findsOneWidget);
    await tester.tap(find.text('Tôi cần uống nước'));
    await tester.pump();

    expect(find.text('Đúng: 1'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.text('Chính xác!'), findsOneWidget);
  });

  testWidgets('HistoryScreen hiển thị 2 tab và bộ lọc SOS', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Giao tiếp'), findsOneWidget);
    expect(find.text('Luyện tập'), findsOneWidget);
    expect(find.text('Chỉ xem SOS'), findsOneWidget);
  });
}
