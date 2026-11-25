# ten_app — Đồ Án Lập Trình Trên Thiết Bị Di Động (Flutter)

Ứng dụng di động được phát triển bằng **Flutter**.
*(Cập nhật mô tả ngắn gọn về đề tài và các chức năng chính của ứng dụng tại đây sau khi chốt ý tưởng.)*

---

## 1. Bảng Phân Công & Đóng Góp Thành Viên

> Cập nhật thường xuyên sau mỗi Pull Request được merge để đối chiếu khi bảo vệ cuối kỳ. Xem quy trình làm việc chi tiết tại [CONTRIBUTING.md](./CONTRIBUTING.md).

| MSSV | Họ và Tên | Email liên hệ | Công việc đã thực hiện | Pull Requests |
| :--- | :--- | :--- | :--- | :--- |
| 2280601221 | Phạm Mạnh Trí Huy | `trihuy507@gmail.com` | *(Chưa phân công)* | - |
| 2380600411 | Đặng Tấn Đạt | `dangtandat1107@gmail.com` | *(Chưa phân công)* | - |
| 2380601760 | Trương Hồng Phúc | `binacany@gmail.com` | *(Chưa phân công)* | - |
| 2380600781 | Phan Quốc Hùng | `phanquochung0916@gmail.com` | *(Chưa phân công)* | - |
| 2380601882 | Lê Nhật Quỳnh | `lnhat4589@gmail.com` | Khởi tạo repo, cấu hình `.gitignore` & quy trình Git | - |

---

## 2. Công Nghệ Sử Dụng

- **Framework:** Flutter (Dart SDK `^3.14.0`)
- **Quản lý trạng thái / Lưu trữ:** *(Cập nhật khi tích hợp: Provider/Riverpod/Bloc, SQLite/Hive/Firebase...)*

---

## 3. Hướng Dẫn Cài Đặt & Chạy Ứng Dụng

### Yêu cầu môi trường
- Flutter SDK (tương thích Dart `^3.14.0`)
- Android Studio / VS Code kèm Android Emulator hoặc thiết bị thật (đã bật USB Debugging)

### Các bước chạy dự án
1. **Clone repository:**
   ```bash
   git clone <URL_REPOSITORY>
   cd ten_app
   ```
2. **Cài đặt các thư viện phụ thuộc:**
   ```bash
   flutter pub get
   ```
3. **Kiểm tra thiết bị đang kết nối:**
   ```bash
   flutter devices
   ```
4. **Chạy ứng dụng:**
   ```bash
   flutter run
   ```

### Kiểm tra chất lượng mã nguồn (chạy trước khi tạo PR)
```bash
flutter analyze
flutter test
```
