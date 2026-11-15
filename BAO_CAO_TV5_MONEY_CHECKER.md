# Báo cáo hoàn thành nhiệm vụ TV5

## Phạm vi

TV5 phụ trách nhóm tiện ích và bảo mật: tìm kiếm, lọc giao dịch, xuất và chia sẻ Excel, hồ sơ người dùng, quản lý danh mục, PIN và khóa ứng dụng. Các chức năng được nối vào dữ liệu Hive hiện có và dùng giao diện vàng, nền sáng, thẻ bo góc đồng bộ với các màn hình Money Checker.

## Công việc đã hoàn thành

- **Tìm kiếm giao dịch:** thêm `SearchScreen`, nối nút kính lúp trên màn hình chính; tìm không phân biệt hoa thường theo tên giao dịch, ghi chú và danh mục.
- **Bộ lọc giao dịch:** thêm bottom sheet lọc theo khoảng ngày, loại thu/chi, danh mục, khoảng tiền và tài khoản; cho phép áp dụng hoặc xóa bộ lọc. Danh sách phản ánh thay đổi Hive trực tiếp.
- **Excel và chia sẻ:** thêm `ExcelService` tạo tệp `.xlsx` gồm ngày, loại, tên, ghi chú, danh mục, tài khoản và số tiền; mở bảng chia sẻ hệ thống. Nút xuất trên màn hình tìm kiếm xuất các giao dịch theo truy vấn và bộ lọc đang bật.
- **Hồ sơ/Tôi:** thêm trang Profile, mở được từ mục “Tôi” trên thanh điều hướng của các màn hình chính.
- **Quản lý danh mục:** hỗ trợ thêm, sửa tên, chọn biểu tượng và màu, xóa và lưu trong Hive. Danh mục mới được đưa vào lựa chọn khi thêm giao dịch; xóa danh mục không xóa các giao dịch cũ.
- **PIN:** hỗ trợ bật, xác minh PIN hiện tại, đổi PIN và tắt PIN. Lưu mã băm SHA-256 có salt trong Hive thay vì lưu PIN dạng rõ.
- **Khóa ứng dụng:** khi ứng dụng trở về nền, app khóa và yêu cầu PIN khi mở lại nếu PIN đang bật. Khi khởi động app đã có PIN, màn hình mở khóa xuất hiện trước màn hình chính.
- **Tương thích dữ liệu:** thêm trường ghi chú và tài khoản vào Expense ở các Hive field ID mới; adapter đọc được bản ghi cũ thiếu hai trường và gán giá trị rỗng.

## Tệp chính

- `lib/screens/search_screen.dart`
- `lib/screens/profile_screen.dart`
- `lib/screens/pin_lock_screen.dart`
- `lib/services/excel_service.dart`
- `lib/models/expense.dart` và `lib/models/expense.g.dart`
- `lib/services/hive_service.dart`
- `lib/screens/add_expense_screen.dart`
- `lib/main.dart`, `lib/screens/home_screen.dart`, `lib/screens/chart_screen.dart`, `lib/screens/report_screen.dart`
- `pubspec.yaml` và `pubspec.lock`

## Giới hạn tích hợp hiện tại

- Dự án hiện chưa có mô hình tài khoản và bộ chọn tài khoản TV3. Trường tài khoản của giao dịch mới đang dùng một danh sách chọn cơ bản (Tiền mặt, Ngân hàng, Ví điện tử, Thẻ tín dụng); bộ lọc và Excel đã hỗ trợ trường này để thay bằng dữ liệu Account khi module TV3 được tích hợp.
- Các bản ghi giao dịch cũ không có ghi chú/tài khoản nên được đọc với giá trị rỗng; ghi chú cũ chưa thể khôi phục. Bản ghi mới ghi chú mặc định tài khoản Tiền mặt.
- PIN 4 chữ số được băm có salt ở thiết bị; đây là khóa ứng dụng cục bộ, không phải xác thực máy chủ hay cơ chế mã hóa toàn bộ cơ sở dữ liệu.

## Kiểm tra

- `dart pub get --offline`: phân giải phụ thuộc và cập nhật `pubspec.lock`; công cụ in cảnh báo quyền ghi vào thư mục cache dùng chung sau khi tạo package config.
- `dart format`: hoàn tất cho các màn hình TV5, service và các tệp model/khởi tạo được cập nhật.
- `git diff --check`: không phát hiện lỗi khoảng trắng trong diff.
- `dart analyze lib`: hoàn tất với `No issues found!`.
