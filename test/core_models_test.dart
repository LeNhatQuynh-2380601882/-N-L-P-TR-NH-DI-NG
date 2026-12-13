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
    test('có từ 25 đến 30 ký hiệu và đủ nhóm chủ đề trọng tâm', () {
      expect(SeedData.kyHieu.length, inInclusiveRange(25, 30));

      final kyHieuIds = SeedData.kyHieu.map((e) => e.maKyHieu).toList();
      expect(kyHieuIds.toSet().length, kyHieuIds.length);

      final nhomNhuCau = SeedData.kyHieu.where((e) => e.maChuDe == 1).length;
      final nhomTamLy = SeedData.kyHieu.where((e) => e.maChuDe == 3).length;
      expect(nhomNhuCau, greaterThanOrEqualTo(5));
      expect(nhomTamLy, greaterThanOrEqualTo(5));
    });

    test('đủ 5 mã nhận diện AI và không trùng', () {
      final maAI =
          SeedData.kyHieu.map((e) => e.maNhanDienAI).whereType<String>().toList();
      expect(maAI.toSet().length, maAI.length);
      expect(maAI.toSet(), MaNhanDienAI.all.toSet());
    });

    test('mỗi ký hiệu đều có ít nhất 2 bước thực hiện theo thứ tự', () {
      for (final kyHieu in SeedData.kyHieu) {
        final buoc = SeedData.buocThucHien
            .where((b) => b.maKyHieu == kyHieu.maKyHieu)
            .toList()
          ..sort((a, b) => a.soThuTuBuoc.compareTo(b.soThuTuBuoc));
        expect(
          buoc.length,
          greaterThanOrEqualTo(2),
          reason: 'Ký hiệu ${kyHieu.maKyHieu} thiếu bước thực hiện',
        );
        for (var i = 0; i < buoc.length; i++) {
          expect(buoc[i].soThuTuBuoc, i + 1);
        }
      }
    });

    test('có đủ 15 câu hỏi quiz hợp lệ', () {
      expect(SeedData.cauHoiQuiz.length, 15);
      final quizIds = SeedData.cauHoiQuiz.map((e) => e.maCauHoi).toSet();
      expect(quizIds.length, 15);

      for (final q in SeedData.cauHoiQuiz) {
        if (q.loaiCauHoi == LoaiCauHoi.imageQuiz) {
          expect(q.dapAnA, isNotNull);
          expect(q.dapAnB, isNotNull);
          expect(q.dapAnC, isNotNull);
          expect(q.dapAnD, isNotNull);
          expect(['A', 'B', 'C', 'D'], contains(q.dapAnDung));
        } else if (q.loaiCauHoi == LoaiCauHoi.cameraPractice) {
          expect(MaNhanDienAI.all, contains(q.dapAnDung));
        } else {
          fail('Loại câu hỏi không hợp lệ: ${q.loaiCauHoi}');
        }
      }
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
