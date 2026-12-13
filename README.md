# HandSpeak

Ứng dụng Flutter hỗ trợ giao tiếp bằng ngôn ngữ ký hiệu và cẩm nang ngôn ngữ cơ thể.
Đồ án cuối kỳ môn Lập trình trên thiết bị di động. Hạn nộp: trước ngày **01/01/2027**.

## Hai trụ cột của app

1. **Giao tiếp bằng camera:** nhận diện cử chỉ bàn tay (21 khớp) và đọc thành giọng nói tiếng Việt.
   Ví dụ: 1 ngón = cần uống nước, 2 ngón = gọi người thân, 3 ngón = cần hỗ trợ vệ sinh,
   xòe tay = xin chào/cảm ơn, nắm tay = khẩn cấp SOS (kèm còi và rung).
2. **Từ điển và luyện tập:** tra cứu ký hiệu và ngôn ngữ cơ thể theo chủ đề, trắc nghiệm hình ảnh,
   thực hành làm đúng cử chỉ trước camera.

## Cấu trúc thư mục

```
lib/
├── main.dart                       # Điểm vào, thanh điều hướng 5 tab
├── core/                           # Quỳnh: dùng chung
│   ├── models/                     # 8 Model theo lược đồ CSDL
│   ├── database/                   # DatabaseHelper (SQLite) và dữ liệu mẫu
│   ├── session/                    # Người dùng đang đăng nhập
│   └── theme/                      # Giao diện dễ tiếp cận (chữ to, tương phản cao)
└── features/
    ├── tts_emergency/              # Quỳnh: đọc giọng nói, SOS, màn hình Giao tiếp
    ├── hand_tracking/              # Huy: camera và nhận diện cử chỉ
    ├── auth_custom_gesture/        # Đạt: đăng nhập và tùy chỉnh cử chỉ
    ├── dictionary/                 # Phúc: từ điển ký hiệu
    └── quiz_history/               # Hùng: luyện tập và lịch sử giao tiếp
```

Phân công chi tiết: [PHAN_CONG.md](PHAN_CONG.md). Quy trình Git: [HUONG_DAN_GIT.md](HUONG_DAN_GIT.md) & [CONTRIBUTING.md](CONTRIBUTING.md).

## Bảng phân công & đóng góp thành viên

| MSSV | Họ và Tên | Email liên hệ | Module phụ trách | Nhánh Git |
| :--- | :--- | :--- | :--- | :--- |
| 2380601882 | Lê Nhật Quỳnh | `lnhat4589@gmail.com` | Nền tảng (`core`), TTS & SOS (`tts_emergency`) | `feature/2380601882-core-tts-sos` |
| 2280601221 | Phạm Mạnh Trí Huy | `trihuy507@gmail.com` | Camera & nhận diện cử chỉ (`hand_tracking`) | `feature/2280601221-hand-tracking` |
| 2380600411 | Đặng Tấn Đạt | `dangtandat1107@gmail.com` | Đăng nhập & tùy chỉnh cử chỉ (`auth_custom_gesture`) | `feature/2380600411-auth-custom-gesture` |
| 2380601760 | Trương Hồng Phúc | `binacany@gmail.com` | Từ điển ký hiệu (`dictionary`) | `feature/2380601760-dictionary` |
| 2380600781 | Phan Quốc Hùng | `phanquochung0916@gmail.com` | Luyện tập & lịch sử (`quiz_history`) | `feature/2380600781-quiz-history` |

## Cơ sở dữ liệu (SQLite, 8 bảng)

`NGUOI_DUNG`, `CHU_DE`, `KY_HIEU`, `BUOC_THUC_HIEN`, `CAU_HINH_CU_CHI`, `LICH_SU_GIAO_TIEP`,
`CAU_HOI_QUIZ`, `KET_QUA_LUYEN_TAP`. Tên bảng và tên cột đúng như tài liệu đặc tả.
Mỗi thuộc tính của Model là tên cột viết kiểu camelCase (cột `MaNguoiDung` là `maNguoiDung`).

## Dựng project lần đầu (chỉ Trưởng nhóm làm một lần)

Tên project Dart phải viết thường và gạch dưới, nên dùng `--project-name`:

```
flutter create --project-name handspeak_mobile_app --org com.nhom5 handspeak-mobile-app
cd handspeak-mobile-app
```

1. Giải nén file zip này và chép đè lên thư mục project (`lib/`, `test/`, `assets/`, `.github/`, `.gitignore` và các file `.md`).
2. Cài thư viện cốt lõi:
   ```
   flutter pub add provider sqflite path camera flutter_tts audioplayers vibration permission_handler
   ```
   Thư viện nhận diện bàn tay do Huy chọn sau khi thử nghiệm (xem mục Rủi ro trong PHAN_CONG.md).
3. Mở `pubspec.yaml`, thêm khai báo tài nguyên dưới mục `flutter:` (giữ đúng thụt lề):
   ```yaml
   flutter:
     uses-material-design: true
     assets:
       - assets/images/
       - assets/sounds/
   ```
4. Mở `android/app/src/main/AndroidManifest.xml`, thêm trước thẻ `<application>`:
   ```xml
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-permission android:name="android.permission.VIBRATE" />
   ```
5. Trong `android/app/build.gradle` (hoặc `build.gradle.kts`), đặt `minSdk` thành 24.
6. Chạy `flutter pub get`, `flutter analyze`, `flutter test`.
7. Cắm điện thoại Android và chạy `flutter run`.

App lưu dữ liệu bằng SQLite nên **chỉ chạy trên Android** (không chạy trên Chrome).

## Việc sườn code đã làm sẵn

- 8 Model, tạo bảng và nạp dữ liệu mẫu (**28 ký hiệu** thuộc 4 chủ đề, **56 bước thực hiện**, **15 câu hỏi quiz**, 1 tài khoản Khách).
- Giao diện dễ tiếp cận (nút lớn, chữ lớn) và thanh điều hướng 5 tab.
- Màn hình Giao tiếp nối sẵn: `HandCameraView` gọi `onGestureDetected(maNhanDienAI)`,
  sau đó tra cử chỉ, chọn câu thoại, bật còi (`assets/sounds/sos_alarm.wav`) + rung khi SOS, đọc bằng TTS (`vi-VN`), hiển thị cảnh báo kèm nút tắt SOS / đọc lại và lưu lịch sử. Có cooldown 3 giây.
- `HandCameraView` hiện có nút giả lập cử chỉ để cả nhóm thử luồng khi chưa có camera.
- Các màn hình còn lại là bản "Đang phát triển" để từng người thay thế.
