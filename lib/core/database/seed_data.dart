import '../models/models.dart';

abstract final class SeedData {
  static final List<NguoiDung> nguoiDung = [
    NguoiDung(
      maNguoiDung: 1,
      hoTen: 'Khách',
      email: 'guest@handspeak.local',
      matKhauHash: '',
      ngayTao: DateTime(2026, 12, 10),
    ),
  ];

  static const List<ChuDe> chuDe = [
    ChuDe(
      maChuDe: 1,
      tenChuDe: 'Nhu cầu thiết yếu',
      moTa: 'Các ký hiệu diễn đạt nhu cầu hằng ngày',
      thuTuHienThi: 1,
    ),
    ChuDe(
      maChuDe: 2,
      tenChuDe: 'Y tế & Khẩn cấp',
      moTa: 'Các ký hiệu dùng khi cần trợ giúp gấp',
      thuTuHienThi: 2,
    ),
    ChuDe(
      maChuDe: 3,
      tenChuDe: 'Tâm lý & Ngôn ngữ cơ thể',
      moTa: 'Cử chỉ cơ thể và ý nghĩa trong giao tiếp',
      thuTuHienThi: 3,
    ),
    ChuDe(
      maChuDe: 4,
      tenChuDe: 'Bảng chữ cái ký hiệu',
      moTa: 'Các chữ cái thể hiện bằng bàn tay',
      thuTuHienThi: 4,
    ),
  ];

  static const List<KyHieu> kyHieu = [
    KyHieu(
      maKyHieu: 1,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.oneFinger,
      tenKyHieu: 'Một ngón tay',
      yNghiaMacDinh: 'Tôi cần uống nước',
      giaiThichTamLy: 'Cử chỉ đơn giản, dễ làm, giúp bày tỏ nhu cầu cơ bản '
          'mà không cần nói.',
      urlHinhMinhHoa: 'assets/images/one_finger.png',
    ),
    KyHieu(
      maKyHieu: 2,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.twoFingers,
      tenKyHieu: 'Hai ngón tay',
      yNghiaMacDinh: 'Hãy gọi người thân giúp tôi',
      giaiThichTamLy: 'Cử chỉ gọi sự chú ý của người thân khi cần trò chuyện '
          'hoặc nhờ giúp đỡ.',
      urlHinhMinhHoa: 'assets/images/two_fingers.png',
    ),
    KyHieu(
      maKyHieu: 3,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.threeFingers,
      tenKyHieu: 'Ba ngón tay',
      yNghiaMacDinh: 'Tôi cần hỗ trợ vệ sinh',
      giaiThichTamLy: 'Cử chỉ báo nhu cầu riêng tư, giúp người chăm sóc hiểu '
          'ngay mà không phải hỏi nhiều.',
      urlHinhMinhHoa: 'assets/images/three_fingers.png',
    ),
    KyHieu(
      maKyHieu: 4,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.openPalm,
      tenKyHieu: 'Bàn tay xòe',
      yNghiaMacDinh: 'Xin chào, cảm ơn',
      giaiThichTamLy: 'Bàn tay mở thường được hiểu là thân thiện, cởi mở '
          'trong giao tiếp.',
      urlHinhMinhHoa: 'assets/images/open_palm.png',
    ),
    KyHieu(
      maKyHieu: 5,
      maChuDe: 2,
      maNhanDienAI: MaNhanDienAI.fist,
      tenKyHieu: 'Nắm tay',
      yNghiaMacDinh: 'Khẩn cấp, tôi cần giúp đỡ ngay',
      giaiThichTamLy: 'Cử chỉ nổi bật, khó nhầm với động tác thường ngày nên '
          'được dùng để báo động.',
      urlHinhMinhHoa: 'assets/images/fist.png',
      mucDoKhanCap: true,
    ),
  ];

  static const List<BuocThucHien> buocThucHien = [
    BuocThucHien(
      maKyHieu: 1,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào khung hình, lòng bàn tay hướng về camera.',
    ),
    BuocThucHien(
      maKyHieu: 1,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giơ thẳng ngón trỏ, các ngón còn lại co lại.',
    ),
    BuocThucHien(
      maKyHieu: 2,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào khung hình, lòng bàn tay hướng về camera.',
    ),
    BuocThucHien(
      maKyHieu: 2,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giơ thẳng ngón trỏ và ngón giữa, các ngón còn lại co lại.',
    ),
    BuocThucHien(
      maKyHieu: 3,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào khung hình, lòng bàn tay hướng về camera.',
    ),
    BuocThucHien(
      maKyHieu: 3,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giơ thẳng ngón trỏ, ngón giữa và ngón áp út, '
          'hai ngón còn lại co lại.',
    ),
    BuocThucHien(
      maKyHieu: 4,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào khung hình, lòng bàn tay hướng về camera.',
    ),
    BuocThucHien(
      maKyHieu: 4,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Xòe rộng cả năm ngón tay.',
    ),
    BuocThucHien(
      maKyHieu: 5,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào khung hình, lòng bàn tay hướng về camera.',
    ),
    BuocThucHien(
      maKyHieu: 5,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Nắm chặt cả năm ngón tay lại.',
    ),
  ];

  static const List<CauHoiQuiz> cauHoiQuiz = [
    CauHoiQuiz(
      maCauHoi: 1,
      maKyHieu: 1,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ trong hình có ý nghĩa gì?',
      dapAnA: 'Tôi cần uống nước',
      dapAnB: 'Hãy gọi người thân giúp tôi',
      dapAnC: 'Tôi cần hỗ trợ vệ sinh',
      dapAnD: 'Xin chào, cảm ơn',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 2,
      maKyHieu: 5,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Khẩn cấp, tôi cần giúp đỡ ngay',
      dapAnDung: MaNhanDienAI.fist,
    ),
  ];
}
