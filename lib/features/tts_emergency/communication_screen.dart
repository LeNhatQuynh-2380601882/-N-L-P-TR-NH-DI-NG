import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_settings_provider.dart';
import '../../core/providers/history_provider.dart';
import '../../core/widgets/responsive_layout.dart';
import '../hand_tracking/hand_camera_view.dart';
import 'gesture_communication_service.dart';

class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({super.key, this.service});

  final GestureCommunicationService? service;

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  late final GestureCommunicationService _service =
      widget.service ?? GestureCommunicationService();

  String? _cauThoai;
  bool _laSOS = false;

  /// Cử chỉ đã bật SOS đang chạy, để không kích hoạt lặp khi vẫn giữ tay.
  String? _maKichHoatSOS;
  bool _dangXuLy = false;
  String? _loi;

  String _currentLanguageCode() {
    try {
      final isEn = context.read<AppSettingsProvider>().isEnglish;
      return isEn ? 'en-US' : 'vi-VN';
    } catch (_) {
      return 'vi-VN';
    }
  }

  void _refreshHistoryIfAvailable() {
    try {
      context.read<HistoryProvider>().loadHistory();
    } catch (_) {}
  }

  Future<void> _onGestureDetected(String maNhanDienAI) async {
    // Camera gửi cùng một cử chỉ ở mỗi khung hình: bỏ qua khi lần trước chưa
    // xử lý xong để không đọc và lưu lịch sử trùng.
    if (_dangXuLy) return;
    if (_laSOS && maNhanDienAI == _maKichHoatSOS) return;
    setState(() {
      _dangXuLy = true;
      _loi = null;
    });
    try {
      final ketQua = await _service.handle(
        maNhanDienAI,
        languageCode: _currentLanguageCode(),
      );
      if (!mounted) return;
      if (ketQua != null) {
        setState(() {
          _cauThoai = ketQua.cauThoai;
          // Cử chỉ thường không được tắt cảnh báo: còi chỉ dừng khi bấm nút.
          if (ketQua.daKichHoatSOS) {
            _laSOS = true;
            _maKichHoatSOS = ketQua.maNhanDienAI;
          }
        });
        _refreshHistoryIfAvailable();
      }
    } catch (e) {
      debugPrint('Lỗi xử lý cử chỉ: $e');
      if (!mounted) return;
      setState(() => _loi = AppStrings.read(context).commError);
    } finally {
      if (mounted) {
        setState(() => _dangXuLy = false);
      }
    }
  }

  Future<void> _triggerQuickSos() async {
    setState(() {
      _dangXuLy = true;
      _loi = null;
    });
    try {
      final ketQua = await _service.triggerManualSos(
        languageCode: _currentLanguageCode(),
      );
      if (!mounted) return;
      setState(() {
        _cauThoai = ketQua.cauThoai;
        _laSOS = true;
        _maKichHoatSOS = ketQua.maNhanDienAI;
      });
      _refreshHistoryIfAvailable();
    } catch (e) {
      debugPrint('Lỗi kích hoạt SOS nhanh: $e');
      if (!mounted) return;
      setState(() => _loi = AppStrings.read(context).commError);
    } finally {
      if (mounted) {
        setState(() => _dangXuLy = false);
      }
    }
  }

  Future<void> _stopSos() async {
    await _service.stopSos();
    if (!mounted) return;
    setState(() => _laSOS = false);
  }

  Future<void> _repeatSpeech() async {
    final text = _cauThoai;
    if (text == null || text.isEmpty) return;
    await _service.speakAgain(text, languageCode: _currentLanguageCode());
  }

  @override
  void dispose() {
    _service.stopSos();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final nenChu = _laSOS ? scheme.errorContainer : scheme.primaryContainer;
    final mauChu = _laSOS ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    final isTablet = isTabletLayout(context);

    final cameraWidget = HandCameraView(onGestureDetected: _onGestureDetected);
    final speechPanel = _buildSpeechPanel(
      context,
      strings: strings,
      nenChu: nenChu,
      mauChu: mauChu,
      expanded: isTablet,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.commTitle),
        actions: const [QuickSettingsActions()],
      ),
      body: isTablet
          ? Row(
              children: [
                Expanded(flex: 3, child: cameraWidget),
                Expanded(flex: 2, child: speechPanel),
              ],
            )
          : Column(
              children: [
                Expanded(child: cameraWidget),
                speechPanel,
              ],
            ),
    );
  }

  Widget _buildSpeechPanel(
    BuildContext context, {
    required AppStrings strings,
    required Color nenChu,
    required Color mauChu,
    required bool expanded,
  }) {
    final displayText = _cauThoai ?? strings.commPrompt;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        height: expanded ? double.infinity : null,
        color: nenChu,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
        child: Column(
          mainAxisAlignment:
              expanded ? MainAxisAlignment.center : MainAxisAlignment.start,
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (_laSOS) ...[
              Chip(
                avatar: const Icon(Icons.warning_amber, color: Colors.white),
                label: Text(
                  strings.commSosActive,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: const Color(0xFFDC2626),
              ),
              const SizedBox(height: 10),
            ],
            // Luôn chiếm chỗ để khung video phía trên không bị giật.
            SizedBox(
              width: 120,
              height: 4,
              child: _dangXuLy ? const LinearProgressIndicator() : null,
            ),
            const SizedBox(height: 8),
            Text(
              displayText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: mauChu,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (_loi != null) ...[
              const SizedBox(height: 8),
              Text(
                _loi!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ],
            const SizedBox(height: 14),
            if (_laSOS)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _stopSos,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.notifications_off),
                  label: Text(strings.commStopSosBtn),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cauThoai == null ? null : _repeatSpeech,
                      icon: const Icon(Icons.volume_up),
                      label: Text(strings.commRepeatBtn),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _triggerQuickSos,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.warning_amber),
                      label: Text(strings.commQuickSosBtn),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
