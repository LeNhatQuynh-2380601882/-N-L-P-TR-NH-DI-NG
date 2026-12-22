import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/providers/history_provider.dart';
import '../../core/widgets/responsive_layout.dart';

/// Màn hình Lịch sử sử dụng Provider (`HistoryProvider`):
/// - Tab 1: Lịch sử giao tiếp (`LICH_SU_GIAO_TIEP`), có lọc chỉ xem SOS.
/// - Tab 2: Lịch sử luyện tập (`KET_QUA_LUYEN_TAP`) từ trắc nghiệm & camera.
/// - Có đầy đủ trạng thái loading, xử lý lỗi kèm nút "Thử lại" và hỗ trợ tablet.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryProvider? _localFallbackProvider;

  HistoryProvider _resolveProvider(BuildContext context, {bool listen = true}) {
    try {
      return listen
          ? context.watch<HistoryProvider>()
          : context.read<HistoryProvider>();
    } catch (_) {
      return _localFallbackProvider ??= HistoryProvider();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _resolveProvider(context, listen: false).loadHistory();
    });
  }

  @override
  void dispose() {
    _localFallbackProvider?.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hh:$min • $dd/$mm/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final provider = _resolveProvider(context);

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(strings.historyTitle),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: strings.retry,
                  onPressed: provider.loadHistory,
                ),
                const QuickSettingsActions(),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(
                    icon: const Icon(Icons.record_voice_over),
                    text: strings.navCommunication,
                  ),
                  Tab(
                    icon: const Icon(Icons.emoji_events),
                    text: strings.navPractice,
                  ),
                ],
              ),
            ),
            body: Column(
              children: [
                if (provider.errorMessage != null)
                  ErrorRetryBanner(
                    message: provider.errorMessage!,
                    onRetry: provider.loadHistory,
                  ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildCommunicationTab(context, provider, strings),
                      _buildPracticeTab(context, provider, strings),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommunicationTab(
    BuildContext context,
    HistoryProvider provider,
    AppStrings strings,
  ) {
    final theme = Theme.of(context);
    final isTablet = isTabletLayout(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              FilterChip(
                label: Text(strings.historyAll),
                selected: !provider.sosOnly,
                onSelected: (_) => provider.setSosOnly(false),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(strings.historySosOnly),
                avatar: const Icon(Icons.warning_amber, size: 18),
                selected: provider.sosOnly,
                onSelected: (_) => provider.setSosOnly(true),
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.commLogs.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          provider.sosOnly
                              ? strings.historyEmptySos
                              : strings.historyEmptyComm,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: provider.loadHistory,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isTablet ? 860 : double.infinity,
                          ),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: provider.commLogs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = provider.commLogs[index];
                              final isSos = item.daKichHoatSOS;
                              return Card(
                                color: isSos
                                    ? theme.colorScheme.errorContainer
                                    : null,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: isSos
                                      ? BorderSide(
                                          color: theme.colorScheme.error,
                                          width: 1.5,
                                        )
                                      : BorderSide.none,
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isSos
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.primaryContainer,
                                    child: Icon(
                                      isSos
                                          ? Icons.warning_amber
                                          : Icons.volume_up,
                                      color: isSos
                                          ? theme.colorScheme.onError
                                          : theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  title: Text(
                                    item.noiDungDaPhat,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      _formatDateTime(item.thoiGianPhat),
                                    ),
                                  ),
                                  trailing: isSos
                                      ? Chip(
                                          label: Text(
                                            strings.sosLabel,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          backgroundColor:
                                              const Color(0xFFDC2626),
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildPracticeTab(
    BuildContext context,
    HistoryProvider provider,
    AppStrings strings,
  ) {
    final theme = Theme.of(context);
    final isTablet = isTabletLayout(context);

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.practiceLogs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            strings.historyEmptyPractice,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadHistory,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isTablet ? 860 : double.infinity,
          ),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.practiceLogs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = provider.practiceLogs[index];
              final percent = item.tongSoCau > 0
                  ? ((item.soCauDung / item.tongSoCau) * 100).round()
                  : 0;
              final topicName =
                  provider.topicNames[item.maChuDe] ?? 'Chủ đề #${item.maChuDe}';
              final passed = percent >= 80;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: passed
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF3C7),
                    child: Icon(
                      passed ? Icons.emoji_events : Icons.school,
                      color: passed
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                    ),
                  ),
                  title: Text(
                    topicName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${item.soCauDung}/${item.tongSoCau} • '
                      '${_formatDateTime(item.thoiGianHoanThanh)}',
                    ),
                  ),
                  trailing: Chip(
                    label: Text(
                      '$percent%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    backgroundColor: passed
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF3C7),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
