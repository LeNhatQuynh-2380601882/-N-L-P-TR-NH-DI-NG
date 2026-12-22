import 'package:flutter_test/flutter_test.dart';
import 'package:handspeak_mobile_app/core/database/seed_data.dart';
import 'package:handspeak_mobile_app/core/models/models.dart';

void main() {
  group('Model toMap / fromMap', () {
    test('NguoiDung giữ nguyên dữ liệu', () {
      final goc = SeedData.nguoiDung.first;
      final ban = NguoiDung.fromMap(goc.toMap());
      expect(ban.maNguoiDung, goc.maNguoiDung);
      expect(ban.email, goc.email);
      expect(ban.vaiTro, VaiTro.user);
      expect(ban.ngayTao, goc.ngayTao);
    });

    test('KyHieu giữ nguyên dữ liệu và cờ khẩn cấp', () {
      final goc = SeedData.kyHieu.firstWhere(
        (e) => e.maNhanDienAI == MaNhanDienAI.fist,
      );
      final ban = KyHieu.fromMap(goc.toMap());
      expect(ban.maNhanDienAI, MaNhanDienAI.fist);
      expect(ban.mucDoKhanCap, isTrue);
      expect(ban.yNghiaMacDinh, goc.yNghiaMacDinh);
    });

    test('LichSuGiaoTiep cho phép MaKyHieu rỗng', () {
      final goc = LichSuGiaoTiep(
        maNguoiDung: 1,
        noiDungDaPhat: 'Xin chào',
        thoiGianPhat: DateTime(2026, 12, 10, 9, 30),
      );
      final ban = LichSuGiaoTiep.fromMap(goc.toMap());
      expect(ban.maKyHieu, isNull);
      expect(ban.daKichHoatSOS, isFalse);
      expect(ban.thoiGianPhat, goc.thoiGianPhat);
    });
  });

  group('Dữ liệu mẫu', () {
    test('đủ 25 ký hiệu, 15 câu quiz và 9 mã AI không trùng', () {
      expect(SeedData.kyHieu.length, greaterThanOrEqualTo(25));
      expect(SeedData.cauHoiQuiz.length, greaterThanOrEqualTo(15));

      final maAI = SeedData.kyHieu
          .map((e) => e.maNhanDienAI)
          .whereType<String>()
          .toList();
      expect(maAI.toSet().length, maAI.length);
      expect(maAI.toSet(), MaNhanDienAI.allWithExtended.toSet());
    });

    test('khóa ngoại trong dữ liệu mẫu đều hợp lệ', () {
      final chuDeIds = SeedData.chuDe.map((e) => e.maChuDe).toSet();
      final kyHieuIds = SeedData.kyHieu.map((e) => e.maKyHieu).toSet();
      for (final k in SeedData.kyHieu) {
        expect(chuDeIds, contains(k.maChuDe));
      }
      for (final b in SeedData.buocThucHien) {
        expect(kyHieuIds, contains(b.maKyHieu));
      }
      for (final c in SeedData.cauHoiQuiz) {
        expect(kyHieuIds, contains(c.maKyHieu));
      }
    });
  });
}
