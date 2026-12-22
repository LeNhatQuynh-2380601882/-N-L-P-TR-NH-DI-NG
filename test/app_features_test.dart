import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/l10n/app_strings.dart';
import 'package:handspeak_mobile_app/core/providers/app_settings_provider.dart';
import 'package:handspeak_mobile_app/features/auth_custom_gesture/auth_custom_gesture_screen.dart';
import 'package:handspeak_mobile_app/features/dictionary/dictionary_screen.dart';
import 'package:handspeak_mobile_app/main.dart';
import 'package:provider/provider.dart';

void main() {
  group('AppSettingsProvider & AppStrings', () {
    test('chuyển đổi Dark Mode và Đa ngôn ngữ Việt/Anh đúng', () {
      final settings = AppSettingsProvider();
      expect(settings.isDarkMode, isFalse);
      expect(settings.language, AppLanguage.vi);

      settings.toggleTheme();
      expect(settings.isDarkMode, isTrue);
      expect(settings.themeMode, ThemeMode.dark);

      settings.toggleLanguage();
      expect(settings.language, AppLanguage.en);

      const vi = AppStrings(AppLanguage.vi);
      const en = AppStrings(AppLanguage.en);
      expect(vi.navDictionary, 'Từ điển');
      expect(en.navDictionary, 'Dictionary');
    });
  });

  group('Responsive Tablet & 6 màn hình', () {
    testWidgets('MainShell dùng NavigationBar trên điện thoại và NavigationRail trên tablet',
        (tester) async {
      // Màn hình điện thoại (400x800)
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const HandSpeakApp());
      await tester.pump();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Màn hình tablet (1024x768)
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pump();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('DictionaryScreen tìm kiếm và mở màn hình Chi tiết ký hiệu',
        (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppSettingsProvider(),
          child: const MaterialApp(home: DictionaryScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Một ngón tay'), findsOneWidget);
      await tester.tap(find.text('Một ngón tay'));
      await tester.pumpAndSettle();

      expect(find.text('Các bước thực hiện'), findsOneWidget);
      expect(find.text('Nghe phát âm mẫu'), findsOneWidget);
    });

    testWidgets('AuthCustomGestureScreen chuyển sang tiếng Anh và Dark Mode qua Provider',
        (tester) async {
      final settings = AppSettingsProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: settings,
          child: Consumer<AppSettingsProvider>(
            builder: (_, s, _) => MaterialApp(
              themeMode: s.themeMode,
              home: const AuthCustomGestureScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tài khoản & Cài đặt'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Account & Settings'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(settings.isDarkMode, isTrue);
    });
  });
}
