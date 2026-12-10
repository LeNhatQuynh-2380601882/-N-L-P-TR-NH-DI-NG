import 'package:flutter/material.dart';

import '../hand_tracking/hand_camera_view.dart';
import 'gesture_communication_service.dart';

class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({super.key});

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  final GestureCommunicationService _service = GestureCommunicationService();

  String _cauThoai = 'Hãy làm một cử chỉ trước camera';
  bool _laSOS = false;

  Future<void> _onGestureDetected(String maNhanDienAI) async {
    final ketQua = await _service.handle(maNhanDienAI);
    if (ketQua == null || !mounted) return;
    setState(() {
      _cauThoai = ketQua.cauThoai;
      _laSOS = ketQua.daKichHoatSOS;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final nenChu = _laSOS ? scheme.errorContainer : scheme.primaryContainer;
    final mauChu = _laSOS ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    return Scaffold(
      appBar: AppBar(title: const Text('Giao tiếp')),
      body: Column(
        children: [
          Expanded(child: HandCameraView(onGestureDetected: _onGestureDetected)),
          Semantics(
            liveRegion: true,
            child: Container(
              width: double.infinity,
              color: nenChu,
              padding: const EdgeInsets.all(24),
              child: Text(
                _cauThoai,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: mauChu,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
