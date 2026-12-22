import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_settings_provider.dart';

/// Ngưỡng màn hình tablet (Material 3 medium breakpoint = 600dp).
const double kTabletBreakpoint = 600;
const double kWideTabletBreakpoint = 900;

bool isTabletLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kTabletBreakpoint;

bool isWideTabletLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideTabletBreakpoint;

/// Nút nhanh trên AppBar để chuyển nhanh Đa ngôn ngữ (VI/EN) & Chế độ tối (Dark Mode).
class QuickSettingsActions extends StatelessWidget {
  const QuickSettingsActions({super.key});

  @override
  Widget build(BuildContext context) {
    AppSettingsProvider? settings;
    try {
      settings = context.watch<AppSettingsProvider>();
    } catch (_) {
      return const SizedBox.shrink();
    }

    final strings = AppStrings(settings.language);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: settings.toggleLanguage,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: Text(
            settings.language.shortLabel,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
        IconButton(
          tooltip: strings.toggleThemeTooltip,
          icon: Icon(
            settings.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          ),
          onPressed: settings.toggleTheme,
        ),
      ],
    );
  }
}

/// Khung hiển thị trạng thái lỗi chuẩn kèm nút "Thử lại".
class ErrorRetryBanner extends StatelessWidget {
  const ErrorRetryBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppStrings.of(context);
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(strings.retry),
          ),
        ],
      ),
    );
  }
}
