# Checklist phát hành — Sổ thu chi (Google Play & App Store)

## 1. Đổi `applicationId` / Bundle Identifier (BẮT BUỘC trước khi phát hành)
Hiện dự án đang dùng ID mẫu `com.example.money_checker` (Google Play sẽ từ chối tiền tố `com.example.*`).
Hãy chọn một ID duy nhất thuộc quyền sở hữu của bạn (ví dụ: `vn.sothuchi.app`, `com.<tenban>.sothuchi`, `io.github.<username>.sothuchi`) và cập nhật ở:
- `android/app/build.gradle.kts` (`namespace` và `applicationId`)
- `android/app/src/main/kotlin/.../MainActivity.kt` (đường dẫn thư mục & `package`)
- `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`)

## 2. Tự tạo Upload Keystore ký phát hành Android (KHÔNG commit lên Git)
Chạy lệnh `keytool` trên máy cá nhân của bạn và lưu file `.jks` + mật khẩu ở nơi sao lưu an toàn (mất keystore sẽ không thể cập nhật ứng dụng nếu chưa bật Play App Signing):

```bash
keytool -genkey -v -keystore android/upload-keystore.jks ^
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 ^
  -alias upload
```

Sau đó sao chép `android/key.properties.example` thành `android/key.properties` và điền mật khẩu thật:

```properties
storePassword=<mat_khau_keystore>
keyPassword=<mat_khau_key>
keyAlias=upload
storeFile=../upload-keystore.jks
```

*(File `android/key.properties`, `*.jks`, `*.keystore` đã được thêm vào `.gitignore`.)*

## 3. Build phát hành Android
```bash
flutter analyze
flutter test
flutter build appbundle --release
```
Hoặc build APK tách theo ABI để kiểm thử máy thật:
```bash
flutter build apk --release --split-per-abi
```

## 4. Hạng mục cửa hàng ứng dụng (Store Listing)
- [ ] Đổi icon launcher & màn hình khởi động (splash) thay cho icon mặc định Flutter.
- [ ] Công bố link `PRIVACY_POLICY.md` công khai (VD: GitHub Pages / website cá nhân) để điền vào Google Play Console & App Store Connect.
- [ ] Chụp ảnh màn hình (Light & Dark mode) cho điện thoại và tablet.
- [ ] Khai báo Data Safety trên Google Play: ứng dụng offline, không thu thập/chia sẻ dữ liệu người dùng.
- [ ] Kiểm thử toàn bộ tính năng trên máy thật bản `--release` (PIN, sinh trắc học, `FLAG_SECURE`, sao lưu/khôi phục JSON, xuất Excel, đa tiền tệ, xoay ngang).
