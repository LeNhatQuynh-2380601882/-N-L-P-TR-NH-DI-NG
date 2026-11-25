# ten_app — Đồ Án Lập Trình Trên Thiết Bị Di Động (Flutter)

Ứng dụng di động được phát triển bằng **Flutter**.
*(Cập nhật mô tả ngắn gọn về đề tài và các chức năng chính của ứng dụng tại đây sau khi chốt ý tưởng.)*

---

## 1. Bảng Phân Công & Đóng Góp Thành Viên

> Cập nhật thường xuyên sau mỗi Pull Request được merge để đối chiếu khi bảo vệ cuối kỳ. Xem quy trình làm việc chi tiết tại [CONTRIBUTING.md](./CONTRIBUTING.md).

| MSSV | Họ và Tên | Công việc đã thực hiện | Pull Requests |
| :--- | :--- | :--- | :--- |
| `<MSSV_1>` | `<Họ và Tên 1>` | *(Ví dụ: Thiết kế UI Auth & Home, thiết lập kiến trúc & routing)* | `#1`, `#3` |
| `<MSSV_2>` | `<Họ và Tên 2>` | *(Ví dụ: Xây dựng Model, State Management, CRUD SQLite/Firebase & Test)* | `#2`, `#4` |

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
