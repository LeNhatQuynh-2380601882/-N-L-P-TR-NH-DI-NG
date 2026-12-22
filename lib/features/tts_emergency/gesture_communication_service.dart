import 'package:flutter/foundation.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/seed_data.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import 'emergency_service.dart';
import 'tts_service.dart';

typedef KyHieuLookup = Future<KyHieu?> Function(String maNhanDienAI);
typedef CauHinhLookup = Future<CauHinhCuChi?> Function(
  int maNguoiDung,
  int maKyHieu,
);
typedef LichSuSaver = Future<void> Function(LichSuGiaoTiep record);

class GestureOutcome {
  const GestureOutcome({
    required this.cauThoai,
    required this.daKichHoatSOS,
    this.maNhanDienAI,
    this.thoiGian,
  });

  final String cauThoai;
  final bool daKichHoatSOS;
  final String? maNhanDienAI;
  final DateTime? thoiGian;
}

/// Điều phối luồng giao tiếp bằng cử chỉ:
/// 1. Kiểm tra cooldown 3 giây chống đọc lặp liên tục.
/// 2. Tra cứu `KY_HIEU` & `CAU_HINH_CU_CHI` (bỏ qua nếu `TrangThaiSuDung = 0`).
/// 3. Kích hoạt còi + rung nếu là SOS, đọc câu thoại bằng TTS và lưu `LICH_SU_GIAO_TIEP`.
class GestureCommunicationService {
  GestureCommunicationService({
    TtsService? tts,
    EmergencyService? emergency,
    KyHieuLookup? lookupSign,
    CauHinhLookup? lookupConfig,
    LichSuSaver? saveHistory,
    DateTime Function()? clock,
  })  : _tts = tts ?? TtsService.instance,
        _emergency = emergency ?? EmergencyService.instance,
        _lookupSign = lookupSign,
        _lookupConfig = lookupConfig,
        _saveHistory = saveHistory,
        _clock = clock ?? DateTime.now;

  static const Duration cooldown = Duration(seconds: 3);

  final TtsService _tts;
  final EmergencyService _emergency;
  final KyHieuLookup? _lookupSign;
  final CauHinhLookup? _lookupConfig;
  final LichSuSaver? _saveHistory;
  final DateTime Function() _clock;

  DateTime? _lanXuLyCuoi;

  void resetCooldown() {
    _lanXuLyCuoi = null;
  }

  Future<GestureOutcome?> handle(
    String maNhanDienAI, {
    String languageCode = 'vi-VN',
  }) async {
    final bayGio = _clock();
    final lanCuoi = _lanXuLyCuoi;
    if (lanCuoi != null && bayGio.difference(lanCuoi) < cooldown) return null;

    final kyHieu = await _findKyHieu(maNhanDienAI);
    if (kyHieu == null) return null;

    final nguoiDung = Session.instance.currentUser;
    final maNguoiDung = Session.instance.currentUserId;

    CauHinhCuChi? cauHinh;
    if (kyHieu.maKyHieu != null) {
      cauHinh = await _findCauHinh(maNguoiDung, kyHieu.maKyHieu!);
    }

    // Nếu người dùng đã chủ động tắt cử chỉ này (TrangThaiSuDung = 0) thì bỏ qua.
    if (cauHinh != null && !cauHinh.trangThaiSuDung) {
      return null;
    }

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
    await _tts.speak(
      cauThoai,
      speechRate: nguoiDung?.tocDoDocTTS ?? 0.5,
      languageCode: languageCode,
    );

    await _persistHistory(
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
      maNhanDienAI: maNhanDienAI,
      thoiGian: bayGio,
    );
  }

  /// Kích hoạt SOS khẩn cấp thủ công (bỏ qua cooldown).
  Future<GestureOutcome> triggerManualSos({
    String languageCode = 'vi-VN',
  }) async {
    final bayGio = _clock();
    final kyHieu = await _findKyHieu(MaNhanDienAI.fist);
    final nguoiDung = Session.instance.currentUser;
    final maNguoiDung = Session.instance.currentUserId;
    final cauThoai = kyHieu?.yNghiaMacDinh ?? 'Khẩn cấp, tôi cần giúp đỡ ngay';

    _lanXuLyCuoi = bayGio;
    await _emergency.trigger();
    await _tts.speak(
      cauThoai,
      speechRate: nguoiDung?.tocDoDocTTS ?? 0.5,
      languageCode: languageCode,
    );

    await _persistHistory(
      LichSuGiaoTiep(
        maNguoiDung: maNguoiDung,
        maKyHieu: kyHieu?.maKyHieu,
        noiDungDaPhat: cauThoai,
        daKichHoatSOS: true,
        thoiGianPhat: bayGio,
      ),
    );

    return GestureOutcome(
      cauThoai: cauThoai,
      daKichHoatSOS: true,
      maNhanDienAI: MaNhanDienAI.fist,
      thoiGian: bayGio,
    );
  }

  /// Đọc lại câu thoại gần nhất bằng TTS.
  Future<void> speakAgain(
    String text, {
    String languageCode = 'vi-VN',
  }) async {
    final speechRate = Session.instance.currentUser?.tocDoDocTTS ?? 0.5;
    await _tts.speak(
      text,
      speechRate: speechRate,
      languageCode: languageCode,
    );
  }

  /// Tắt còi báo động, dừng rung và dừng giọng đọc.
  Future<void> stopSos() async {
    await _emergency.stop();
    await _tts.stop();
  }

  Future<KyHieu?> _findKyHieu(String maNhanDienAI) async {
    if (_lookupSign != null) return _lookupSign(maNhanDienAI);

    try {
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query(
        TenBang.kyHieu,
        where: 'MaNhanDienAI = ?',
        whereArgs: [maNhanDienAI],
        limit: 1,
      );
      if (rows.isNotEmpty) return KyHieu.fromMap(rows.first);
    } catch (e) {
      debugPrint('Tra cứu KY_HIEU từ SQLite thất bại, dùng SeedData: $e');
    }

    for (final item in SeedData.kyHieu) {
      if (item.maNhanDienAI == maNhanDienAI) return item;
    }
    return null;
  }

  Future<CauHinhCuChi?> _findCauHinh(int maNguoiDung, int maKyHieu) async {
    if (_lookupConfig != null) return _lookupConfig(maNguoiDung, maKyHieu);

    try {
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query(
        TenBang.cauHinhCuChi,
        where: 'MaNguoiDung = ? AND MaKyHieu = ?',
        whereArgs: [maNguoiDung, maKyHieu],
        limit: 1,
      );
      if (rows.isNotEmpty) return CauHinhCuChi.fromMap(rows.first);
    } catch (e) {
      debugPrint('Tra cứu CAU_HINH_CU_CHI thất bại: $e');
    }
    return null;
  }

  Future<void> _persistHistory(LichSuGiaoTiep record) async {
    if (_saveHistory != null) {
      await _saveHistory(record);
      return;
    }

    try {
      final db = await DatabaseHelper.instance.database;
      await db.insert(TenBang.lichSuGiaoTiep, record.toMap());
    } catch (e) {
      debugPrint('Lưu LICH_SU_GIAO_TIEP thất bại: $e');
    }
  }
}
