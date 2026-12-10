import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/features/hand_tracking/hand_camera_view.dart';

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

    await tester.tap(find.text('FIST'));
    await tester.pump();

    expect(nhanDuoc, 'FIST');
  });
}
