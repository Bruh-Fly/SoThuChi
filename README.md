# Sổ thu chi (`money_checker`)

Ứng dụng Flutter quản lý thu chi, ví/tài khoản, ngân sách và thống kê cá nhân hoạt động hoàn toàn **ngoại tuyến (offline-first)**.

## Tính năng chính

- **Ghi chép thu / chi / chuyển khoản** nhanh với bàn phím số tích hợp, hỗ trợ đa tiền tệ và tỷ giá quy đổi tham khảo tùy chỉnh.
- **Nhóm giao dịch theo ngày**, vuốt xóa kèm **Hoàn tác (Undo)** bảo toàn số dư ví, bộ chọn tháng thống nhất `◀ Tháng / Năm ▶`.
- **Quản lý nhiều ví / tài khoản** & chuyển tiền liên ví (tự động quy đổi nếu khác loại tiền).
- **Biểu đồ & Ngân sách tháng / danh mục** (`fl_chart`), cảnh báo khi đạt ngưỡng 80% hoặc vượt hạn mức.
- **Sao lưu & Khôi phục JSON** (có `schemaVersion`, chế độ Gộp bỏ trùng hoặc Thay thế kèm tự sao lưu dự phòng) và **Xuất báo cáo Excel (`.xlsx`)** chạy trên background isolate.
- **Giao diện Sáng / Tối / Theo hệ thống** đạt chuẩn tương phản WCAG AA, hỗ trợ tiếng Việt & tiếng Anh (`vi` / `en`).
- **Bảo mật**: Khóa PIN 4 số băm SHA-256 kèm salt `Random.secure()` + giới hạn 5 lần thử (exponential backoff), mở khóa sinh trắc học (`local_auth`), chế độ riêng tư che màn đa nhiệm & `FLAG_SECURE` Android.

## Yêu cầu môi trường

- Flutter `3.38.x` (stable) / Dart `3.10.x`
- Android SDK (`minSdk 24`, `targetSdk 36`, `compileSdk 36`)
- iOS `13.0+`

## Lệnh phát triển & kiểm thử

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
```

## Phát hành (Release)

Xem hướng dẫn tạo keystore ký phát hành (tự tạo bằng `keytool`, không commit khóa lên Git), cấu hình `applicationId` và danh sách kiểm tra trước khi đưa lên Google Play / App Store tại [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md).

Chính sách quyền riêng tư: [PRIVACY_POLICY.md](PRIVACY_POLICY.md).
