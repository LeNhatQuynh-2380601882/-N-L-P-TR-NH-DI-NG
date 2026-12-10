# Hướng dẫn Git cho cả nhóm

Dành cho các bạn chưa rành Git. Làm đúng thứ tự, không bỏ bước.

## Quy tắc bắt buộc

- **Không push thẳng lên `main`.** Mọi thay đổi đi qua Pull Request (PR).
- Mỗi người làm trên nhánh riêng: `feature/<MSSV>-<ten-module>`.
- Chỉ sửa trong thư mục module của mình (xem PHAN_CONG.md).
- Commit theo chuẩn: `feat:`, `fix:`, `refactor:`, `docs:`.
- PR phải có ảnh chụp màn hình hoặc GIF chạy thực tế để Trưởng nhóm duyệt.
- Không commit `.env`, file build (`.apk`, `.aab`, `build/`), thư mục `.vscode/`, `.idea/`.

## Thiết lập một lần

Thay bằng MSSV và họ tên không dấu của bạn:

```
git config user.name "2380601882_LeNhatQuynh"
git config user.email "email-cua-ban@example.com"
```

Tên theo dạng `MSSV_HoVaTen`, ví dụ `2380601882_LeNhatQuynh`.

## Các bước làm việc

### Bước 1: Tải project về máy (một lần)

```
git clone <link-repo>
cd handspeak-mobile-app
flutter pub get
```

Link repo do Trưởng nhóm gửi trong nhóm chat sau khi tạo repo.

### Bước 2: Tạo nhánh riêng từ `main`

```
git checkout main
git pull origin main
git checkout -b feature/<MSSV>-<ten-module>
```

Ví dụ: `git checkout -b feature/2380601882-tts-emergency`.
Tên module: `core`, `tts-emergency`, `hand-tracking`, `auth-custom-gesture`, `dictionary`, `quiz-history`.

### Bước 3: Code trong thư mục được giao

Chạy thử trên điện thoại Android: `flutter run`.
Trước khi lưu code, kiểm tra:

```
flutter analyze
flutter test
```

### Bước 4: Lưu và đẩy code lên nhánh riêng

```
git status
git add .
git commit -m "feat: mo ta ngan viec vua lam"
git push origin feature/<MSSV>-<ten-module>
```

Nên xem `git status` trước khi `git add .` để chắc không có file lạ. Commit nhỏ, thường xuyên.
Lần đầu push nhánh mới, nếu Git yêu cầu, dùng `git push -u origin feature/<MSSV>-<ten-module>`.

Ví dụ commit: `feat: them man hinh chi tiet ky hieu`, `fix: sua loi xin quyen camera`.

### Bước 5: Tạo Pull Request

1. Vào trang GitHub của repo, bấm **Compare & pull request**.
2. Kiểm tra nhánh đích là `main`.
3. Điền mô tả, **kéo thả ảnh chụp màn hình hoặc GIF** vào ô tương ứng, tích các mục kiểm tra.
4. Bấm **Create pull request** và nhắn Trưởng nhóm.
5. Trưởng nhóm review và merge. Người tạo PR không tự merge.

## Cập nhật code mới từ `main`

Khi có PR của người khác được merge, lấy về nhánh của mình:

```
git checkout main
git pull origin main
git checkout feature/<MSSV>-<ten-module>
git merge main
```

## Lỗi thường gặp

- **Lỡ commit trên `main`:** đừng push, báo Trưởng nhóm.
- **Git báo conflict:** dừng lại, chụp màn hình và nhắn nhóm. Thường do sửa file không thuộc thư mục của mình.
- **Lỡ commit file `.env` hoặc khóa bí mật:** báo Trưởng nhóm ngay.
- **Push bị từ chối:** có thể bạn đang ở nhánh `main`. Chạy `git branch` để xem nhánh hiện tại.

## Việc riêng của Trưởng nhóm (một lần)

1. Tạo repo `handspeak-mobile-app` trên GitHub (tên không dấu, không khoảng trắng).
2. Mời 4 thành viên: **Settings, Collaborators, Add people**.
3. Bảo vệ nhánh `main`: **Settings, Branches, Add branch ruleset** cho `main`, bật **Require a pull request before merging** và **Require approvals** (1 người).
4. Đẩy sườn code lên `main` (xem README.md), rồi báo cả nhóm clone.
5. Cuối dự án: tạo tag cho bản nộp, ví dụ `v1.0-cuoiky`.
