import 'package:flutter/material.dart';

import '../../core/models/models.dart';

typedef GestureDetectedCallback = void Function(String maNhanDienAI);

class HandCameraView extends StatelessWidget {
  const HandCameraView({super.key, required this.onGestureDetected});

  final GestureDetectedCallback onGestureDetected;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Đang phát triển',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Camera nhận diện bàn tay (Phạm Mạnh Trí Huy)'),
            const SizedBox(height: 24),
            const Text('Giả lập cử chỉ để thử khi chưa có camera:'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final ma in MaNhanDienAI.all)
                  OutlinedButton(
                    onPressed: () => onGestureDetected(ma),
                    child: Text(ma),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
