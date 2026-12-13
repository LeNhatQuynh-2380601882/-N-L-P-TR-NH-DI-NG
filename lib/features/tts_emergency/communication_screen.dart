import 'dart:async';

import 'package:flutter/material.dart';

import '../hand_tracking/hand_camera_view.dart';
import 'gesture_communication_service.dart';

class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({
    super.key,
    this.service,
    this.cameraBuilder,
  });

  final GestureCommunicationService? service;
  final Widget Function(GestureDetectedCallback onGestureDetected)?
      cameraBuilder;

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  late final GestureCommunicationService _service =
      widget.service ?? GestureCommunicationService();

  String _cauThoai = 'Hãy làm một cử chỉ trước camera';
  bool _laSOS = false;
  bool _coCauThoai = false;

  Future<void> _onGestureDetected(String maNhanDienAI) async {
    final ketQua = await _service.handle(maNhanDienAI);
    if (ketQua == null || !mounted) return;
    setState(() {
      _cauThoai = ketQua.cauThoai;
      _laSOS = ketQua.daKichHoatSOS;
      _coCauThoai = true;
    });
  }

  Future<void> _tatBaoDongSOS() async {
    await _service.stopEmergency();
    if (!mounted) return;
    setState(() {
      _laSOS = false;
    });
  }

  Future<void> _docLaiCauThoai() async {
    if (!_coCauThoai) return;
    await _service.replay(_cauThoai);
  }

  @override
  void dispose() {
    if (_laSOS || _service.isEmergencyActive) {
      unawaited(_service.stopEmergency());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nenChu = _laSOS ? scheme.errorContainer : scheme.primaryContainer;
    final mauChu = _laSOS ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    final cameraWidget = widget.cameraBuilder?.call(_onGestureDetected) ??
        HandCameraView(onGestureDetected: _onGestureDetected);

    return Scaffold(
      appBar: AppBar(
        title: Text(_laSOS ? 'Giao tiếp - CẢNH BÁO SOS' : 'Giao tiếp'),
        backgroundColor: _laSOS ? scheme.error : null,
        foregroundColor: _laSOS ? scheme.onError : null,
      ),
      body: Column(
        children: [
          Expanded(child: cameraWidget),
          Semantics(
            liveRegion: true,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              color: nenChu,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_laSOS) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: mauChu,
                          size: 30,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'CẢNH BÁO KHẨN CẤP SOS',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: mauChu,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    _cauThoai,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: mauChu,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_laSOS) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _tatBaoDongSOS,
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                      ),
                      icon: const Icon(Icons.notifications_off),
                      label: const Text('Tắt báo động SOS'),
                    ),
                  ] else if (_coCauThoai) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _docLaiCauThoai,
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Đọc lại'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
