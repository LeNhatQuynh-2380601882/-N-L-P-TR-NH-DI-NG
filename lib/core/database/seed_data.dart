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
      moTa: 'Các chữ cái thể hiện bằng bàn tay (tham khảo bộ KVSL)',
      thuTuHienThi: 4,
    ),
  ];

  static const List<KyHieu> kyHieu = [
    // --- Chủ đề 1: Nhu cầu thiết yếu (5 cốt lõi + 3 mở rộng KVSL) ---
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
    KyHieu(
      maKyHieu: 6,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.fourFingers,
      tenKyHieu: 'Bốn ngón tay',
      yNghiaMacDinh: 'Tôi đói bụng, cần ăn',
      giaiThichTamLy: 'Giơ 4 ngón tay rõ ràng giúp người chăm sóc nhanh chóng '
          'nhận biết nhu cầu ăn uống.',
      urlHinhMinhHoa: 'assets/images/four_fingers.png',
    ),
    KyHieu(
      maKyHieu: 7,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.thumbUp,
      tenKyHieu: 'Ngón cái đồng ý',
      yNghiaMacDinh: 'Đồng ý, tôi ổn',
      giaiThichTamLy: 'Biểu thị sự tích cực, trấn an người đối diện rằng '
          'trạng thái hiện tại ổn định.',
      urlHinhMinhHoa: 'assets/images/thumb_up.png',
    ),
    KyHieu(
      maKyHieu: 8,
      maChuDe: 1,
      maNhanDienAI: MaNhanDienAI.okSign,
      tenKyHieu: 'Ký hiệu OK',
      yNghiaMacDinh: 'Tốt rồi, tôi hiểu',
      giaiThichTamLy: 'Xác nhận đã hiểu thông điệp, tạo cảm giác kết nối và '
          'hợp tác trong giao tiếp.',
      urlHinhMinhHoa: 'assets/images/ok_sign.png',
    ),

    // --- Chủ đề 2: Y tế & Khẩn cấp ---
    KyHieu(
      maKyHieu: 9,
      maChuDe: 2,
      tenKyHieu: 'Ôm ngực khó thở',
      yNghiaMacDinh: 'Tôi bị đau ngực hoặc khó thở',
      giaiThichTamLy: 'Động tác phản xạ trực quan giúp người xung quanh nhận '
          'diện tình huống y tế cần hỗ trợ ngay.',
      urlHinhMinhHoa: 'assets/images/chest_pain.png',
      mucDoKhanCap: true,
    ),
    KyHieu(
      maKyHieu: 10,
      maChuDe: 2,
      tenKyHieu: 'Đặt tay lên trán',
      yNghiaMacDinh: 'Tôi bị đau đầu hoặc chóng mặt',
      giaiThichTamLy: 'Thể hiện sự mệt mỏi vùng đầu, giúp người chăm sóc '
          'kiểm tra huyết áp hoặc cho nghỉ ngơi.',
      urlHinhMinhHoa: 'assets/images/headache.png',
      mucDoKhanCap: true,
    ),
    KyHieu(
      maKyHieu: 11,
      maChuDe: 2,
      tenKyHieu: 'Chỉ vào cổ họng',
      yNghiaMacDinh: 'Tôi bị đau họng hoặc nghẹn',
      giaiThichTamLy: 'Chỉ trực tiếp vị trí khó chịu để rút ngắn thời gian '
          'hỏi đáp khi đang mệt.',
      urlHinhMinhHoa: 'assets/images/sore_throat.png',
    ),
    KyHieu(
      maKyHieu: 12,
      maChuDe: 2,
      tenKyHieu: 'Xoa bụng nhẹ',
      yNghiaMacDinh: 'Tôi bị đau bụng, khó chịu',
      giaiThichTamLy: 'Cử chỉ quen thuộc diễn đạt cảm giác đau hoặc buồn nôn '
          'ở vùng bụng.',
      urlHinhMinhHoa: 'assets/images/stomachache.png',
    ),

    // --- Chủ đề 3: Tâm lý & Ngôn ngữ cơ thể ---
    KyHieu(
      maKyHieu: 13,
      maChuDe: 3,
      tenKyHieu: 'Khoanh tay trước ngực',
      yNghiaMacDinh: 'Tôi đang lạnh hoặc cảm thấy không thoải mái',
      giaiThichTamLy: 'Trong tâm lý học, khoanh tay thường là tư thế phòng '
          'thủ, cần thêm sự lắng nghe và tạo không gian an toàn.',
      urlHinhMinhHoa: 'assets/images/crossed_arms.png',
    ),
    KyHieu(
      maKyHieu: 14,
      maChuDe: 3,
      tenKyHieu: 'Gật đầu chậm',
      yNghiaMacDinh: 'Tôi đang lắng nghe và đồng tình',
      giaiThichTamLy: 'Gật đầu chậm rãi tạo cảm giác tôn trọng, khuyến khích '
          'người đối diện tiếp tục chia sẻ.',
      urlHinhMinhHoa: 'assets/images/nod_head.png',
    ),
    KyHieu(
      maKyHieu: 15,
      maChuDe: 3,
      tenKyHieu: 'Lắc đầu nhẹ',
      yNghiaMacDinh: 'Tôi không đồng ý hoặc chưa hiểu',
      giaiThichTamLy: 'Phản hồi trực tiếp giúp tránh hiểu nhầm và điều chỉnh '
          'cách truyền đạt kịp thời.',
      urlHinhMinhHoa: 'assets/images/shake_head.png',
    ),
    KyHieu(
      maKyHieu: 16,
      maChuDe: 3,
      tenKyHieu: 'Vẫy tay chào',
      yNghiaMacDinh: 'Xin chào / Tạm biệt',
      giaiThichTamLy: 'Ký hiệu chào hỏi phổ biến (nhóm Hành động KVSL), thể '
          'hiện thái độ cởi mở và thân thiện.',
      urlHinhMinhHoa: 'assets/images/wave_hand.png',
    ),
    KyHieu(
      maKyHieu: 17,
      maChuDe: 3,
      tenKyHieu: 'Đặt tay lên tim',
      yNghiaMacDinh: 'Cảm ơn chân thành',
      giaiThichTamLy: 'Thể hiện sự biết ơn sâu sắc và cảm xúc chân thành khi '
          'nhận được sự giúp đỡ.',
      urlHinhMinhHoa: 'assets/images/hand_on_heart.png',
    ),
    KyHieu(
      maKyHieu: 18,
      maChuDe: 3,
      tenKyHieu: 'Xòe hai tay hỏi',
      yNghiaMacDinh: 'Cái này là gì? / Tôi chưa rõ',
      giaiThichTamLy: 'Tương ứng nhóm Câu hỏi trong KVSL ("là gì?"), bày tỏ '
          'mong muốn được giải thích rõ hơn.',
      urlHinhMinhHoa: 'assets/images/ask_what.png',
    ),

    // --- Chủ đề 4: Bảng chữ cái ký hiệu (tham khảo KVSL) ---
    KyHieu(
      maKyHieu: 19,
      maChuDe: 4,
      maNhanDienAI: MaNhanDienAI.letterL,
      tenKyHieu: 'Chữ cái L',
      yNghiaMacDinh: 'Chữ L',
      giaiThichTamLy: 'Hình dáng chữ L bằng ngón cái và ngón trỏ rất dễ phân '
          'biệt bằng thị giác và camera.',
      urlHinhMinhHoa: 'assets/images/letter_l.png',
    ),
    KyHieu(
      maKyHieu: 20,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái A',
      yNghiaMacDinh: 'Chữ A',
      giaiThichTamLy: 'Chữ cái mở đầu bảng chữ cái ký hiệu KVSL, nắm 4 ngón '
          'và đặt ngón cái áp sát bên cạnh.',
      urlHinhMinhHoa: 'assets/images/letter_a.png',
    ),
    KyHieu(
      maKyHieu: 21,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái B',
      yNghiaMacDinh: 'Chữ B',
      giaiThichTamLy: 'Bốn ngón tay khép thẳng dựng đứng, ngón cái gập ngang '
          'lòng bàn tay.',
      urlHinhMinhHoa: 'assets/images/letter_b.png',
    ),
    KyHieu(
      maKyHieu: 22,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái C',
      yNghiaMacDinh: 'Chữ C',
      giaiThichTamLy: 'Các ngón tay uốn cong tạo hình vòng cung chữ C trực '
          'quan, dễ ghi nhớ.',
      urlHinhMinhHoa: 'assets/images/letter_c.png',
    ),
    KyHieu(
      maKyHieu: 23,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái D',
      yNghiaMacDinh: 'Chữ D',
      giaiThichTamLy: 'Ngón trỏ dựng thẳng, ngón cái chạm các ngón còn lại '
          'tạo vòng tròn nhỏ.',
      urlHinhMinhHoa: 'assets/images/letter_d.png',
    ),
    KyHieu(
      maKyHieu: 24,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái O',
      yNghiaMacDinh: 'Chữ O',
      giaiThichTamLy: 'Đầu 5 ngón tay chụm lại tạo hình tròn như chữ O.',
      urlHinhMinhHoa: 'assets/images/letter_o.png',
    ),
    KyHieu(
      maKyHieu: 25,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái V',
      yNghiaMacDinh: 'Chữ V',
      giaiThichTamLy: 'Giơ ngón trỏ và ngón giữa tách chữ V, các ngón còn '
          'lại khép gọn.',
      urlHinhMinhHoa: 'assets/images/letter_v.png',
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
    BuocThucHien(
      maKyHieu: 6,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay vào giữa khung hình, lòng bàn tay hướng về trước.',
    ),
    BuocThucHien(
      maKyHieu: 6,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Duỗi thẳng 4 ngón trỏ, giữa, áp út, út và gập ngón cái vào lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 7,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Nắm gọn bốn ngón tay (trỏ, giữa, áp út, út).',
    ),
    BuocThucHien(
      maKyHieu: 7,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Duỗi thẳng ngón cái hướng lên trên và giữ ổn định 1 giây.',
    ),
    BuocThucHien(
      maKyHieu: 8,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Chạm đầu ngón cái và đầu ngón trỏ tạo thành vòng tròn.',
    ),
    BuocThucHien(
      maKyHieu: 8,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Duỗi thẳng ba ngón giữa, áp út và út lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 9,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đặt lòng bàn tay phải lên giữa ngực.',
    ),
    BuocThucHien(
      maKyHieu: 9,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giữ ánh mắt hướng về người đối diện để báo cần hỗ trợ gấp.',
    ),
    BuocThucHien(
      maKyHieu: 10,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa bàn tay mở nhẹ đặt lên trán hoặc thái dương.',
    ),
    BuocThucHien(
      maKyHieu: 10,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Nhăn nhẹ trán hoặc lắc đầu chậm để báo đang đau đầu.',
    ),
    BuocThucHien(
      maKyHieu: 11,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa đầu ngón trỏ và ngón giữa chạm nhẹ vùng cổ họng.',
    ),
    BuocThucHien(
      maKyHieu: 11,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Gật nhẹ hoặc chỉ vào cốc nước nếu cần uống nước ấm.',
    ),
    BuocThucHien(
      maKyHieu: 12,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đặt một hoặc hai bàn tay lên vùng bụng.',
    ),
    BuocThucHien(
      maKyHieu: 12,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Xoa nhẹ theo vòng tròn để diễn đạt cơn đau bụng.',
    ),
    BuocThucHien(
      maKyHieu: 13,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đan chéo hai cẳng tay trước ngực.',
    ),
    BuocThucHien(
      maKyHieu: 13,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Quan sát biểu cảm khuôn mặt để phân biệt đang lạnh hay khó chịu.',
    ),
    BuocThucHien(
      maKyHieu: 14,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giữ ánh mắt nhìn vào người nói.',
    ),
    BuocThucHien(
      maKyHieu: 14,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Cúi và nâng đầu nhẹ nhàng 1–2 lần theo nhịp chậm.',
    ),
    BuocThucHien(
      maKyHieu: 15,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giữ tư thế thẳng, ánh mắt rõ ràng.',
    ),
    BuocThucHien(
      maKyHieu: 15,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Xoay nhẹ đầu sang trái rồi sang phải 1–2 lần.',
    ),
    BuocThucHien(
      maKyHieu: 16,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giơ bàn tay xòe lên ngang vai, lòng bàn tay hướng ra ngoài.',
    ),
    BuocThucHien(
      maKyHieu: 16,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Lắc nhẹ cổ tay qua lại hai bên kèm nụ cười.',
    ),
    BuocThucHien(
      maKyHieu: 17,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Khép nhẹ năm ngón tay và đặt lên ngực trái.',
    ),
    BuocThucHien(
      maKyHieu: 17,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Cúi đầu nhẹ để bày tỏ sự cảm ơn chân thành.',
    ),
    BuocThucHien(
      maKyHieu: 18,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa hai bàn tay ra trước bụng, lòng bàn tay ngửa lên.',
    ),
    BuocThucHien(
      maKyHieu: 18,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Nhướng nhẹ lông mày để thể hiện câu hỏi.',
    ),
    BuocThucHien(
      maKyHieu: 19,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Gập ba ngón giữa, áp út và út vào lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 19,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Duỗi thẳng ngón trỏ lên trên và ngón cái sang ngang tạo góc vuông chữ L.',
    ),
    BuocThucHien(
      maKyHieu: 20,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Gập bốn ngón trỏ, giữa, áp út, út vào lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 20,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đặt ngón cái duỗi thẳng áp sát bên cạnh ngón trỏ.',
    ),
    BuocThucHien(
      maKyHieu: 21,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Duỗi thẳng và khép sát bốn ngón tay hướng lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 21,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Gập ngón cái nằm ngang trước lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 22,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Khép bốn ngón tay và uốn cong đều về phía trước.',
    ),
    BuocThucHien(
      maKyHieu: 22,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Uốn cong ngón cái đối diện tạo thành hình chữ C.',
    ),
    BuocThucHien(
      maKyHieu: 23,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giơ thẳng ngón trỏ hướng lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 23,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Uốn cong ngón cái chạm vào đầu ngón giữa, áp út và út.',
    ),
    BuocThucHien(
      maKyHieu: 24,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Uốn cong tất cả năm ngón tay về phía trước.',
    ),
    BuocThucHien(
      maKyHieu: 24,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Chạm đầu ngón cái vào đầu bốn ngón còn lại tạo vòng tròn chữ O.',
    ),
    BuocThucHien(
      maKyHieu: 25,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Gập ngón cái, áp út và út vào lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 25,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giơ thẳng và tách rộng ngón trỏ cùng ngón giữa thành chữ V.',
    ),
  ];

  static const List<CauHoiQuiz> cauHoiQuiz = [
    // --- 10 câu trắc nghiệm hình ảnh / nhận diện ký hiệu (IMAGE_QUIZ) ---
    CauHoiQuiz(
      maCauHoi: 1,
      maKyHieu: 1,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ "Một ngón tay" có ý nghĩa mặc định là gì?',
      dapAnA: 'Tôi cần uống nước',
      dapAnB: 'Hãy gọi người thân giúp tôi',
      dapAnC: 'Tôi cần hỗ trợ vệ sinh',
      dapAnD: 'Xin chào, cảm ơn',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 2,
      maKyHieu: 2,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Khi người dùng giơ "Hai ngón tay", họ muốn nhắn điều gì?',
      dapAnA: 'Tôi đói bụng, cần ăn',
      dapAnB: 'Hãy gọi người thân giúp tôi',
      dapAnC: 'Khẩn cấp, tôi cần giúp đỡ ngay',
      dapAnD: 'Tốt rồi, tôi hiểu',
      dapAnDung: 'B',
    ),
    CauHoiQuiz(
      maCauHoi: 3,
      maKyHieu: 3,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ "Ba ngón tay" biểu đạt nhu cầu nào sau đây?',
      dapAnA: 'Tôi cần uống nước',
      dapAnB: 'Xin chào, cảm ơn',
      dapAnC: 'Tôi cần hỗ trợ vệ sinh',
      dapAnD: 'Đồng ý, tôi ổn',
      dapAnDung: 'C',
    ),
    CauHoiQuiz(
      maCauHoi: 4,
      maKyHieu: 4,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Ý nghĩa của cử chỉ "Bàn tay xòe" là gì?',
      dapAnA: 'Khẩn cấp, cần giúp đỡ ngay',
      dapAnB: 'Tôi bị đau đầu',
      dapAnC: 'Tôi không đồng ý',
      dapAnD: 'Xin chào, cảm ơn',
      dapAnDung: 'D',
    ),
    CauHoiQuiz(
      maCauHoi: 5,
      maKyHieu: 5,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ nào kích hoạt báo động khẩn cấp (SOS)?',
      dapAnA: 'Nắm tay (cả 5 ngón co chặt)',
      dapAnB: 'Bàn tay xòe',
      dapAnC: 'Ngón cái đồng ý',
      dapAnD: 'Ký hiệu OK',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 6,
      maKyHieu: 6,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ "Bốn ngón tay" trong bộ mở rộng diễn đạt điều gì?',
      dapAnA: 'Chữ cái L',
      dapAnB: 'Tôi đói bụng, cần ăn',
      dapAnC: 'Tôi bị đau bụng',
      dapAnD: 'Cảm ơn chân thành',
      dapAnDung: 'B',
    ),
    CauHoiQuiz(
      maCauHoi: 7,
      maKyHieu: 7,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Giơ "Ngón cái đồng ý" mang ý nghĩa gì?',
      dapAnA: 'Tôi đang lạnh',
      dapAnB: 'Hãy gọi người thân',
      dapAnC: 'Đồng ý, tôi ổn',
      dapAnD: 'Cái này là gì?',
      dapAnDung: 'C',
    ),
    CauHoiQuiz(
      maCauHoi: 8,
      maKyHieu: 8,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Chạm đầu ngón cái và ngón trỏ tạo vòng tròn ("Ký hiệu OK") có nghĩa là gì?',
      dapAnA: 'Tôi bị khó thở',
      dapAnB: 'Tôi cần hỗ trợ vệ sinh',
      dapAnC: 'Khẩn cấp SOS',
      dapAnD: 'Tốt rồi, tôi hiểu',
      dapAnDung: 'D',
    ),
    CauHoiQuiz(
      maCauHoi: 9,
      maKyHieu: 13,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Trong tâm lý & ngôn ngữ cơ thể, "Khoanh tay trước ngực" thường thể hiện điều gì?',
      dapAnA: 'Đang lạnh hoặc cảm thấy phòng thủ, không thoải mái',
      dapAnB: 'Đồng ý hoàn toàn',
      dapAnC: 'Đang cần uống nước',
      dapAnD: 'Đang chào tạm biệt',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 10,
      maKyHieu: 19,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Duỗi thẳng ngón trỏ lên trên và ngón cái sang ngang tạo thành chữ cái nào?',
      dapAnA: 'Chữ A',
      dapAnB: 'Chữ L',
      dapAnC: 'Chữ O',
      dapAnD: 'Chữ V',
      dapAnDung: 'B',
    ),

    // --- 5 câu thực hành camera (CAMERA_PRACTICE) ---
    CauHoiQuiz(
      maCauHoi: 11,
      maKyHieu: 1,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Tôi cần uống nước',
      dapAnDung: MaNhanDienAI.oneFinger,
    ),
    CauHoiQuiz(
      maCauHoi: 12,
      maKyHieu: 2,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Hãy gọi người thân giúp tôi',
      dapAnDung: MaNhanDienAI.twoFingers,
    ),
    CauHoiQuiz(
      maCauHoi: 13,
      maKyHieu: 4,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Xin chào, cảm ơn',
      dapAnDung: MaNhanDienAI.openPalm,
    ),
    CauHoiQuiz(
      maCauHoi: 14,
      maKyHieu: 5,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Khẩn cấp, tôi cần giúp đỡ ngay',
      dapAnDung: MaNhanDienAI.fist,
    ),
    CauHoiQuiz(
      maCauHoi: 15,
      maKyHieu: 19,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Chữ cái L',
      dapAnDung: MaNhanDienAI.letterL,
    ),
  ];
}
