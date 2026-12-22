import 'package:flutter/material.dart';

enum AppLanguage {
  vi('vi', 'Tiếng Việt', 'VI'),
  en('en', 'English', 'EN');

  const AppLanguage(this.code, this.displayName, this.shortLabel);

  final String code;
  final String displayName;
  final String shortLabel;
}

/// Quản lý trạng thái toàn cục bằng Provider:
/// - Chế độ sáng / tối (`ThemeMode`)
/// - Đa ngôn ngữ Việt / Anh (`AppLanguage`)
class AppSettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  AppLanguage _language = AppLanguage.vi;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  AppLanguage get language => _language;
  bool get isEnglish => _language == AppLanguage.en;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }

  void toggleLanguage() {
    _language =
        _language == AppLanguage.vi ? AppLanguage.en : AppLanguage.vi;
    notifyListeners();
  }
}
