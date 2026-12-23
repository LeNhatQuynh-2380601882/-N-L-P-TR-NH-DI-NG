import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/database/database_helper.dart';
import 'core/l10n/app_strings.dart';
import 'core/providers/app_settings_provider.dart';
import 'core/providers/history_provider.dart';
import 'core/session/session.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/responsive_layout.dart';
import 'features/auth_custom_gesture/auth_custom_gesture_screen.dart';
import 'features/dictionary/dictionary_screen.dart';
import 'features/quiz_history/history_screen.dart';
import 'features/quiz_history/quiz_screen.dart';
import 'features/tts_emergency/communication_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await DatabaseHelper.instance.seedInitialData();
    Session.instance.currentUser =
        await DatabaseHelper.instance.findUser(Session.guestUserId);
  } catch (e) {
    debugPrint('Khởi tạo cơ sở dữ liệu thất bại: $e');
  }
  runApp(const HandSpeakApp());
}

class HandSpeakApp extends StatelessWidget {
  const HandSpeakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: Consumer<AppSettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'HandSpeak',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            home: const MainShell(),
          );
        },
      ),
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
    final strings = AppStrings.of(context);
    final isTablet = isTabletLayout(context);
    final isWideTablet = isWideTabletLayout(context);

    final destinations = [
      (icon: Icons.record_voice_over, label: strings.navCommunication),
      (icon: Icons.menu_book, label: strings.navDictionary),
      (icon: Icons.quiz, label: strings.navPractice),
      (icon: Icons.history, label: strings.navHistory),
      (icon: Icons.person, label: strings.navAccount),
    ];

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              extended: isWideTablet,
              labelType: isWideTablet
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: _screens[_index]),
          ],
        ),
      );
    }

    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          for (final d in destinations)
            NavigationDestination(icon: Icon(d.icon), label: d.label),
        ],
      ),
    );
  }
}
