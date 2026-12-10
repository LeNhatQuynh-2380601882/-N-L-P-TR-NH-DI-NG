import 'package:flutter/material.dart';

class AuthCustomGestureScreen extends StatelessWidget {
  const AuthCustomGestureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản & Cử chỉ')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Đang phát triển',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Đăng nhập, đăng ký, tùy chỉnh cử chỉ (Đặng Tấn Đạt)'),
          ],
        ),
      ),
    );
  }
}
