import 'package:flutter/material.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'features/auth_custom_gesture/auth_custom_gesture_screen.dart';
import 'features/dictionary/dictionary_screen.dart';
import 'features/quiz_history/history_screen.dart';
import 'features/quiz_history/quiz_screen.dart';
import 'features/tts_emergency/communication_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await DatabaseHelper.instance.seedInitialData();
  } catch (e) {
    debugPrint('Khởi tạo cơ sở dữ liệu thất bại: $e');
  }
  runApp(const HandSpeakApp());
}

class HandSpeakApp extends StatelessWidget {
  const HandSpeakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HandSpeak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<Widget> _screens = [
    CommunicationScreen(),
    DictionaryScreen(),
    QuizScreen(),
    HistoryScreen(),
    AuthCustomGestureScreen(),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.record_voice_over),
            label: 'Giao tiếp',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: 'Từ điển',
          ),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'Luyện tập'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Lịch sử'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
      ),
    );
  }
}
