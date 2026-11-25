# Quy Trình Và Ràng Buộc Thực Hiện Dự Án Trên Git/GitHub
*(Áp dụng cho Đồ án Lập trình trên thiết bị di động – Flutter)*

Tài liệu này mô tả chi tiết quy trình, các bước kỹ thuật và những ràng buộc bắt buộc dành cho sinh viên khi thực hiện đồ án trên kho lưu trữ mã nguồn Git/GitHub. Mục đích nhằm chuẩn hóa quy trình phát triển ứng dụng di động, minh bạch tiến độ làm việc và giúp giảng viên đánh giá chính xác mức độ đóng góp của từng cá nhân.

---

## 1. Thiết Lập Định Danh Cá Nhân (Bắt Buộc)

Mỗi thành viên bắt buộc cấu hình thông tin cá nhân trên Git tại máy cục bộ khớp với danh sách lớp. Hệ thống sẽ từ chối ghi nhận điểm đối với các tài khoản ẩn danh, tài khoản ảo hoặc thông tin không rõ ràng.

- **Cú pháp cấu hình:**
  ```bash
  git config --global user.name "MSSV_HoVaTen"
  git config --global user.email "email_sinh_vien@domain"
  ```
- **Kiểm tra lại trước khi commit:**
  ```bash
  git config user.name
  git config user.email
  ```
- **Ràng buộc nghiêm ngặt:**
  - Tuyệt đối không sử dụng máy hoặc tài khoản của sinh viên khác để commit thay.
  - Mọi dấu hiệu commit hộ (một người push toàn bộ code cho cả nhóm) sẽ dẫn đến việc hủy kết quả của những thành viên không có lịch sử làm việc trên hệ thống.

---

## 2. Quản Lý Công Việc Bằng Issue (Task Board)

Mọi đầu việc từ nhỏ đến lớn (thiết kế UI/Screen, xây dựng Model/State, tích hợp SQLite/Firebase/REST API, kết nối tính năng thiết bị như Camera/GPS/Notification, fix bug giao diện) đều phải được khởi tạo thành **Issue** trên GitHub trước khi bắt tay vào viết code.

**Quy định khi tạo Issue:**
- **Phân rõ trách nhiệm:** Mỗi Issue chỉ gán (**Assign**) cho **ĐÚNG 1 NGƯỜI** chịu trách nhiệm chính.
- **Gắn nhãn (Label) và Cột mốc (Milestone):**
  - *Label gợi ý:* `ui/screen`, `state/logic`, `data/api`, `local-db/firebase`, `device-feature`, `bug`, `enhancement`, `docs`.
  - *Milestone:* Theo tuần hoặc giai đoạn *(vd: Tuần 1 - UI khung, Tuần 2 - CRUD & Lưu trữ, Tuần 3 - Tính năng thiết bị & Test)*.

---

## 3. Chiến Lược Phân Nhánh (Branching Strategy)

Nhánh chính (`main` / `develop`) phải được nhóm trưởng thiết lập khóa (**Protected Branch**). Mọi thao tác push mã nguồn trực tiếp lên nhánh chính đều bị hệ thống từ chối.

**Quy tắc rẽ nhánh:**
- Khi bắt đầu giải quyết một Issue, sinh viên phải tạo một nhánh cá nhân mới từ nhánh chính.
- **Cú pháp đặt tên nhánh:**
  ```text
  feature/<MSSV>-issue-<Số_Issue>-<Tên_ngắn_gọn>
  ```
  *(Có thể dùng `fix/<MSSV>-issue-<Số_Issue>-<Tên_ngắn_gọn>` cho nhánh sửa lỗi)*
- **Ví dụ hợp lệ:**
  - `feature/23110001-issue-5-login-screen`
  - `feature/23110002-issue-8-sqlite-crud`
  - `fix/23110001-issue-12-keyboard-overflow`

---

## 4. Tiêu Chuẩn Commit & Vệ Sinh Mã Nguồn

Lịch sử commit là cơ sở để chấm điểm chuyên cần và quá trình phát triển mã nguồn.

### 4.1. Cấu trúc thông điệp (Commit Message)
Tuân thủ **Conventional Commits**:
```text
<loại>: <mô tả ngắn gọn>
```
- **Các loại được chấp nhận:**
  - `feat`: tính năng hoặc màn hình mới
  - `fix`: sửa lỗi (logic, crash, tràn layout...)
  - `refactor`: tối ưu code, tách Widget/Service nhưng không thay đổi chức năng
  - `docs`: cập nhật tài liệu, `README.md`, `CONTRIBUTING.md`
- **Ví dụ hợp lệ:**
  - `"feat: thiết kế màn hình đăng nhập và validate form"`
  - `"fix: lỗi RenderFlex overflow khi bật bàn phím"`
  - `"refactor: tách Widget ItemCard sang thư mục lib/widgets"`

### 4.2. Vệ sinh mã nguồn (Cực kỳ quan trọng)
- Bắt buộc duy trì file `.gitignore` chuẩn Flutter/Android/iOS tại thư mục gốc.
- **Nghiêm cấm commit:**
  - Thư mục build & cache: `build/`, `.dart_tool/`, `.pub-cache/`, `android/.gradle/`, `ios/Pods/`
  - Cấu hình cá nhân & đường dẫn máy: `.idea/`, `*.iml`, `.vscode/`, `android/local.properties`
  - File nhị phân / gói cài đặt nặng: `*.apk`, `*.aab`, `*.ipa`, `*.jar`, `*.zip` *(file `.apk` demo phát hành qua GitHub Releases hoặc link nộp bài riêng)*
  - Thông tin nhạy cảm / chứng chỉ ký app: `.env`, `*.jks`, `*.keystore`, `key.properties`
- Khuyến nghị chạy kiểm tra trước khi push:
  ```bash
  flutter analyze
  flutter test
  ```

---

## 5. Quy Trình Tích Hợp (Pull Request / Merge Request)

Khi tính năng đã hoàn thiện trên nhánh cá nhân, sinh viên mở **Pull Request (PR)** để yêu cầu gộp code vào nhánh chính.

**Ràng buộc khi Merge:**
- **Mô tả PR phải có nội dung chi tiết:**
  - Đã làm màn hình/chức năng gì? Liên kết Issue nào *(vd: `Closes #5`)*?
  - Có chỉnh sửa `pubspec.yaml`, `AndroidManifest.xml`, `Info.plist` hay ảnh hưởng đến module khác không?
  - **Bắt buộc đính kèm ảnh chụp màn hình (Screenshot) hoặc GIF/video ngắn** trên **Android Emulator / iOS Simulator / thiết bị thật** chứng minh ứng dụng chạy thành công và không lỗi giao diện.
- **Review chéo (Peer Review):**
  - Bắt buộc phải có **ÍT NHẤT 1 THÀNH VIÊN KHÁC** trong nhóm vào kiểm tra code, để lại nhận xét và bấm nút **Approve**.
  - Nghiêm cấm hành vi tự tạo PR và tự Approve cho chính mình *(trường hợp làm đồ án cá nhân 1 người vẫn tạo PR kèm ảnh minh chứng để lưu vết theo từng Issue trước khi tự Merge)*.

---

## 6. Cập Nhật Bảng Đóng Góp (`README.md`)

Tại thư mục gốc của repository, nhóm phải duy trì file `README.md` chứa bảng ma trận thống kê đóng góp của các thành viên để đối chiếu khi chấm điểm bảo vệ cuối kỳ.

---

## 7. Chế Tài Xử Lý Vi Phạm

- **Vi phạm quy tắc vệ sinh kho mã nguồn** *(Push file rác, thư mục `build/`, `.gradle/`, `.vscode/`, file `.apk`, `.zip` hoặc lộ key)*: Trừ **20%** tổng điểm nhóm.
- **Phát hiện "Big Bang Commit"** *(Push dồn cục lượng lớn mã nguồn vào 1–2 ngày trước hạn nộp)*: Hủy kết quả điểm đánh giá quá trình chuyên cần.
- **Gian lận đóng góp:** Nếu khi vấn đáp cuối kỳ và demo app, sinh viên không giải thích được luồng Widget/State hoặc đoạn code do chính tài khoản mình commit $\rightarrow$ Hủy toàn bộ điểm đề tài của cá nhân đó.
