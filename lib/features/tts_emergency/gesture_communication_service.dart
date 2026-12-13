import 'package:flutter/foundation.dart';

import '../../core/database/database_helper.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import 'emergency_service.dart';
import 'tts_service.dart';

class GestureOutcome {
  const GestureOutcome({
    required this.cauThoai,
    required this.daKichHoatSOS,
    this.tenKyHieu,
  });

  final String cauThoai;
  final bool daKichHoatSOS;
  final String? tenKyHieu;
}

/// Giao diện truy vấn dữ liệu cử chỉ và lưu lịch sử giao tiếp.
abstract interface class GestureCommunicationStore {
  Future<KyHieu?> findKyHieuByAiCode(String maNhanDienAI);
  Future<CauHinhCuChi?> findCauHinh(int maNguoiDung, int maKyHieu);
  Future<void> saveHistory(LichSuGiaoTiep item);
}

class _SqliteGestureCommunicationStore implements GestureCommunicationStore {
  @override
  Future<KyHieu?> findKyHieuByAiCode(String maNhanDienAI) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      TenBang.kyHieu,
      where: 'MaNhanDienAI = ?',
      whereArgs: [maNhanDienAI],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return KyHieu.fromMap(rows.first);
  }

  @override
  Future<CauHinhCuChi?> findCauHinh(int maNguoiDung, int maKyHieu) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      TenBang.cauHinhCuChi,
      where: 'MaNguoiDung = ? AND MaKyHieu = ?',
      whereArgs: [maNguoiDung, maKyHieu],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CauHinhCuChi.fromMap(rows.first);
  }

  @override
  Future<void> saveHistory(LichSuGiaoTiep item) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert(TenBang.lichSuGiaoTiep, item.toMap());
  }
}

/// Điều phối xử lý cử chỉ: cooldown 3 giây, tra cấu hình/ký hiệu, đọc TTS,
/// kích hoạt SOS khi cần và lưu lịch sử giao tiếp.
class GestureCommunicationService {
  GestureCommunicationService({
    TtsService? tts,
    EmergencyService? emergency,
    GestureCommunicationStore? store,
    int Function()? currentUserId,
    double Function()? speechRate,
    DateTime Function()? now,
  })  : _tts = tts ?? TtsService.instance,
        _emergency = emergency ?? EmergencyService.instance,
        _store = store ?? _SqliteGestureCommunicationStore(),
        _currentUserId = currentUserId ?? (() => Session.instance.currentUserId),
        _speechRate = speechRate ??
            (() =>
                Session.instance.currentUser?.tocDoDocTTS ??
                TtsService.defaultSpeechRate),
        _now = now ?? DateTime.now;

  static const Duration cooldown = Duration(seconds: 3);

  final TtsService _tts;
  final EmergencyService _emergency;
  final GestureCommunicationStore _store;
  final int Function() _currentUserId;
  final double Function() _speechRate;
  final DateTime Function() _now;

  DateTime? _lanXuLyCuoi;
  bool _dangXuLy = false;

  bool get isEmergencyActive => _emergency.isActive;

  Future<GestureOutcome?> handle(String maNhanDienAI) async {
    if (_dangXuLy) return null;

    final bayGio = _now();
    final lanCuoi = _lanXuLyCuoi;
    if (lanCuoi != null && bayGio.difference(lanCuoi) < cooldown) return null;

    _dangXuLy = true;
    try {
      final kyHieu = await _store.findKyHieuByAiCode(maNhanDienAI);
      if (kyHieu == null || kyHieu.maKyHieu == null) return null;

      final maNguoiDung = _currentUserId();
      final cauHinh = await _store.findCauHinh(maNguoiDung, kyHieu.maKyHieu!);
      if (cauHinh != null && !cauHinh.trangThaiSuDung) return null;

      final cauTuyChinh = cauHinh?.cauThoaiTuyChinh?.trim();
      final cauThoai = (cauTuyChinh != null && cauTuyChinh.isNotEmpty)
          ? cauTuyChinh
          : kyHieu.yNghiaMacDinh;
      final kichHoatSOS = cauHinh?.batCanhBaoSOS ??
          (kyHieu.mucDoKhanCap || maNhanDienAI == MaNhanDienAI.fist);

      _lanXuLyCuoi = bayGio;

      if (kichHoatSOS) {
        await _emergency.trigger();
      }
      await _tts.speak(cauThoai, speechRate: _speechRate());

      await _store.saveHistory(
        LichSuGiaoTiep(
          maNguoiDung: maNguoiDung,
          maKyHieu: kyHieu.maKyHieu,
          noiDungDaPhat: cauThoai,
          daKichHoatSOS: kichHoatSOS,
          thoiGianPhat: bayGio,
        ),
      );

      return GestureOutcome(
        cauThoai: cauThoai,
        daKichHoatSOS: kichHoatSOS,
        tenKyHieu: kyHieu.tenKyHieu,
      );
    } finally {
      _dangXuLy = false;
    }
  }

  /// Tắt còi báo động, dừng rung SOS và ngắt giọng đọc hiện tại.
  Future<void> stopEmergency() async {
    await _emergency.stop();
    await _tts.stop();
  }

  /// Đọc lại câu thoại gần nhất theo tốc độ của người dùng.
  Future<void> replay(String text) async {
    await _tts.speak(text, speechRate: _speechRate());
  }

  @visibleForTesting
  void resetCooldown() {
    _lanXuLyCuoi = null;
  }
}
