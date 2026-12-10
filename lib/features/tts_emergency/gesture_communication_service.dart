import '../../core/database/database_helper.dart';
import '../../core/models/models.dart';
import '../../core/session/session.dart';
import 'emergency_service.dart';
import 'tts_service.dart';

class GestureOutcome {
  const GestureOutcome({required this.cauThoai, required this.daKichHoatSOS});

  final String cauThoai;
  final bool daKichHoatSOS;
}

class GestureCommunicationService {
  GestureCommunicationService({TtsService? tts, EmergencyService? emergency})
      : _tts = tts ?? TtsService.instance,
        _emergency = emergency ?? EmergencyService.instance;

  static const Duration cooldown = Duration(seconds: 3);

  final TtsService _tts;
  final EmergencyService _emergency;
  DateTime? _lanXuLyCuoi;

  Future<GestureOutcome?> handle(String maNhanDienAI) async {
    final bayGio = DateTime.now();
    final lanCuoi = _lanXuLyCuoi;
    if (lanCuoi != null && bayGio.difference(lanCuoi) < cooldown) return null;

    final db = await DatabaseHelper.instance.database;
    final kyHieuRows = await db.query(
      TenBang.kyHieu,
      where: 'MaNhanDienAI = ?',
      whereArgs: [maNhanDienAI],
      limit: 1,
    );
    if (kyHieuRows.isEmpty) return null;
    final kyHieu = KyHieu.fromMap(kyHieuRows.first);

    final nguoiDung = Session.instance.currentUser;
    final maNguoiDung = Session.instance.currentUserId;
    final cauHinhRows = await db.query(
      TenBang.cauHinhCuChi,
      where: 'MaNguoiDung = ? AND MaKyHieu = ? AND TrangThaiSuDung = 1',
      whereArgs: [maNguoiDung, kyHieu.maKyHieu],
      limit: 1,
    );
    final cauHinh =
        cauHinhRows.isEmpty ? null : CauHinhCuChi.fromMap(cauHinhRows.first);

    final cauTuyChinh = cauHinh?.cauThoaiTuyChinh?.trim();
    final cauThoai = (cauTuyChinh != null && cauTuyChinh.isNotEmpty)
        ? cauTuyChinh
        : kyHieu.yNghiaMacDinh;
    final kichHoatSOS = cauHinh?.batCanhBaoSOS ??
        (kyHieu.mucDoKhanCap || maNhanDienAI == MaNhanDienAI.fist);

    _lanXuLyCuoi = bayGio;

    if (kichHoatSOS) await _emergency.trigger();
    await _tts.speak(cauThoai, speechRate: nguoiDung?.tocDoDocTTS ?? 0.5);

    await db.insert(
      TenBang.lichSuGiaoTiep,
      LichSuGiaoTiep(
        maNguoiDung: maNguoiDung,
        maKyHieu: kyHieu.maKyHieu,
        noiDungDaPhat: cauThoai,
        daKichHoatSOS: kichHoatSOS,
        thoiGianPhat: bayGio,
      ).toMap(),
    );

    return GestureOutcome(cauThoai: cauThoai, daKichHoatSOS: kichHoatSOS);
  }
}
