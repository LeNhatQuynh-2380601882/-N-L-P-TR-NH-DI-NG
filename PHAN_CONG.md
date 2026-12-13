# HandSpeak: mô tả và phân công công việc

Đồ án cuối kỳ môn Lập trình trên thiết bị di động. Nhóm 5 thành viên. **Hạn nộp: trước 01/01/2027.**

## 1. App làm gì

HandSpeak giúp người khiếm thính hoặc khuyết tật vận động giao tiếp bằng cử chỉ tay:

1. **Giao tiếp bằng camera:** nhận diện cử chỉ bàn tay trước camera và đọc thành giọng nói tiếng Việt, kèm chữ to trên màn hình.
   Cử chỉ nắm tay là báo động SOS (đọc khẩn cấp, bật còi, rung máy).
2. **Dạy cử chỉ, từ điển và kiểm tra chấm điểm qua 2 cách:**
   - Tra cứu ký hiệu và ngôn ngữ cơ thể theo chủ đề kèm giải thích tâm lý và hướng dẫn từng bước.
   - **Cách 1 — Chấm điểm thủ công (trắc nghiệm hình ảnh):** xem hình ký hiệu và chọn đáp án đúng (A, B, C, D).
   - **Cách 2 — Chấm điểm bằng camera nhận diện:** thực hành làm đúng cử chỉ trước camera để AI nhận diện và chấm đúng/sai tự động.

Cử chỉ mặc định: 1 ngón = cần uống nước, 2 ngón = gọi người thân, 3 ngón = cần hỗ trợ vệ sinh, xòe tay = xin chào/cảm ơn, nắm tay = khẩn cấp.
Người dùng có thể đổi câu thoại của từng cử chỉ.

## 2. Bảng phân công

| Thành viên | MSSV | Vai trò | Thư mục được sửa | Nhánh Git |
|---|---|---|---|---|
| Lê Nhật Quỳnh | 2380601882 | Trưởng nhóm: nền tảng, TTS và SOS, review PR | `lib/core/`, `lib/main.dart`, `lib/features/tts_emergency/` | `feature/2380601882-core-tts-sos` |
| Phạm Mạnh Trí Huy | 2280601221 | Camera và nhận diện cử chỉ AI | `lib/features/hand_tracking/` | `feature/2280601221-hand-tracking` |
| Đặng Tấn Đạt | 2380600411 | Đăng nhập và tùy chỉnh cử chỉ | `lib/features/auth_custom_gesture/` | `feature/2380600411-auth-custom-gesture` |
| Trương Hồng Phúc | 2380601760 | Từ điển ký hiệu | `lib/features/dictionary/` | `feature/2380601760-dictionary` |
| Phan Quốc Hùng | 2380600781 | Luyện tập và lịch sử giao tiếp | `lib/features/quiz_history/` | `feature/2380600781-quiz-history` |

Quy tắc: **chỉ sửa trong thư mục của mình.** Cần đổi `lib/core/` hoặc `lib/main.dart` thì nhắn Quỳnh.

## 3. Lịch làm việc

Ngày 1 là 10/12/2026.

| Giai đoạn | Thời gian | Ai làm | Nội dung |
|---|---|---|---|
| 1. Khởi tạo | 10/12 đến 12/12 | Quỳnh | Tạo repo, dựng project từ sườn code, đẩy lên `main`, mời thành viên, mở rộng dữ liệu mẫu |
| | 10/12 đến 12/12 | Cả nhóm | Cài môi trường, clone repo, chạy được app trên điện thoại. Huy thử nghiệm chọn thư viện nhận diện bàn tay |
| 2. Làm song song | 13/12 đến 21/12 | Cả 5 người | Mỗi người làm module của mình (chi tiết mục 4) |
| 3. Tích hợp | 22/12 đến 27/12 | Cả nhóm | Ghép, kiểm thử trên điện thoại thật, xuất APK, quay video demo, hoàn thiện báo cáo |
| Dự phòng | 28/12 đến 31/12 | Cả nhóm | Sửa lỗi, nộp bài. Nên nộp sớm, không dồn đến 31/12 |

Các mốc kiểm tra:
- **12/12 (Đã hoàn thành):** sườn code, dữ liệu mẫu (28 ký hiệu, 15 câu hỏi) và phần TTS/SOS đã đẩy lên `main`; mọi người `git clone` / `git pull` về chạy app.
- **16/12:** Huy demo camera vẽ khung xương tay và gọi được callback với ít nhất 3 cử chỉ. Nếu chưa được, báo nhóm ngay để đổi hướng.
- **18/12:** mỗi người mở Pull Request đầu tiên (bản chạy được dù chưa hoàn chỉnh).
- **21/12:** tất cả PR của giai đoạn 2 đã merge.

## 4. Việc của từng người

### Lê Nhật Quỳnh: nền tảng, TTS và SOS

Giai đoạn 1:
- [x] Khởi tạo repo GitHub (`https://github.com/LeNhatQuynh-2380601882/-N-L-P-TR-NH-DI-NG.git`), đẩy khung dự án lên `main` *(lưu ý kiểm tra lại Settings GitHub: đã mời đủ 4 thành viên và bật bảo vệ nhánh `main` theo `HUONG_DAN_GIT.md`)*.
- [x] Dựng project HandSpeak theo `README.md`, cấu hình quyền Android (`CAMERA`, `VIBRATE`, `minSdk = 24`) và các thư viện cốt lõi.
- [x] Mở rộng dữ liệu mẫu trong `lib/core/database/seed_data.dart` lên **28 ký hiệu** (gồm 4 chủ đề: *Nhu cầu thiết yếu*, *Y tế & Khẩn cấp*, *Tâm lý & Ngôn ngữ cơ thể*, *Bảng chữ cái ký hiệu*, kèm 56 bước thực hiện) và **15 câu hỏi quiz** (10 câu `IMAGE_QUIZ` + 5 câu `CAMERA_PRACTICE`).

Giai đoạn 2:
- [x] `TtsService`: đọc tiếng Việt (`vi-VN`), giới hạn và áp dụng tốc độ đọc (`speechRate`) theo từng người.
- [x] `EmergencyService`: thêm còi báo động bằng `audioplayers` (`assets/sounds/sos_alarm.wav`) kết hợp rung `vibration` và hàm tắt báo động `stop()`.
- [x] `GestureCommunicationService`: nối `HandCameraView`, tra `CAU_HINH_CU_CHI` rồi `KY_HIEU`, đọc TTS, kích hoạt SOS nếu cần, lưu `LICH_SU_GIAO_TIEP`, cooldown 3 giây.
- [x] `CommunicationScreen`: hiện chữ lớn câu vừa nhận diện, đổi màu nổi bật khi SOS, có nút tắt báo động SOS và nút đọc lại.
- [ ] Review và merge PR của các bạn.

Giai đoạn 3: tích hợp, xuất `app-release.apk`, ghép báo cáo.

**Xong khi:** làm cử chỉ trước camera thì điện thoại đọc đúng câu, không đọc lặp liên tục, nắm tay thì có còi và rung.

### Phạm Mạnh Trí Huy: camera và nhận diện cử chỉ (`hand_tracking`)

Đây là phần khó nhất và nhiều người phụ thuộc vào, nên cần chốt hướng sớm.

- [ ] **Ngày 10 đến 12/12:** thử nghiệm và chốt thư viện nhận diện bàn tay (xem mục Rủi ro).
- [ ] Widget `HandCameraView` giữ nguyên chữ ký: nhận `onGestureDetected(String maNhanDienAI)`.
- [ ] Xin quyền camera bằng `permission_handler`, xử lý khi bị từ chối.
- [ ] Hiển thị camera, vẽ khung xương 21 điểm bàn tay thật mượt.
- [ ] Tính góc gập các ngón (`Curl`) và khoảng cách đầu ngón để phân loại **6 đến 8 cử chỉ** rõ nét.
- [ ] Chỉ gọi callback khi nhãn ổn định qua vài khung hình liên tiếp, để tránh nhận nhầm.
- [ ] Giải phóng camera khi rời màn hình.
- [ ] Cử chỉ mới ngoài 5 mã sẵn có: báo Quỳnh để thêm mã vào `enums.dart` và dữ liệu mẫu.

**Xong khi:** các mã `ONE_FINGER`, `TWO_FINGERS`, `THREE_FINGERS`, `OPEN_PALM`, `FIST` nhận đúng trong điều kiện ánh sáng phòng học.
Phần giả lập cử chỉ trong `HandCameraView` (các nút `FIST`, `OPEN_PALM`...) xóa khi đã có camera thật, và cập nhật `test/widget_test.dart` cho phù hợp.

### Đặng Tấn Đạt: đăng nhập và tùy chỉnh cử chỉ (`auth_custom_gesture`)

- [ ] Đăng ký, đăng nhập bằng SQLite (bảng `NGUOI_DUNG`). Mật khẩu phải băm trước khi lưu (ví dụ SHA-256 có salt, dùng gói `crypto`).
- [ ] Ba vai trò: `USER`, `CAREGIVER`, `ADMIN`.
- [ ] Sau khi đăng nhập, gán `Session.instance.currentUser`. Tài khoản Khách (mã 1, mật khẩu rỗng) không được dùng để đăng nhập.
- [ ] Chỉnh tốc độ giọng đọc (`TocDoDocTTS`) và lưu lại.
- [ ] Màn hình Cấu hình cử chỉ: liệt kê các ký hiệu có `MaNhanDienAI`, cho sửa `CauThoaiTuyChinh`, bật/tắt `BatCanhBaoSOS` và `TrangThaiSuDung`, lưu vào `CAU_HINH_CU_CHI`.
  Bảng này có ràng buộc mỗi người chỉ một dòng cho mỗi ký hiệu, nên dùng cập nhật nếu đã có, thêm mới nếu chưa.

**Xong khi:** đổi câu thoại của `TWO_FINGERS` thành "Tôi đang đau đầu" thì lần làm cử chỉ sau, điện thoại đọc câu mới.

### Trương Hồng Phúc: từ điển ký hiệu (`dictionary`)

- [ ] Danh sách chủ đề (`CHU_DE`) theo `ThuTuHienThi`, bấm vào xem các ký hiệu trong chủ đề.
- [ ] Tìm kiếm theo tên ký hiệu và lọc theo chủ đề.
- [ ] Màn hình Chi tiết ký hiệu: hình minh họa, câu thoại mặc định, `GiaiThichTamLy`, danh sách `BUOC_THUC_HIEN` theo `SoThuTuBuoc`, nút nghe phát âm mẫu (dùng `TtsService.instance.speak`).
- [ ] Hình minh họa nằm trong `assets/images/`, phải xử lý khi thiếu ảnh (dùng `errorBuilder`).
- [ ] Đánh dấu rõ ký hiệu khẩn cấp (`MucDoKhanCap`).

Đề xuất: Phúc có ít phụ thuộc vào người khác nhất, nên có thể nhận thêm việc soạn nội dung và chụp ảnh minh họa cho các ký hiệu còn thiếu.

**Xong khi:** tìm được ký hiệu, mở chi tiết thấy đủ hình, giải thích, các bước và nghe được câu mẫu.

### Phan Quốc Hùng: luyện tập và lịch sử giao tiếp (`quiz_history`)

- [ ] **Cách 1 — Kiểm tra thủ công (`IMAGE_QUIZ`):** lấy câu hỏi từ `CAU_HOI_QUIZ`, hiển thị hình minh họa của ký hiệu (`UrlHinhMinhHoa`) và 4 đáp án A, B, C, D để người học chọn đáp án đúng và chấm điểm.
- [ ] **Cách 2 — Kiểm tra qua camera (`CAMERA_PRACTICE`):** lấy câu hỏi yêu cầu từ `CAU_HOI_QUIZ`, dùng `HandCameraView`, hệ thống tự chấm đúng khi nhãn trả về trùng `MaNhanDienAI` trong `DapAnDung`.
  Trong lúc Huy chưa xong, dùng các nút giả lập của `HandCameraView` để làm trước.
- [ ] Lưu kết quả chấm điểm vào `KET_QUA_LUYEN_TAP` (`TongSoCau`, `SoCauDung`, `MaChuDe`, `ThoiGianHoanThanh`) sau mỗi phiên luyện tập.
- [ ] Màn hình Lịch sử giao tiếp: đọc `LICH_SU_GIAO_TIEP`, mới nhất lên đầu, hiện nội dung, giờ, đánh dấu SOS, có lọc chỉ xem SOS.

**Xong khi:** làm xong một phiên luyện tập thì điểm được lưu, và các câu vừa phát ở màn hình Giao tiếp xuất hiện trong Lịch sử.

## 5. Quy ước chung giữa các module

1. **Truy cập dữ liệu:** `final db = await DatabaseHelper.instance.database;` và dùng `TenBang.*`.
   Câu truy vấn viết trong thư mục module của mình. Không sửa `lib/core/`.
2. **Người dùng hiện tại:** `Session.instance.currentUserId` (mặc định là tài khoản Khách, mã 1).
3. **Camera:** chữ ký `HandCameraView(onGestureDetected: (String maNhanDienAI) {...})` không đổi. Màn hình Giao tiếp và màn hình Thực hành camera cùng dùng widget này.
4. **Đọc giọng nói:** `TtsService.instance.speak(text, speechRate: ...)`.
5. **Tên bảng, tên cột, tên thuộc tính Model** phải khớp lược đồ CSDL trong README.md. Muốn thêm cột hay bảng thì báo Quỳnh.
6. **Dễ tiếp cận:** nút lớn, chữ rõ, tương phản cao, chữ hiển thị song song với giọng đọc. Dùng `Theme.of(context)`, không tự đặt cỡ chữ nhỏ.
7. **Quyền và lỗi:** mọi chỗ dùng camera phải xin quyền và có thông báo khi bị từ chối hay có lỗi.
8. Code theo `flutter_lints`, chạy `flutter analyze` trước khi mở PR.

## 6. Rủi ro cần để ý

- **Thư viện nhận diện 21 khớp bàn tay.** `google_mlkit_pose_detection` là nhận diện dáng người, theo hiểu biết của mình không cho đủ 21 điểm bàn tay, Huy cần kiểm chứng. Hai ứng viên tìm thấy trên pub.dev (thông tin ghi nhận từ trang thư viện, kiểm tra lại phiên bản mới nhất khi dùng):
  - [`hand_landmarker`](https://pub.dev/packages/hand_landmarker) 3.1.0: chỉ Android, 21 điểm, dùng trực tiếp với luồng ảnh của `camera`, đã kèm sẵn mô hình, giấy phép MIT. Ít người dùng (khoảng 800 lượt tải).
  - [`hand_detection`](https://pub.dev/packages/hand_detection) 4.3.1: nhiều nền tảng, 21 điểm, có hàm cho ảnh từ `camera`, phụ thuộc `opencv_dart`, nhà phát hành đã xác minh.
  Nên thử cả hai trong 3 ngày đầu rồi chọn. Nếu cả hai đều không ổn, phương án dự phòng là chỉ nhận diện trên một số ít cử chỉ.
- **Giọng đọc tiếng Việt** phụ thuộc điện thoại có cài giọng `vi-VN` (Google Text-to-speech). Cả nhóm thử sớm trên máy thật.
- **Phần Thực hành camera của Hùng** phụ thuộc `HandCameraView` của Huy, nên Hùng làm trắc nghiệm và lịch sử trước.
- **Chức năng Quản trị (ADMIN)** có trong đặc tả vai trò nhưng chưa có module nào phụ trách. Coi là ngoài phạm vi, trừ khi nhóm quyết định thêm.
- **Quy ước cử chỉ** (1 ngón là cần uống nước...) là quy ước riêng của app, không phải ngôn ngữ ký hiệu chính thức. Nên ghi rõ điều này trong báo cáo và phần thuyết trình.
- **SQLite chỉ chạy trên Android**, không chạy được trên Chrome.

## 7. Đề xuất chia phần báo cáo và demo

| Phần | Người |
|---|---|
| Kiến trúc, cơ sở dữ liệu, xuất APK | Quỳnh |
| Nhận diện cử chỉ AI | Huy |
| Đăng nhập, cấu hình cử chỉ | Đạt |
| Từ điển, nội dung ký hiệu, slide | Phúc |
| Luyện tập, lịch sử, quay video demo | Hùng |
