import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../database/seed_data.dart';
import '../models/models.dart';
import '../session/session.dart';

/// Provider quản lý trạng thái Lịch sử giao tiếp & Luyện tập
/// (gồm trạng thái loading, xử lý lỗi và bộ lọc SOS).
class HistoryProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _sosOnly = false;
  String? _errorMessage;
  List<LichSuGiaoTiep> _commLogs = const [];
  List<KetQuaLuyenTap> _practiceLogs = const [];
  Map<int, String> _topicNames = {
    for (final c in SeedData.chuDe)
      if (c.maChuDe != null) c.maChuDe!: c.tenChuDe,
  };

  bool get isLoading => _isLoading;
  bool get sosOnly => _sosOnly;
  String? get errorMessage => _errorMessage;
  List<LichSuGiaoTiep> get commLogs => _commLogs;
  List<KetQuaLuyenTap> get practiceLogs => _practiceLogs;
  Map<int, String> get topicNames => _topicNames;

  Future<void> setSosOnly(bool value) async {
    if (_sosOnly == value) return;
    _sosOnly = value;
    notifyListeners();
    await loadHistory();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final userId = Session.instance.currentUserId;
    final topicMap = <int, String>{..._topicNames};

    try {
      final db = await DatabaseHelper.instance.database;

      final topicRows = await db.query(TenBang.chuDe);
      for (final row in topicRows) {
        final topic = ChuDe.fromMap(row);
        if (topic.maChuDe != null) {
          topicMap[topic.maChuDe!] = topic.tenChuDe;
        }
      }

      final commRows = await db.query(
        TenBang.lichSuGiaoTiep,
        where: _sosOnly
            ? 'MaNguoiDung = ? AND DaKichHoatSOS = 1'
            : 'MaNguoiDung = ?',
        whereArgs: [userId],
        orderBy: 'ThoiGianPhat DESC',
      );
      _commLogs = commRows.map(LichSuGiaoTiep.fromMap).toList();

      final practiceRows = await db.query(
        TenBang.ketQuaLuyenTap,
        where: 'MaNguoiDung = ?',
        whereArgs: [userId],
        orderBy: 'ThoiGianHoanThanh DESC',
      );
      _practiceLogs = practiceRows.map(KetQuaLuyenTap.fromMap).toList();
      _topicNames = topicMap;
    } catch (e) {
      debugPrint('Đọc lịch sử thất bại: $e');
      _commLogs = const [];
      _practiceLogs = const [];
      _errorMessage = 'Không thể tải dữ liệu lịch sử từ SQLite.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
