import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/seed_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_settings_provider.dart';
import '../../core/session/session.dart';
import '../../core/widgets/responsive_layout.dart';
import '../hand_tracking/data/default_gesture_templates.dart';
import '../tts_emergency/tts_service.dart';

/// Màn hình Tài khoản & Cài đặt:
/// - Chuyển đổi Chế độ tối (Dark Mode) và Đa ngôn ngữ (Việt / Anh) qua Provider.
/// - Điều chỉnh tốc độ đọc TTS và nghe thử.
/// - Xem thông tin người dùng hiện tại & danh sách 9 khuôn cử chỉ AI.
class AuthCustomGestureScreen extends StatefulWidget {
  const AuthCustomGestureScreen({super.key});

  @override
  State<AuthCustomGestureScreen> createState() =>
      _AuthCustomGestureScreenState();
}

class _AuthCustomGestureScreenState extends State<AuthCustomGestureScreen> {
  double _speechRate = Session.instance.currentUser?.tocDoDocTTS ?? 0.5;
  bool _testingVoice = false;

  /// Áp dụng tốc độ đọc cho toàn app và lưu lại cho lần mở sau.
  Future<void> _saveSpeechRate(double rate) async {
    final session = Session.instance;
    session.currentUser = (session.currentUser ?? SeedData.nguoiDung.first)
        .copyWith(tocDoDocTTS: rate);
    try {
      await DatabaseHelper.instance
          .updateSpeechRate(session.currentUserId, rate);
    } catch (e) {
      debugPrint('Lưu tốc độ đọc thất bại: $e');
    }
  }

  Future<void> _testVoice(AppStrings strings) async {
    setState(() => _testingVoice = true);
    try {
      await TtsService.instance.speak(
        strings.t(
          'Xin chào, đây là giọng đọc thử của ứng dụng HandSpeak.',
          'Hello, this is a voice preview from HandSpeak.',
        ),
        speechRate: _speechRate,
        languageCode: strings.t('vi-VN', 'en-US'),
      );
    } catch (e) {
      debugPrint('Thử giọng đọc thất bại: $e');
    } finally {
      if (mounted) setState(() => _testingVoice = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final isTablet = isTabletLayout(context);
    final user = Session.instance.currentUser;

    AppSettingsProvider? settings;
    try {
      settings = context.watch<AppSettingsProvider>();
    } catch (_) {
      settings = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.accountTitle),
        actions: const [QuickSettingsActions()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isTablet ? 860 : double.infinity,
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- Thông tin tài khoản ---
              Text(
                strings.profileSection,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: const Icon(Icons.person),
                  ),
                  title: Text(
                    user?.hoTen ?? strings.t('Khách', 'Guest'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${user?.email ?? 'guest@handspeak.local'} • ${user?.vaiTro ?? 'USER'}',
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Giao diện & Ngôn ngữ ---
              Text(
                strings.appearanceSection,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        settings?.isDarkMode == true
                            ? Icons.dark_mode
                            : Icons.light_mode,
                      ),
                      title: Text(strings.darkModeLabel),
                      value: settings?.isDarkMode ?? false,
                      onChanged: settings == null
                          ? null
                          : (val) => settings!.setThemeMode(
                                val ? ThemeMode.dark : ThemeMode.light,
                              ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.language),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              strings.languageLabel,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          SegmentedButton<AppLanguage>(
                            segments: const [
                              ButtonSegment(
                                value: AppLanguage.vi,
                                label: Text('Tiếng Việt'),
                              ),
                              ButtonSegment(
                                value: AppLanguage.en,
                                label: Text('English'),
                              ),
                            ],
                            selected: {settings?.language ?? AppLanguage.vi},
                            onSelectionChanged: settings == null
                                ? null
                                : (selected) =>
                                    settings!.setLanguage(selected.first),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // --- Tốc độ giọng đọc TTS ---
              Text(
                strings.ttsRateLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.speed),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Slider(
                              value: _speechRate,
                              min: 0.2,
                              max: 1.0,
                              divisions: 8,
                              label: _speechRate.toStringAsFixed(1),
                              onChanged: (v) =>
                                  setState(() => _speechRate = v),
                              onChangeEnd: _saveSpeechRate,
                            ),
                          ),
                          Text(
                            '${_speechRate.toStringAsFixed(1)}x',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              _testingVoice ? null : () => _testVoice(strings),
                          icon: const Icon(Icons.volume_up),
                          label: Text(strings.testVoiceBtn),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- Danh sách 9 khuôn cử chỉ AI ---
              Text(
                strings.t('Khuôn cử chỉ AI sẵn có', 'Built-in AI Templates'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(strings.customGestureNote, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < DefaultGestureTemplates.all.length; i++)
                      ...[
                        ListTile(
                          leading: const Icon(Icons.pan_tool_alt),
                          title: Text(DefaultGestureTemplates.all[i].tenHienThi),
                          subtitle: Text(
                            DefaultGestureTemplates.all[i].moTaNgan,
                          ),
                          trailing: Chip(
                            label: Text(
                              DefaultGestureTemplates.all[i].maNhanDienAI,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        if (i + 1 < DefaultGestureTemplates.all.length)
                          const Divider(height: 1),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
