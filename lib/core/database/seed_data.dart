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
    // Chủ đề 1: Nhu cầu thiết yếu (10 ký hiệu)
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
      maKyHieu: 6,
      maChuDe: 1,
      tenKyHieu: 'Chụm tay đưa lên miệng',
      yNghiaMacDinh: 'Tôi đói bụng, tôi cần ăn',
      giaiThichTamLy: 'Động tác mô phỏng việc đưa thức ăn lên miệng mang tính '
          'trực quan cao, dễ nhận biết ngay cả khi không biết ngôn ngữ ký hiệu.',
      urlHinhMinhHoa: 'assets/images/need_food.png',
    ),
    KyHieu(
      maKyHieu: 7,
      maChuDe: 1,
      tenKyHieu: 'Áp tay vào má nghiêng đầu',
      yNghiaMacDinh: 'Tôi buồn ngủ, cần nghỉ ngơi',
      giaiThichTamLy: 'Thể hiện trạng thái mệt mỏi và mong muốn được nằm nghỉ '
          'trong không gian yên tĩnh.',
      urlHinhMinhHoa: 'assets/images/need_rest.png',
    ),
    KyHieu(
      maKyHieu: 8,
      maChuDe: 1,
      tenKyHieu: 'Phẩy tay trước mặt',
      yNghiaMacDinh: 'Tôi cảm thấy nóng, cần mở quạt',
      giaiThichTamLy: 'Biểu thị cảm giác bức bối về nhiệt độ, giúp người xung '
          'quanh điều chỉnh điều hòa hoặc thông gió kịp thời.',
      urlHinhMinhHoa: 'assets/images/feel_hot.png',
    ),
    KyHieu(
      maKyHieu: 9,
      maChuDe: 1,
      tenKyHieu: 'Ôm hai vai thu người',
      yNghiaMacDinh: 'Tôi cảm thấy lạnh, cần thêm chăn áo',
      giaiThichTamLy: 'Phản xạ tự nhiên để giữ ấm cơ thể, đồng thời phát tín '
          'hiệu cần che chắn hoặc sưởi ấm.',
      urlHinhMinhHoa: 'assets/images/feel_cold.png',
    ),
    KyHieu(
      maKyHieu: 10,
      maChuDe: 1,
      tenKyHieu: 'Nâng nhẹ hai lòng bàn tay',
      yNghiaMacDinh: 'Xin giúp tôi ngồi dậy hoặc di chuyển',
      giaiThichTamLy: 'Thể hiện mong muốn thay đổi tư thế một cách nhẹ nhàng, '
          'an toàn và cần sự nâng đỡ.',
      urlHinhMinhHoa: 'assets/images/help_move.png',
    ),
    KyHieu(
      maKyHieu: 11,
      maChuDe: 1,
      tenKyHieu: 'Xoay bàn tay chậm ngang ngực',
      yNghiaMacDinh: 'Tôi chưa hiểu, xin hãy nói chậm lại',
      giaiThichTamLy: 'Giúp giảm áp lực trong giao tiếp, tạo nhịp điệu trò '
          'chuyện thoải mái và tôn trọng người nghe.',
      urlHinhMinhHoa: 'assets/images/slow_down.png',
    ),

    // Chủ đề 2: Y tế & Khẩn cấp (4 ký hiệu)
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
      maKyHieu: 12,
      maChuDe: 2,
      tenKyHieu: 'Chỉ tay và nhăn mặt',
      yNghiaMacDinh: 'Tôi đang bị đau ở vị trí này',
      giaiThichTamLy: 'Kết hợp biểu cảm gương mặt và vị trí chỉ tay giúp người '
          'chăm sóc xác định chính xác vùng bị đau.',
      urlHinhMinhHoa: 'assets/images/in_pain.png',
      mucDoKhanCap: true,
    ),
    KyHieu(
      maKyHieu: 13,
      maChuDe: 2,
      tenKyHieu: 'Đặt tay lên cổ họng',
      yNghiaMacDinh: 'Tôi khó thở, chóng mặt',
      giaiThichTamLy: 'Tín hiệu cảnh báo tình huống hô hấp hoặc tuần hoàn nguy '
          'hiểm, cần ưu tiên kiểm tra y tế ngay lập tức.',
      urlHinhMinhHoa: 'assets/images/cant_breathe.png',
      mucDoKhanCap: true,
    ),
    KyHieu(
      maKyHieu: 14,
      maChuDe: 2,
      tenKyHieu: 'Chụm hai ngón tay đưa về miệng',
      yNghiaMacDinh: 'Tôi cần uống thuốc đúng giờ',
      giaiThichTamLy: 'Nhắc người hỗ trợ lấy thuốc và nước theo đơn điều trị '
          'hằng ngày.',
      urlHinhMinhHoa: 'assets/images/need_medicine.png',
    ),

    // Chủ đề 3: Tâm lý & Ngôn ngữ cơ thể (10 ký hiệu)
    KyHieu(
      maKyHieu: 15,
      maChuDe: 3,
      tenKyHieu: 'Khoanh tay trước ngực',
      yNghiaMacDinh: 'Tôi đang phòng thủ hoặc chưa thoải mái',
      giaiThichTamLy: 'Tạo rào chắn vô hình trước cơ thể khi người nói cảm thấy '
          'e dè, bất an, không đồng tình hoặc đơn giản là đang lạnh.',
      urlHinhMinhHoa: 'assets/images/crossed_arms.png',
    ),
    KyHieu(
      maKyHieu: 16,
      maChuDe: 3,
      tenKyHieu: 'Gật đầu nhẹ',
      yNghiaMacDinh: 'Tôi đồng ý và đang lắng nghe',
      giaiThichTamLy: 'Cử chỉ tích cực khẳng định sự tiếp nhận thông tin, tạo '
          'cảm giác được thấu hiểu và khích lệ người đối diện.',
      urlHinhMinhHoa: 'assets/images/nod_head.png',
    ),
    KyHieu(
      maKyHieu: 17,
      maChuDe: 3,
      tenKyHieu: 'Lắc đầu chậm',
      yNghiaMacDinh: 'Tôi không đồng ý hoặc không muốn',
      giaiThichTamLy: 'Biểu thị sự từ chối hoặc phủ định rõ ràng mà vẫn giữ '
          'thái độ bình tĩnh, ôn hòa.',
      urlHinhMinhHoa: 'assets/images/shake_head.png',
    ),
    KyHieu(
      maKyHieu: 18,
      maChuDe: 3,
      tenKyHieu: 'Nhún vai mở lòng bàn tay',
      yNghiaMacDinh: 'Tôi không biết hoặc chưa chắc chắn',
      giaiThichTamLy: 'Cho thấy sự thiếu thông tin, lưỡng lự hoặc tâm thế vô '
          'can, không che giấu ý đồ.',
      urlHinhMinhHoa: 'assets/images/shrug_shoulders.png',
    ),
    KyHieu(
      maKyHieu: 19,
      maChuDe: 3,
      tenKyHieu: 'Ánh mắt nhìn thẳng',
      yNghiaMacDinh: 'Tôi tự tin, chân thành và tập trung',
      giaiThichTamLy: 'Duy trì giao tiếp bằng mắt ở mức vừa phải thể hiện sự '
          'tôn trọng, trung thực và sẵn sàng kết nối.',
      urlHinhMinhHoa: 'assets/images/eye_contact.png',
    ),
    KyHieu(
      maKyHieu: 20,
      maChuDe: 3,
      tenKyHieu: 'Nụ cười tự nhiên',
      yNghiaMacDinh: 'Tôi cảm thấy vui vẻ và thân thiện',
      giaiThichTamLy: 'Nụ cười làm dịu căng thẳng tâm lý, phát tín hiệu an toàn '
          'và thiện chí trong mọi tình huống xã hội.',
      urlHinhMinhHoa: 'assets/images/warm_smile.png',
    ),
    KyHieu(
      maKyHieu: 21,
      maChuDe: 3,
      tenKyHieu: 'Cúi đầu tránh ánh mắt',
      yNghiaMacDinh: 'Tôi đang lo âu hoặc ngại ngùng',
      giaiThichTamLy: 'Khi căng thẳng hoặc thiếu tự tin, con người thường thu '
          'tầm nhìn xuống thấp để tự bảo vệ cảm xúc.',
      urlHinhMinhHoa: 'assets/images/look_down.png',
    ),
    KyHieu(
      maKyHieu: 22,
      maChuDe: 3,
      tenKyHieu: 'Đặt tay lên ngực trái',
      yNghiaMacDinh: 'Tôi rất biết ơn và chân thành',
      giaiThichTamLy: 'Chạm vào vùng tim biểu trưng cho cảm xúc sâu sắc, sự '
          'trân trọng hoặc trạng thái hồi hộp cần trấn an.',
      urlHinhMinhHoa: 'assets/images/hand_on_chest.png',
    ),
    KyHieu(
      maKyHieu: 23,
      maChuDe: 3,
      tenKyHieu: 'Xoa hai bàn tay vào nhau',
      yNghiaMacDinh: 'Tôi đang hồi hộp hoặc mong đợi',
      giaiThichTamLy: 'Động tác tự xoa dịu giúp giải tỏa năng lượng dư thừa khi '
          'chờ đợi, lo lắng hoặc suy nghĩ tập trung.',
      urlHinhMinhHoa: 'assets/images/rub_hands.png',
    ),
    KyHieu(
      maKyHieu: 24,
      maChuDe: 3,
      tenKyHieu: 'Đưa ngón trỏ lên môi',
      yNghiaMacDinh: 'Xin giữ yên lặng giúp tôi',
      giaiThichTamLy: 'Ra hiệu giảm tiếng ồn xung quanh khi người giao tiếp cần '
          'tập trung, nghỉ ngơi hoặc tránh quá tải âm thanh.',
      urlHinhMinhHoa: 'assets/images/finger_on_lips.png',
    ),

    // Chủ đề 4: Bảng chữ cái ký hiệu (4 ký hiệu)
    KyHieu(
      maKyHieu: 25,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái A',
      yNghiaMacDinh: 'Ký hiệu chữ A',
      giaiThichTamLy: 'Chữ cái nền tảng đầu tiên trong đánh vần ngón tay, dùng '
          'để ghép tên riêng và từ chưa có ký hiệu riêng.',
      urlHinhMinhHoa: 'assets/images/letter_a.png',
    ),
    KyHieu(
      maKyHieu: 26,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái B',
      yNghiaMacDinh: 'Ký hiệu chữ B',
      giaiThichTamLy: 'Hình dáng bốn ngón khép thẳng rõ nét giúp phân biệt nhanh '
          'khi đánh vần từ vựng.',
      urlHinhMinhHoa: 'assets/images/letter_b.png',
    ),
    KyHieu(
      maKyHieu: 27,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái C',
      yNghiaMacDinh: 'Ký hiệu chữ C',
      giaiThichTamLy: 'Bàn tay cong mô phỏng trực tiếp nét chữ C, rất dễ ghi '
          'nhớ cho người mới học.',
      urlHinhMinhHoa: 'assets/images/letter_c.png',
    ),
    KyHieu(
      maKyHieu: 28,
      maChuDe: 4,
      tenKyHieu: 'Chữ cái D',
      yNghiaMacDinh: 'Ký hiệu chữ D',
      giaiThichTamLy: 'Ngón trỏ dựng thẳng kết hợp vòng tròn nhỏ giúp nhận diện '
          'chính xác hình thái chữ D.',
      urlHinhMinhHoa: 'assets/images/letter_d.png',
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
      noiDungHuongDan: 'Chụm năm đầu ngón tay lại với nhau.',
    ),
    BuocThucHien(
      maKyHieu: 6,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đưa nhẹ đầu ngón tay hướng về phía miệng 1 đến 2 lần.',
    ),
    BuocThucHien(
      maKyHieu: 7,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Áp hai lòng bàn tay vào nhau như hình chiếc gối nhỏ.',
    ),
    BuocThucHien(
      maKyHieu: 7,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đặt cạnh má và nghiêng nhẹ đầu sang một bên.',
    ),
    BuocThucHien(
      maKyHieu: 8,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Mở bàn tay đặt cách mặt một khoảng vừa phải.',
    ),
    BuocThucHien(
      maKyHieu: 8,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Phẩy nhẹ cổ tay qua lại như động tác quạt mát.',
    ),
    BuocThucHien(
      maKyHieu: 9,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Đưa hai tay bắt chéo trước ngực, chạm nhẹ vào hai vai.',
    ),
    BuocThucHien(
      maKyHieu: 9,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Hơi thu vai vào trong để thể hiện cảm giác lạnh.',
    ),
    BuocThucHien(
      maKyHieu: 10,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Ngửa cả hai lòng bàn tay hướng lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 10,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Nâng nhẹ hai bàn tay từ dưới lên ngang tầm ngực.',
    ),
    BuocThucHien(
      maKyHieu: 11,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giơ bàn tay mở ngang tầm ngực, lòng bàn tay hướng xuống.',
    ),
    BuocThucHien(
      maKyHieu: 11,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Di chuyển bàn tay từ trên xuống chậm rãi để ra hiệu giảm tốc.',
    ),
    BuocThucHien(
      maKyHieu: 12,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Dùng ngón trỏ chỉ rõ vào vùng cơ thể đang bị đau.',
    ),
    BuocThucHien(
      maKyHieu: 12,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Giữ nguyên tư thế chỉ tay và biểu lộ nét mặt khó chịu.',
    ),
    BuocThucHien(
      maKyHieu: 13,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Mở bàn tay và đặt nhẹ lên vùng cổ họng hoặc ngực trên.',
    ),
    BuocThucHien(
      maKyHieu: 13,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Khép nhẹ ngón tay để báo hiệu cảm giác nghẹn hoặc hụt hơi.',
    ),
    BuocThucHien(
      maKyHieu: 14,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Chụm ngón cái và ngón trỏ như đang cầm một viên thuốc nhỏ.',
    ),
    BuocThucHien(
      maKyHieu: 14,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đưa tay về phía miệng rồi giả lập động tác uống nước.',
    ),
    BuocThucHien(
      maKyHieu: 15,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Gấp hai khuỷu tay đặt chéo trước ngực.',
    ),
    BuocThucHien(
      maKyHieu: 15,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Quan sát thêm nét mặt và khoảng cách để phân biệt lạnh hay phòng thủ.',
    ),
    BuocThucHien(
      maKyHieu: 16,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giữ ánh mắt hướng về người đang nói.',
    ),
    BuocThucHien(
      maKyHieu: 16,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Hạ cằm nhẹ xuống rồi nâng lên chậm rãi 1 đến 2 lần.',
    ),
    BuocThucHien(
      maKyHieu: 17,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giữ đầu thẳng, vai thả lỏng.',
    ),
    BuocThucHien(
      maKyHieu: 17,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Xoay nhẹ đầu sang trái rồi sang phải với nhịp chậm.',
    ),
    BuocThucHien(
      maKyHieu: 18,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Nâng nhẹ cả hai vai lên rồi thả xuống.',
    ),
    BuocThucHien(
      maKyHieu: 18,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đồng thời ngửa hai lòng bàn tay sang hai bên.',
    ),
    BuocThucHien(
      maKyHieu: 19,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Hướng gương mặt thẳng về phía người đối diện.',
    ),
    BuocThucHien(
      maKyHieu: 19,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Duy trì ánh nhìn tự nhiên, tránh nhìn chằm chằm gây căng thẳng.',
    ),
    BuocThucHien(
      maKyHieu: 20,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Thả lỏng cơ mặt, nâng nhẹ khóe miệng hai bên.',
    ),
    BuocThucHien(
      maKyHieu: 20,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Kết hợp ánh mắt ấm áp để tạo thiện cảm khi bắt đầu giao tiếp.',
    ),
    BuocThucHien(
      maKyHieu: 21,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Hơi cúi đầu xuống dưới, ánh mắt nhìn lệch sang một bên.',
    ),
    BuocThucHien(
      maKyHieu: 21,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Khi hỗ trợ người có biểu hiện này, nên hạ giọng và tạo sự an tâm.',
    ),
    BuocThucHien(
      maKyHieu: 22,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Mở bàn tay phải, các ngón khép nhẹ.',
    ),
    BuocThucHien(
      maKyHieu: 22,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đặt lòng bàn tay áp nhẹ lên giữa hoặc bên trái ngực.',
    ),
    BuocThucHien(
      maKyHieu: 23,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Úp hai lòng bàn tay vào nhau trước bụng hoặc ngực.',
    ),
    BuocThucHien(
      maKyHieu: 23,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Xoa nhẹ qua lại khi cảm thấy hồi hộp hoặc đang cân nhắc.',
    ),
    BuocThucHien(
      maKyHieu: 24,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Nắm hờ các ngón tay, chỉ duỗi thẳng ngón trỏ hướng lên.',
    ),
    BuocThucHien(
      maKyHieu: 24,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đặt nhẹ mặt bên ngón trỏ chạm ngang môi.',
    ),
    BuocThucHien(
      maKyHieu: 25,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Gập bốn ngón tay (trỏ, giữa, áp út, út) sát vào lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 25,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Đặt ngón cái áp thẳng dọc bên cạnh ngón trỏ.',
    ),
    BuocThucHien(
      maKyHieu: 26,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Duỗi thẳng và khép sát bốn ngón tay hướng lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 26,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Gập ngón cái ngang vào giữa lòng bàn tay.',
    ),
    BuocThucHien(
      maKyHieu: 27,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Khép nhẹ bốn ngón tay và uốn cong đồng đều.',
    ),
    BuocThucHien(
      maKyHieu: 27,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Uốn cong ngón cái đối diện tạo thành hình chữ C rõ ràng.',
    ),
    BuocThucHien(
      maKyHieu: 28,
      soThuTuBuoc: 1,
      noiDungHuongDan: 'Giơ thẳng ngón trỏ hướng lên trên.',
    ),
    BuocThucHien(
      maKyHieu: 28,
      soThuTuBuoc: 2,
      noiDungHuongDan: 'Chạm đầu ngón cái vào đầu ba ngón còn lại tạo vòng tròn.',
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
    CauHoiQuiz(
      maCauHoi: 3,
      maKyHieu: 2,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Khi giơ hai ngón tay trước camera, app sẽ đọc câu nào?',
      dapAnA: 'Tôi cần uống nước',
      dapAnB: 'Hãy gọi người thân giúp tôi',
      dapAnC: 'Xin chào, cảm ơn',
      dapAnD: 'Khẩn cấp, tôi cần giúp đỡ ngay',
      dapAnDung: 'B',
    ),
    CauHoiQuiz(
      maCauHoi: 4,
      maKyHieu: 3,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Ký hiệu ba ngón tay biểu đạt nhu cầu thiết yếu nào?',
      dapAnA: 'Tôi đói bụng, tôi cần ăn',
      dapAnB: 'Tôi buồn ngủ, cần nghỉ ngơi',
      dapAnC: 'Tôi cần hỗ trợ vệ sinh',
      dapAnD: 'Tôi cần uống thuốc đúng giờ',
      dapAnDung: 'C',
    ),
    CauHoiQuiz(
      maCauHoi: 5,
      maKyHieu: 4,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Bàn tay xòe trong giao tiếp thể hiện thông điệp gì?',
      dapAnA: 'Xin giữ yên lặng giúp tôi',
      dapAnB: 'Tôi không đồng ý hoặc không muốn',
      dapAnC: 'Tôi đang bị đau ở vị trí này',
      dapAnD: 'Xin chào, cảm ơn',
      dapAnDung: 'D',
    ),
    CauHoiQuiz(
      maCauHoi: 6,
      maKyHieu: 6,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Động tác chụm tay đưa lên miệng có nghĩa là gì?',
      dapAnA: 'Tôi đói bụng, tôi cần ăn',
      dapAnB: 'Tôi cảm thấy nóng, cần mở quạt',
      dapAnC: 'Tôi cảm thấy lạnh, cần thêm chăn áo',
      dapAnD: 'Tôi chưa hiểu, xin hãy nói chậm lại',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 7,
      maKyHieu: 13,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ đặt tay lên cổ họng cảnh báo tình huống nào?',
      dapAnA: 'Tôi buồn ngủ, cần nghỉ ngơi',
      dapAnB: 'Tôi khó thở, chóng mặt',
      dapAnC: 'Tôi rất biết ơn và chân thành',
      dapAnD: 'Xin giúp tôi ngồi dậy hoặc di chuyển',
      dapAnDung: 'B',
    ),
    CauHoiQuiz(
      maCauHoi: 8,
      maKyHieu: 15,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Theo tâm lý học hành vi, khoanh tay trước ngực thường cho thấy điều gì?',
      dapAnA: 'Tôi đồng ý và đang lắng nghe',
      dapAnB: 'Tôi cảm thấy vui vẻ và thân thiện',
      dapAnC: 'Tôi đang phòng thủ hoặc chưa thoải mái',
      dapAnD: 'Tôi tự tin, chân thành và tập trung',
      dapAnDung: 'C',
    ),
    CauHoiQuiz(
      maCauHoi: 9,
      maKyHieu: 18,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Cử chỉ nhún vai và mở lòng bàn tay biểu lộ trạng thái nào?',
      dapAnA: 'Khẩn cấp, tôi cần giúp đỡ ngay',
      dapAnB: 'Xin giữ yên lặng giúp tôi',
      dapAnC: 'Tôi đang hồi hộp hoặc mong đợi',
      dapAnD: 'Tôi không biết hoặc chưa chắc chắn',
      dapAnDung: 'D',
    ),
    CauHoiQuiz(
      maCauHoi: 10,
      maKyHieu: 22,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Đặt tay lên ngực trái thường truyền tải thông điệp gì?',
      dapAnA: 'Tôi rất biết ơn và chân thành',
      dapAnB: 'Tôi đang lo âu hoặc ngại ngùng',
      dapAnC: 'Tôi không đồng ý hoặc không muốn',
      dapAnD: 'Tôi cảm thấy nóng, cần mở quạt',
      dapAnDung: 'A',
    ),
    CauHoiQuiz(
      maCauHoi: 11,
      maKyHieu: 27,
      loaiCauHoi: LoaiCauHoi.imageQuiz,
      noiDungCauHoi: 'Bàn tay uốn cong tạo hình vòng cung giống chữ cái nào?',
      dapAnA: 'Ký hiệu chữ A',
      dapAnB: 'Ký hiệu chữ B',
      dapAnC: 'Ký hiệu chữ C',
      dapAnD: 'Ký hiệu chữ D',
      dapAnDung: 'C',
    ),
    CauHoiQuiz(
      maCauHoi: 12,
      maKyHieu: 1,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Tôi cần uống nước',
      dapAnDung: MaNhanDienAI.oneFinger,
    ),
    CauHoiQuiz(
      maCauHoi: 13,
      maKyHieu: 2,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Hãy gọi người thân giúp tôi',
      dapAnDung: MaNhanDienAI.twoFingers,
    ),
    CauHoiQuiz(
      maCauHoi: 14,
      maKyHieu: 3,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Tôi cần hỗ trợ vệ sinh',
      dapAnDung: MaNhanDienAI.threeFingers,
    ),
    CauHoiQuiz(
      maCauHoi: 15,
      maKyHieu: 4,
      loaiCauHoi: LoaiCauHoi.cameraPractice,
      noiDungCauHoi: 'Hãy làm cử chỉ: Xin chào, cảm ơn',
      dapAnDung: MaNhanDienAI.openPalm,
    ),
  ];
}
