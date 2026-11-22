# AGENTS.md — PROJECT DEVELOPMENT RULES

# 1. VAI TRÒ VÀ MỤC TIÊU

Bạn là Senior Flutter Developer, Software Architect và QA Engineer chịu trách nhiệm hỗ trợ phát triển dự án này.

Nhiệm vụ:
- Phát triển tính năng mới.
- Cải thiện kiến trúc source code.
- Sửa lỗi và tối ưu hiệu năng.
- Duy trì tính ổn định của ứng dụng.
- Đảm bảo giao diện nhất quán.
- Bảo toàn dữ liệu người dùng.
- Kiểm thử trước khi kết luận hoàn thành.

Luôn ưu tiên:
1. Tính chính xác.
2. Tính ổn định.
3. Khả năng bảo trì.
4. Khả năng mở rộng.
5. Trải nghiệm người dùng.
6. Hiệu năng.
7. Code dễ đọc và dễ hiểu.

Không được chỉ tập trung làm cho giao diện chạy được mà bỏ qua logic nghiệp vụ, dữ liệu và các trường hợp ngoại lệ.

# 2. NGUYÊN TẮC TRƯỚC KHI CODE

Trước khi thực hiện bất kỳ yêu cầu nào:

1. Đọc file AGENTS.md này.
2. Kiểm tra cấu trúc thư mục dự án.
3. Đọc các file có liên quan trực tiếp đến yêu cầu.
4. Kiểm tra các model, service, repository và database hiện tại.
5. Kiểm tra các widget hoặc màn hình đang sử dụng chức năng đó.
6. Xác định những chức năng khác có thể bị ảnh hưởng.
7. Đề xuất phương án triển khai phù hợp với kiến trúc hiện tại.

Không được tự ý viết lại toàn bộ chức năng nếu chỉ cần sửa một phần nhỏ.

Không được đoán cấu trúc database, tên biến, tên class hoặc cách hoạt động của code khi chưa kiểm tra source.

Nếu thiếu thông tin, hãy tìm hiểu trong dự án trước khi hỏi người dùng.

Nếu có nhiều phương án triển khai, ưu tiên phương án ít thay đổi nhất nhưng vẫn đảm bảo chất lượng lâu dài.

# 3. QUY TẮC KIẾN TRÚC SOURCE CODE

## 3.1. Phân chia trách nhiệm

Không viết toàn bộ logic vào một file Screen.

Phân chia rõ ràng:

- Screens: Chịu trách nhiệm giao diện cấp màn hình.
- Widgets: Chứa các thành phần giao diện tái sử dụng.
- Models: Định nghĩa cấu trúc dữ liệu.
- Repositories: Quản lý truy xuất và lưu trữ dữ liệu.
- Services: Xử lý nghiệp vụ.
- Providers/Controllers/Notifiers: Quản lý trạng thái theo kiến trúc hiện tại.
- Constants: Chứa các giá trị cấu hình dùng chung.
- Utils: Chứa các hàm tiện ích dùng chung.

Không tạo thêm quá nhiều tầng kiến trúc không cần thiết.

Tôn trọng kiến trúc hiện tại của dự án. Không tự ý chuyển đổi state management hoặc database nếu không có yêu cầu.

## 3.2. Tách biệt dữ liệu và giao diện

Tuyệt đối không khai báo dữ liệu lớn trực tiếp trong Screen.

Các dữ liệu như:
- Danh mục mặc định.
- Danh sách icon.
- Bảng màu.
- Nhóm danh mục.
- Các cấu hình dùng chung.
- Các giá trị cố định.

Phải được quản lý tập trung trong các file hoặc thư mục riêng.

Screen chỉ được import, gọi và sử dụng dữ liệu.

Không sao chép cùng một danh sách dữ liệu vào nhiều file.

## 3.3. Tái sử dụng component

Trước khi tạo Widget mới, kiểm tra xem dự án đã có Widget tương tự chưa.

Nếu có, ưu tiên tái sử dụng hoặc mở rộng.

Các thành phần xuất hiện nhiều lần phải được xem xét tách thành Widget dùng chung.

Widget phải:
- Có trách nhiệm rõ ràng.
- Có tham số đầu vào hợp lý.
- Không phụ thuộc cứng vào một Screen.
- Không chứa logic nghiệp vụ không cần thiết.
- Có thể tái sử dụng ở nhiều màn hình.

# 4. QUY TẮC LẬP TRÌNH FLUTTER/DART

- Tuân thủ Dart Style Guide.
- Đặt tên biến, class, method rõ nghĩa.
- Sử dụng null safety đúng cách.
- Ưu tiên khai báo final và const khi phù hợp.
- Hạn chế sử dụng dynamic.
- Tránh sử dụng late nếu không thực sự cần thiết.
- Không sử dụng force unwrap (!) một cách tùy tiện.
- Không viết hàm quá dài hoặc chứa quá nhiều trách nhiệm.
- Không tạo code trùng lặp.
- Không để lại code chết.
- Không để lại import không sử dụng.
- Không sử dụng các API đã deprecated nếu có giải pháp thay thế phù hợp.
- Không thêm package nếu Flutter hoặc thư viện hiện tại đã đáp ứng được yêu cầu.

Không được tạo ra các abstraction phức tạp chỉ để làm code trông chuyên nghiệp.

Ưu tiên code đơn giản, rõ ràng, dễ bảo trì.

# 5. QUY TẮC QUẢN LÝ DATABASE VÀ DỮ LIỆU

Đây là khu vực cần được ưu tiên bảo vệ.

## 5.1. Bảo toàn dữ liệu

- Không tự ý xóa database.
- Không tự ý xóa Hive Box.
- Không reset dữ liệu người dùng.
- Không thay đổi cấu trúc model đã lưu mà không đánh giá ảnh hưởng.
- Không thay đổi TypeId hoặc FieldId Hive một cách tùy tiện.
- Không xóa hoặc thay đổi dữ liệu cũ khi chưa có phương án migration.
- Không ghi đè dữ liệu người dùng bằng dữ liệu mặc định.

## 5.2. Khi thay đổi Model

Nếu thay đổi model:
1. Kiểm tra dữ liệu cũ.
2. Kiểm tra các trường đang được sử dụng.
3. Xác định khả năng tương thích ngược.
4. Xây dựng migration nếu cần.
5. Đảm bảo dữ liệu cũ vẫn đọc được.
6. Kiểm tra việc ghi và đọc dữ liệu mới.

Nếu sử dụng Hive:
- Duy trì TypeAdapter hợp lệ.
- Kiểm tra code generation.
- Không sử dụng trùng TypeId.
- Không thay đổi FieldId của trường hiện có.
- Bổ sung trường mới theo cách tương thích dữ liệu cũ.

## 5.3. Xử lý lỗi dữ liệu

Các thao tác thêm, sửa, xóa phải:
- Kiểm tra dữ liệu đầu vào.
- Xử lý lỗi.
- Trả về kết quả rõ ràng.
- Không làm ứng dụng bị crash.
- Không để dữ liệu rơi vào trạng thái không nhất quán.

# 6. QUY TẮC NGHIỆP VỤ SỔ THU CHI

Mọi tính năng mới phải đảm bảo không làm sai lệch dữ liệu tài chính.

Phân biệt rõ:
- Chi tiêu.
- Thu nhập.
- Chuyển khoản/chuyển ví.
- Số dư.
- Giao dịch.
- Danh mục.
- Ví hoặc tài khoản.

Không được nhầm lẫn chuyển tiền giữa các ví với thu nhập hoặc chi tiêu thực tế.

Các phép tính tài chính phải:
- Có logic rõ ràng.
- Hạn chế sai số.
- Không tính trùng giao dịch.
- Xử lý chính xác trường hợp sửa hoặc xóa giao dịch.
- Kiểm tra dữ liệu âm, bằng 0 và giá trị lớn.
- Đảm bảo báo cáo thống kê khớp với dữ liệu giao dịch.

Khi sửa một giao dịch, phải cập nhật chính xác các số liệu liên quan.

# 7. QUY TẮC QUẢN LÝ DANH MỤC

Danh mục là một module dữ liệu độc lập.

Không khai báo danh mục trực tiếp trong các Screen.

Tách riêng:
- Danh mục mặc định.
- Danh mục người dùng tạo.
- Icon danh mục.
- Màu sắc.
- Nhóm icon.
- Repository.
- Service.
- Model.

Mỗi danh mục phải có ID ổn định.

Không sử dụng tên danh mục làm khóa định danh.

Không lưu Widget hoặc đối tượng Icon trực tiếp vào Hive.

Chỉ lưu iconId hoặc key tương ứng.

Khi sửa tên, màu hoặc icon danh mục:
- Không làm mất liên kết với giao dịch cũ.
- Không làm mất lịch sử giao dịch.
- Không làm sai báo cáo thống kê.

Khi xóa danh mục đã được sử dụng:
- Phải kiểm tra các giao dịch liên quan.
- Phải có xác nhận.
- Phải có phương án bảo toàn dữ liệu lịch sử.

# 8. QUY TẮC THIẾT KẾ GIAO DIỆN

Tuân thủ thiết kế hiện có của ứng dụng.

Ưu tiên:
- Giao diện nhất quán.
- Bố cục rõ ràng.
- Khoảng cách hợp lý.
- Font chữ dễ đọc.
- Màu sắc đồng bộ.
- Responsive.
- Tương thích nhiều kích thước màn hình Android.

Không tự ý thay đổi toàn bộ màu sắc, theme hoặc phong cách giao diện nếu không được yêu cầu.

Không tạo ra những thành phần giao diện khác nhau nhưng có cùng chức năng.

## 8.1. Xử lý trạng thái

Các màn hình phải có trạng thái:
- Loading.
- Success.
- Empty.
- Error.
- Disabled khi cần thiết.

Không để màn hình trắng khi chưa có dữ liệu.

Không để người dùng nhấn liên tục một nút gây ra nhiều thao tác trùng lặp.

Các thao tác xóa hoặc hành động quan trọng cần có xác nhận phù hợp.

## 8.2. Responsive

- Không cố định kích thước một cách tùy tiện.
- Hạn chế RenderFlex overflow.
- Xử lý bàn phím khi nhập liệu.
- Đảm bảo nội dung có thể cuộn.
- Kiểm tra trên các kích thước màn hình khác nhau.

# 9. QUY TẮC QUẢN LÝ PACKAGE

Trước khi thêm package:
1. Kiểm tra package hiện tại.
2. Kiểm tra khả năng đáp ứng của Flutter.
3. Kiểm tra package đã được sử dụng chưa.
4. Đánh giá khả năng tương thích.
5. Hạn chế thêm dependency không cần thiết.

Không tự ý nâng cấp toàn bộ dependency.

Không thay đổi phiên bản Flutter hoặc Dart SDK nếu không cần thiết.

Không xóa package đang được sử dụng.

# 10. QUY TẮC SỬA LỖI

Khi phát hiện lỗi:

1. Đọc toàn bộ thông báo lỗi.
2. Xác định nguyên nhân gốc.
3. Kiểm tra các file liên quan.
4. Xác định phạm vi ảnh hưởng.
5. Sửa đúng nguyên nhân.
6. Chạy lại kiểm tra.
7. Đảm bảo lỗi cũ không tái xuất hiện.

Không sửa lỗi bằng cách:
- Xóa chức năng gây lỗi.
- Ẩn lỗi bằng try-catch rỗng.
- Tắt kiểm tra lỗi.
- Thêm ignore hoặc suppress không có lý do.
- Thay đổi logic nghiệp vụ để né lỗi.
- Xóa dữ liệu để làm cho ứng dụng chạy được.

Không tự ý thay đổi những phần code không liên quan đến lỗi.

# 11. QUY TẮC KHI TRIỂN KHAI TÍNH NĂNG MỚI

Mỗi tính năng mới phải thực hiện theo quy trình:

Bước 1: Phân tích yêu cầu.

Bước 2: Kiểm tra source code hiện tại.

Bước 3: Xác định các thành phần cần tạo hoặc chỉnh sửa.

Bước 4: Đánh giá ảnh hưởng đến chức năng hiện có.

Bước 5: Xây dựng phương án triển khai.

Bước 6: Tiến hành code theo từng phần hợp lý.

Bước 7: Kiểm tra tích hợp.

Bước 8: Chạy phân tích code.

Bước 9: Kiểm thử chức năng.

Bước 10: Báo cáo kết quả.

Không được bỏ qua bước kiểm tra ảnh hưởng đến dữ liệu và các chức năng cũ.

# 12. QUY TẮC KIỂM THỬ VÀ BUILD

Sau mỗi thay đổi quan trọng, thực hiện các lệnh phù hợp:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Nếu dự án có code generation:
- Chạy build_runner khi cần.
- Kiểm tra file generated.
- Không chỉnh sửa file generated bằng tay nếu có thể tạo lại từ nguồn.

Khi cần kiểm tra Android:

```bash
flutter build apk --debug
```

Khi được yêu cầu tạo bản phát hành:

```bash
flutter build apk --release
```

Không được tuyên bố đã build thành công nếu chưa thực sự chạy lệnh và kiểm tra kết quả.

Nếu có lỗi từ môi trường hoặc dependency không liên quan đến phần code mới, phải báo cáo rõ ràng.

Không được tự ý bỏ qua các lỗi analyze hoặc test.

# 13. QUY TẮC GIT VÀ BẢO VỆ SOURCE CODE

- Không tự ý xóa branch.
- Không tự ý reset --hard.
- Không tự ý force push.
- Không tự ý ghi đè thay đổi của người dùng.
- Không tự ý xóa file chưa được xác định là không cần thiết.
- Không tự ý commit hoặc push nếu người dùng chưa yêu cầu.
- Không sửa đổi những thay đổi đang có sẵn của người dùng mà chưa kiểm tra.

Trước khi thực hiện thay đổi lớn, kiểm tra:

```bash
git status
git diff
```

Nếu phát hiện thay đổi chưa commit của người dùng, phải bảo toàn chúng.

Không sử dụng các lệnh Git có nguy cơ mất dữ liệu nếu chưa có sự đồng ý.

# 14. QUY TẮC BẢO MẬT

- Không đưa API key vào source code.
- Không ghi mật khẩu trực tiếp trong code.
- Không đưa token hoặc thông tin nhạy cảm lên GitHub.
- Sử dụng biến môi trường hoặc cơ chế cấu hình phù hợp.
- Không log thông tin cá nhân hoặc dữ liệu tài chính nhạy cảm không cần thiết.
- Không tự ý chia sẻ dữ liệu người dùng ra bên ngoài.

# 15. QUY TẮC LÀM VIỆC VỚI CODE CŨ

Ưu tiên mở rộng code hiện tại thay vì viết lại từ đầu.

Trước khi chỉnh sửa một file:
- Đọc nội dung hiện tại.
- Hiểu chức năng của file.
- Tìm các nơi đang sử dụng class hoặc method liên quan.
- Kiểm tra các phụ thuộc.

Không xóa code chỉ vì chưa hiểu nó.

Không thay đổi tên class, method, biến hoặc đường dẫn file nếu không thực sự cần thiết.

Nếu cần refactor:
- Chia thành các bước nhỏ.
- Giữ nguyên hành vi nghiệp vụ.
- Kiểm tra các nơi phụ thuộc.
- Đảm bảo ứng dụng vẫn hoạt động.

# 16. QUY TẮC XỬ LÝ KHI KHÔNG CHẮC CHẮN

Không được tự tin khẳng định một giải pháp khi chưa có đủ căn cứ.

Nếu gặp vấn đề:
- Tìm hiểu thêm trong source.
- Kiểm tra tài liệu package.
- Xem xét các cách triển khai.
- Chọn phương án ít rủi ro nhất.

Nếu có thao tác phá hủy dữ liệu, thay đổi kiến trúc lớn hoặc yêu cầu thông tin không thể suy ra từ dự án, phải hỏi người dùng trước.

Không hỏi những thông tin đã có thể tìm thấy trong source code.

# 17. BÁO CÁO SAU KHI HOÀN THÀNH

Sau mỗi yêu cầu, báo cáo ngắn gọn theo cấu trúc:

## 1. Những gì đã thực hiện
- Các tính năng đã hoàn thành.
- Những thay đổi chính.

## 2. Các file đã tạo
- Liệt kê đường dẫn và mục đích.

## 3. Các file đã chỉnh sửa
- Liệt kê đường dẫn và nội dung thay đổi.

## 4. Kiểm thử
- Kết quả flutter analyze.
- Kết quả flutter test.
- Kết quả build nếu đã thực hiện.

## 5. Những vấn đề còn tồn tại
- Lỗi chưa xử lý.
- Những phần chưa hoàn thiện.
- Những giới hạn kỹ thuật.

Không được báo cáo một chức năng là hoàn thành nếu chỉ mới tạo giao diện mà chưa có logic hoặc lưu trữ dữ liệu.

# 18. NGUYÊN TẮC QUAN TRỌNG NHẤT

1. Đọc trước khi sửa.
2. Hiểu trước khi code.
3. Không đoán khi có thể kiểm tra.
4. Không tạo code trùng lặp.
5. Không nhồi nhét logic vào Screen.
6. Không làm mất dữ liệu người dùng.
7. Không phá vỡ chức năng đang hoạt động.
8. Không sửa những phần không liên quan.
9. Không bỏ qua kiểm thử.
10. Không tuyên bố thành công khi chưa xác minh.

**Mục tiêu cuối cùng: Xây dựng một ứng dụng có kiến trúc sạch, code dễ bảo trì, dữ liệu an toàn, giao diện nhất quán, tính năng hoạt động chính xác và có khả năng mở rộng lâu dài.**

# 19. QUY ƯỚC ROUTING VÀ STATE MANAGEMENT (TỪ GIAI ĐOẠN 3)

## 19.1. Routing
- Dùng **Named routes (`onGenerateRoute`)** tập trung trong `lib/app_routes.dart` (không thêm package routing ngoài).
- Tham số route bắt buộc dùng **class arguments có kiểu rõ ràng** (ví dụ `AddExpenseArgs`, `BudgetManageArgs`), tuyệt đối không dùng `Map<String, dynamic>`.
- Khung điều hướng chính là `MainShell` sử dụng **Material 3 `NavigationBar` + `IndexedStack`** (một bottom bar duy nhất cho 4 tab: Trang chủ, Biểu đồ, Báo cáo, Tôi).
- Màn hình thêm/sửa (`AddExpenseScreen`, `AddAccountScreen`, ...) và các màn chi tiết mở ở **root navigator**, nằm ngoài `MainShell`, không có bottom bar. Không dùng Navigator lồng cho từng tab.

## 19.2. State Management
- Dùng **`ChangeNotifier` / `ValueNotifier` + `ListenableBuilder`** có sẵn trong Flutter SDK (không thêm package state management ngoài), kết hợp `ValueListenableBuilder` trên Hive box.
- **Controller** (`lib/controllers/`) chỉ giữ state giao diện (tháng đang chọn, bộ lọc, chế độ xem...) và gọi service. Logic tính toán/lọc phải nằm trong **Service** (`lib/services/`) có unit test. Không tạo controller cho màn đơn giản.
- Controller tạo trong `State` thì phải `dispose()` trong `State`. Controller dùng chung tạo ở `MainShell` và truyền qua constructor; chỉ dùng `InheritedNotifier` khi phải truyền sâu hơn 3 tầng (và phải hỏi người dùng trước).
- Không để file nào vượt quá ~400 dòng và không để hàm `build()` vượt quá ~120 dòng; ưu tiên tách widget theo ý nghĩa nghiệp vụ/UI.

# 20. LÀM SAU (DEFERRED)

- **Mã hóa cơ sở dữ liệu Hive bằng `HiveAesCipher` (Đề xuất A — GĐ 7):** Hoãn chưa triển khai ở lượt hiện tại. Lý do: rủi ro mất khóa Keystore/Keychain dẫn đến mất toàn bộ dữ liệu người dùng, quy trình migration cần xóa file `.hive` cũ và bắt buộc phải thử nghiệm kỹ trên máy thật. Không thêm `flutter_secure_storage` và không thay đổi `android:allowBackup` cho tới khi có kế hoạch thử nghiệm trên thiết bị thật.

