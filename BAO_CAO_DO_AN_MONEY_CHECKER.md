# BÁO CÁO ĐỒ ÁN MÔN HỌC: LẬP TRÌNH THIẾT BỊ DI ĐỘNG (FLUTTER)

> **ĐỀ TÀI:** XÂY DỰNG ỨNG DỤNG QUẢN LÝ THU CHI CÁ NHÂN "MONEY CHECKER"  
> **CLONE & PHÁT TRIỂN TỪ:** [Money Manager Expense & Budget](https://play.google.com/store/apps/details?id=com.freeman.moneymanager&hl=vi) (Realbyte Inc.)  
> **CÔNG NGHỆ CHÍNH:** Flutter 3.38 • Dart 3.10 • Hive NoSQL Local Database • fl_chart • intl  
> **QUY MÔ:** Nhóm 5 thành viên (Trưởng nhóm + 4 thành viên phát triển)  

---

## MỤC LỤC
1. [Phần 1: Tổng quan đề tài & Khảo sát ứng dụng mục tiêu](#phần-1-tổng-quan-đề-tài--khảo-sát-ứng-dụng-mục-tiêu)
2. [Phần 2: Hiện trạng mã nguồn dự án & Kết quả kiểm thử](#phần-2-hiện-trạng-mã-nguồn-dự-án--kết-quả-kiểm-thử)
3. [Phần 3: Thiết kế kiến trúc & Cơ sở dữ liệu Hive mở rộng](#phần-3-thiết-kế-kiến-trúc--cơ-sở-dữ-liệu-hive-mở-rộng)
4. [Phần 4: Kế hoạch phân chia nhiệm vụ chi tiết cho 5 thành viên](#phần-4-kế-hoạch-phân-chia-nhiệm-vụ-chi-tiết-cho-5-thành-viên)
5. [Phần 5: Lộ trình triển khai theo Sprint (Roadmap 4 tuần)](#phần-5-lộ-trình-triển-khai-theo-sprint-roadmap-4-tuần)
6. [Phần 6: Kịch bản & Nội dung 15 Slide thuyết trình bảo vệ đồ án](#phần-6-kịch-bản--nội-dung-15-slide-thuyết-trình-bảo-vệ-đồ-án)
7. [Phần 7: Hướng dẫn cài đặt, chạy & đóng gói nộp bài](#phần-7-hướng-dẫn-cài-đặt-chạy--đóng-gói-nộp-bài)

---

# PHẦN 1: TỔNG QUAN ĐỀ TÀI & KHẢO SÁT ỨNG DỤNG MỤC TIÊU

### 1.1. Giới thiệu đề tài
Trong thời đại thanh toán không tiền mặt và mua sắm trực tuyến bùng nổ, việc quản lý tài chính cá nhân trở thành bài toán sống còn với sinh viên và người trẻ. Đề tài **Money Checker** được xây dựng nhằm cung cấp một giải pháp:
* **Ghi chép thu chi tức thì:** Nhập giao dịch dưới 3 giây bằng bàn phím số thông minh.
* **Offline-First:** Hoạt động hoàn toàn không cần kết nối mạng Internet, bảo mật tuyệt đối dữ liệu tài chính trên thiết bị.
* **Tốc độ vượt trội:** Áp dụng Hive NoSQL database, cho tốc độ đọc ghi binary nhanh gấp 5-10 lần so với SQLite truyền thống.
* **Giao diện hiện đại:** Tông màu Vàng - Đen đặc trưng lấy cảm hứng từ ứng dụng nổi tiếng **Money Manager**.

### 1.2. Khảo sát ứng dụng mục tiêu Money Manager (Realbyte Inc.)
| Tính năng cốt lõi | Chi tiết nghiệp vụ trong Money Manager |
| :--- | :--- |
| **Ghi chép giao dịch** | Bàn phím số tự chế có phép tính (+, -, =), chọn danh mục trực quan bằng biểu tượng, nhập ghi chú nhanh. |
| **Quản lý đa tài khoản/ví** | Phân chia tiền vào Tiền mặt, Thẻ ngân hàng, Thẻ tín dụng, Ví điện tử; thực hiện Chuyển khoản giữa 2 ví và tự động cân đối số dư. |
| **Ngân sách thông minh** | Đặt hạn mức chi tiêu hàng tháng theo danh mục; đổi màu cảnh báo (Xanh -> Cam -> Đỏ) khi chạm trần. |
| **Phân tích & Biểu đồ** | Biểu đồ tròn Donut Chart tỷ trọng danh mục, thống kê theo Tuần/Tháng/Năm, tính dòng tiền ròng. |
| **Tìm kiếm & Xuất Excel** | Lọc theo ngày, số tiền, loại giao dịch; xuất dữ liệu đầy đủ ra file bảng tính Excel `.xlsx` để in hoặc chia sẻ. |
| **Bảo mật & Cá nhân hóa** | Khóa ứng dụng bằng mã PIN 4 số, tự do tạo mới/sửa/xóa danh mục chi tiêu theo nhu cầu. |

---

# PHẦN 2: HIỆN TRẠNG MÃ NGUỒN DỰ ÁN & KẾT QUẢ KIỂM THỬ

### 2.1. Đánh giá tính năng đã có vs tính năng còn thiếu
| STT | Màn hình / Tính năng | Hiện trạng trong mã nguồn | Đánh giá tiến độ |
| :---: | :--- | :--- | :---: |
| 1 | **Trang chủ (`HomeScreen`)** | Header tổng hợp Thu/Chi/Số dư, bộ chọn tháng/năm, danh sách giao dịch, menu Sổ quỹ VIP. | **70% (Hoàn thành cơ bản)** |
| 2 | **Thêm chi tiêu (`AddExpenseScreen`)** | Bàn phím số custom (0-9, 000, xóa lùi), 16 danh mục mẫu, tab Chi tiêu/Thu nhập. | **75% (Hoàn thành cơ bản)** |
| 3 | **Biểu đồ (`ChartScreen`)** | Biểu đồ tròn `PieChart` (`fl_chart`), danh sách % kèm thanh `LinearProgressIndicator`. | **80% (Hoàn thành tốt)** |
| 4 | **Báo cáo (`ReportScreen`)** | Card thống kê tháng, card ngân sách hàng tháng mini pie chart. | **60% (Cần nâng cấp)** |
| 5 | **Quản lý Ví/Tài khoản (`Account`)** | Chưa có model `Account`, tab Chuyển khoản và tab Tài khoản mới chỉ là placeholder. | **0% (Chưa hoàn thành)** |
| 6 | **Ngân sách đa danh mục (`Budget`)** | Ngân sách fix cứng 5,000,000đ, chưa có cài đặt hạn mức theo danh mục và cảnh báo đỏ. | **10% (Chưa hoàn thành)** |
| 7 | **Tìm kiếm & Xuất Excel (`Export`)** | Icon Search chưa có logic, chưa có bộ lọc đa tiêu chí, chưa có xuất file Excel `.xlsx`. | **0% (Chưa hoàn thành)** |
| 8 | **Màn hình "Tôi" & Khóa PIN** | Tab "Tôi" chưa có màn hình, chưa quản lý thêm danh mục, chưa có bảo mật mã PIN. | **0% (Chưa hoàn thành)** |
| 9 | **Kiến trúc Navigation** | Dùng `pushReplacement(PageRouteBuilder)` gây giật màn hình khi chuyển tab. | **Cần Refactor sang `IndexedStack`** |

### 2.2. Kết quả kiểm tra biên dịch và chạy thử
Mã nguồn đã được kiểm tra và xử lý triệt để các cảnh báo kỹ thuật:
* Đã sửa toàn bộ cảnh báo dead code `item.isIncome ?? false` thành `item.isIncome`.
* Đã nâng cấp API `withOpacity` lỗi thời sang `withValues(alpha: ...)`.
* Đã sửa bài test mặc định thành Unit Test kiểm tra tính toàn vẹn của `Expense Model`.
* **Kết quả `flutter analyze`:** `No issues found!` (0 cảnh báo, 0 lỗi).
* **Kết quả `flutter test`:** `All tests passed!` (100% pass).

```bash
# Lệnh kiểm tra chất lượng mã nguồn
flutter analyze
# Output: No issues found! (ran in 2.9s)

flutter test
# Output: All tests passed!
```

---

# PHẦN 3: THIẾT KẾ KIẾN TRÚC & CƠ SỞ DỮ LIỆU HIVE MỞ RỘNG

### 3.1. Cấu trúc thư mục chuẩn (Feature-First Architecture)
```text
lib/
├── main.dart                       # Khởi tạo Hive, Theme, chạy MainScreen
├── models/
│   ├── expense.dart                # Model Giao dịch (Adapter 0)
│   ├── account.dart                # Model Ví/Tài khoản (Adapter 1) [MỚI - TV2]
│   ├── budget.dart                 # Model Ngân sách (Adapter 2) [MỚI - TV3]
│   └── category.dart               # Model Danh mục tùy chỉnh (Adapter 3) [MỚI - TV5]
├── services/
│   ├── hive_service.dart           # Khởi tạo & cung cấp Box Hive
│   ├── excel_service.dart          # Xuất báo cáo Excel .xlsx [MỚI - TV4]
│   └── security_service.dart       # Quản lý mã PIN & xác thực [MỚI - TV5]
├── screens/
│   ├── main_screen.dart            # Scaffold gốc bọc IndexedStack [MỚI - TV1]
│   ├── home_screen.dart            # Tab 1: Sổ thu chi
│   ├── chart_screen.dart           # Tab 2: Biểu đồ
│   ├── add_expense_screen.dart     # Nút giữa (+): Thêm thu/chi/chuyển khoản
│   ├── report_screen.dart          # Tab 3: Báo cáo & Tài khoản
│   ├── profile_screen.dart         # Tab 4: Tôi (Cài đặt, PIN, Danh mục) [MỚI - TV5]
│   ├── search_screen.dart          # Màn hình Tìm kiếm & Lọc [MỚI - TV4]
│   └── budget_manage_screen.dart   # Màn hình Quản lý Ngân sách [MỚI - TV3]
└── widgets/
    ├── custom_keypad.dart          # Bàn phím số tự chế
    └── account_card.dart           # Thẻ hiển thị số dư ví tiền
```

### 3.2. Thiết kế 4 Box Hive lưu trữ NoSQL
1. **`expense_box` (Type 0):** `id`, `title`, `amount`, `category`, `date`, `isIncome`, `accountId`, `toAccountId`, `note`.
2. **`account_box` (Type 1):** `id`, `name`, `type` (Tiền mặt/Ngân hàng/MoMo), `balance`, `iconCode`, `colorValue`.
3. **`budget_box` (Type 2):** `id`, `category`, `amountLimit`, `month`, `year`.
4. **`category_box` (Type 3):** `id`, `name`, `iconCode`, `isIncome`, `isCustom`.

---

# PHẦN 4: KẾ HOẠCH PHÂN CHIA NHIỆM VỤ CHI TIẾT CHO 5 THÀNH VIÊN

### Bảng phân công tổng hợp (RACI Matrix)
| Thành viên | Vai trò | Module phụ trách | File đảm nhiệm |
| :--- | :--- | :--- | :--- |
| **Thành viên 1** *(Trưởng nhóm)* | Team Leader & System Architect | Kiến trúc tổng thể, Refactor Navigation (`IndexedStack`), Quản trị HiveService, Code Review & Tích hợp | `main.dart`, `main_screen.dart`, `hive_service.dart`, `models/expense.dart` |
| **Thành viên 2** | Core Developer | Quản lý Tài khoản / Ví (`Account`) & Nghiệp vụ Chuyển khoản (`Transfer`) | `models/account.dart`, `screens/add_expense_screen.dart`, `screens/report_screen.dart` |
| **Thành viên 3** | Core Developer | Quản lý Ngân sách (`Budget`) & Hệ thống Cảnh báo bội chi trực quan | `models/budget.dart`, `screens/budget_manage_screen.dart`, `screens/report_screen.dart` |
| **Thành viên 4** | Core Developer | Tìm kiếm tức thì, Bộ lọc đa tiêu chí & Xuất Báo cáo Excel (`.xlsx`) | `services/excel_service.dart`, `screens/search_screen.dart`, `screens/home_screen.dart` |
| **Thành viên 5** | Core Developer | Màn hình Cá nhân ("Tôi"), Quản lý Danh mục tùy biến & Khóa mã PIN | `models/category.dart`, `services/security_service.dart`, `screens/profile_screen.dart` |

---

### 4.1. Chi tiết Thành viên 1 (Trưởng nhóm)
* **Mục tiêu:** Tạo khung nền vững chắc, không xung đột code, đảm bảo ứng dụng chuyển màn hình mượt mà không tải lại dữ liệu.
* **Công việc cụ thể:**
  1. Tạo `MainScreen` với `IndexedStack` để giữ trạng thái 4 tab: `HomeScreen`, `ChartScreen`, `ReportScreen`, `ProfileScreen`.
  2. Nâng cấp `HiveService` mở 4 box và đăng ký các TypeAdapter tương ứng.
  3. Cập nhật model `Expense` với các trường phụ trợ: `accountId`, `toAccountId`, `note`.
  4. Quản lý Git repository, chia nhánh cho 4 thành viên và duyệt Pull Request.
* **Code định hướng `MainScreen`:**
```dart
// lib/screens/main_screen.dart
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const ChartScreen(),
    const ReportScreen(),
    const ProfileScreen(), // Do TV5 làm
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 5,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.description, "Trang chủ", 0),
            _buildNavItem(Icons.pie_chart, "Biểu đồ", 1),
            const SizedBox(width: 48), // Chỗ cho nút FAB cộng giữa
            _buildNavItem(Icons.assignment, "Báo cáo", 2),
            _buildNavItem(Icons.person, "Tôi", 3),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFFD740),
        shape: const CircleBorder(),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpenseScreen())),
        child: const Icon(Icons.add, size: 30, color: Colors.black),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? const Color(0xFFFFD740) : Colors.grey),
          Text(label, style: TextStyle(color: isActive ? const Color(0xFFFFD740) : Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}
```

---

### 4.2. Chi tiết Thành viên 2: Quản lý Ví & Chuyển khoản
* **Mục tiêu:** Quản lý dòng tiền đa ví, tự động cân đối số dư khi thu chi hoặc chuyển tiền.
* **Công việc cụ thể:**
  1. Tạo `lib/models/account.dart` và sinh Hive Adapter TypeId = 1.
  2. Khởi tạo 3 ví mẫu khi lần đầu mở app: Tiền mặt, Vietcombank, Ví MoMo.
  3. Hoàn thiện Tab "Chuyển khoản" trong `AddExpenseScreen`: Trừ số dư ví gửi, cộng số dư ví nhận.
  4. Hoàn thiện Tab "Tài khoản" trong `ReportScreen`: Thống kê tổng tài sản và số dư từng ví.
* **Code định hướng `Account` & Logic Chuyển khoản:**
```dart
// lib/models/account.dart
import 'package:hive/hive.dart';
part 'account.g.dart';

@HiveType(typeId: 1)
class Account extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String type; // Tiền mặt / Ngân hàng / MoMo
  @HiveField(3) double balance;
  @HiveField(4) int iconCode;
  @HiveField(5) int colorValue;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.iconCode,
    required this.colorValue,
  });
}

// Logic chuyển khoản
void executeTransfer(Account fromAcc, Account toAcc, double amount, String note) {
  if (fromAcc.balance < amount) return; // Số dư không đủ
  fromAcc.balance -= amount;
  toAcc.balance += amount;
  fromAcc.save();
  toAcc.save();

  // Lưu bản ghi giao dịch
  final expense = Expense(
    title: "Chuyển tiền: ${fromAcc.name} -> ${toAcc.name}",
    amount: amount,
    category: "Chuyển khoản",
    date: DateTime.now(),
    isIncome: false,
    accountId: fromAcc.id,
    toAccountId: toAcc.id,
  );
  HiveService.getBox().add(expense);
}
```

---

### 4.3. Chi tiết Thành viên 3: Quản lý Ngân sách & Cảnh báo
* **Mục tiêu:** Cho phép người dùng giới hạn chi tiêu và cảnh báo trực quan khi chạm trần.
* **Công việc cụ thể:**
  1. Tạo `lib/models/budget.dart` (TypeId = 2).
  2. Tạo màn hình `BudgetManageScreen` cho phép nhập ngân sách theo tháng và theo từng danh mục.
  3. Cập nhật `ReportScreen` đọc dữ liệu động từ `budget_box` thay cho số fix cứng `5,000,000đ`.
  4. Cài đặt 3 cấp màu cảnh báo: Xanh (<70%), Cam (70%-90%), Đỏ (>100% bội chi).
* **Code định hướng Ngân sách:**
```dart
// lib/models/budget.dart
import 'package:hive/hive.dart';
part 'budget.g.dart';

@HiveType(typeId: 2)
class Budget extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String category;
  @HiveField(2) double amountLimit;
  @HiveField(3) int month;
  @HiveField(4) int year;

  Budget({required this.id, required this.category, required this.amountLimit, required this.month, required this.year});
}

Color getBudgetStatusColor(double spent, double limit) {
  if (limit <= 0) return Colors.grey;
  final ratio = spent / limit;
  if (ratio >= 1.0) return Colors.red;    // Đã vượt ngân sách
  if (ratio >= 0.8) return Colors.orange; // Cảnh báo >= 80%
  return Colors.green;                    // An toàn
}
```

---

### 4.4. Chi tiết Thành viên 4: Tìm kiếm & Xuất Excel (.xlsx)
* **Mục tiêu:** Tra cứu giao dịch nhanh chóng và xuất file bảng tính báo cáo tài chính.
* **Công việc cụ thể:**
  1. Tạo `SearchScreen` với ô tìm kiếm tức thì theo từ khóa trong ghi chú hoặc tên danh mục.
  2. Làm BottomSheet lọc: Theo khoảng ngày, theo loại (Chỉ thu / Chỉ chi), theo khoảng tiền.
  3. Tích hợp thư viện `excel` và `share_plus` trong `lib/services/excel_service.dart`.
  4. Xuất file `.xlsx` chuẩn hóa các cột: STT, Ngày, Danh mục, Loại, Số tiền VND, Ghi chú, Dòng tổng cộng.
* **Code định hướng Xuất Excel:**
```dart
// lib/services/excel_service.dart
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class ExcelService {
  static Future<void> exportAndShare(List<Expense> list) async {
    final excel = Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet() ?? 'BaoCao'];
    sheet.appendRow(['STT', 'Ngày', 'Danh mục', 'Loại', 'Số tiền (VNĐ)', 'Ghi chú'].map((h) => TextCellValue(h)).toList());

    final df = DateFormat('dd/MM/yyyy');
    for (int i = 0; i < list.length; i++) {
      final e = list[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(df.format(e.date)),
        TextCellValue(e.category),
        TextCellValue(e.isIncome ? "Thu nhập" : "Chi tiêu"),
        DoubleCellValue(e.amount),
        TextCellValue(e.title),
      ]);
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/BaoCao_${DateTime.now().millisecondsSinceEpoch}.xlsx");
    await file.writeAsBytes(excel.save()!);
    await Share.shareXFiles([XFile(file.path)], text: "Báo cáo thu chi Money Checker");
  }
}
```

---

### 4.5. Chi tiết Thành viên 5: Màn hình "Tôi", Danh mục & Bảo mật PIN
* **Mục tiêu:** Hoàn thiện Tab "Tôi", cho phép tùy biến danh mục và bảo mật ứng dụng bằng mã PIN.
* **Công việc cụ thể:**
  1. Xây dựng giao diện `ProfileScreen` gồm các menu: Quản lý danh mục, Cài đặt mã PIN, Thông tin nhóm.
  2. Tạo module Quản lý Danh mục: Cho phép bấm '+' để tạo danh mục mới, chọn icon và đổi tên.
  3. Tạo `SecurityService` và màn hình `PinLockScreen`: Khóa app bằng mã PIN 4 số bảo vệ thông tin cá nhân.
* **Code định hướng Bảo mật PIN:**
```dart
// lib/services/security_service.dart
import 'package:hive/hive.dart';

class SecurityService {
  static const String box = "settings_box";
  static bool isPinEnabled() => Hive.box(box).get("is_pin_enabled", defaultValue: false);
  static bool verify(String pin) => Hive.box(box).get("pin_code", defaultValue: "") == pin;
  static Future<void> save(String pin) async {
    await Hive.box(box).put("pin_code", pin);
    await Hive.box(box).put("is_pin_enabled", true);
  }
}
```

---

# PHẦN 5: LỘ TRÌNH TRIỂN KHAI THEO SPRINT (4 TUẦN)

| Giai đoạn | Mục tiêu chính | Phân công chi tiết theo thành viên |
| :--- | :--- | :--- |
| **Sprint 1 (Tuần 1)** | Chuẩn hóa Kiến trúc & Core Models | • TV1: Refactor `MainScreen` IndexedStack, mở 4 box Hive.<br>• TV2: Tạo `Account` model, sinh adapter, khởi tạo 3 ví mặc định.<br>• TV3: Tạo `Budget` model, thiết kế khung màn hình Ngân sách.<br>• TV4: Tạo khung `SearchScreen`, gắn nút search vào AppBar.<br>• TV5: Tạo khung `ProfileScreen`, phác thảo UI Quản lý Danh mục. |
| **Sprint 2 (Tuần 2)** | Phát triển Tính năng Nghiệp vụ | • TV1: Code review Sprint 1, hỗ trợ kết nối dữ liệu.<br>• TV2: Hoàn thiện Tab Chuyển khoản trong `AddExpenseScreen`.<br>• TV3: Hoàn thiện màn hình cài đặt ngân sách và thanh tiến độ.<br>• TV4: Hoàn thành bộ lọc đa tiêu chí trong `SearchScreen`.<br>• TV5: Hoàn thiện tính năng Thêm/Sửa/Xóa danh mục tùy chỉnh. |
| **Sprint 3 (Tuần 3)** | Nâng cao Trải nghiệm & Bảo mật | • TV1: Tối ưu UI, chuẩn hóa bảng màu Vàng - Đen Money Manager.<br>• TV2: Hoàn thành Tab Tài khoản trong `ReportScreen`.<br>• TV3: Tích hợp dữ liệu ngân sách động vào `ReportScreen`.<br>• TV4: Hoàn thành tính năng xuất file Excel và chia sẻ.<br>• TV5: Hoàn thành Màn hình khóa mã PIN 4 số. |
| **Sprint 4 (Tuần 4)** | Kiểm thử Toàn diện & Đóng gói | • Cả nhóm: Cross-test chéo tính năng, kiểm tra 0 lỗi analyze.<br>• TV1: Build bản phát hành Release APK cho Android.<br>• Cả nhóm: Hoàn thiện Slide, tổng duyệt thuyết trình và nộp bài. |

---

# PHẦN 6: KỊCH BẢN & NỘI DUNG 15 SLIDE THUYẾT TRÌNH

| Slide | Tiêu đề | Nội dung chính trên Slide | Kịch bản thuyết trình (Speaker Notes) |
| :---: | :--- | :--- | :--- |
| **1** | Bìa báo cáo đồ án | Tên đề tài: Money Checker • Clone Money Manager • Flutter 3.x, Hive NoSQL • Nhóm 5 thành viên. | "Kính thưa Thầy/Cô, hôm nay nhóm 5 chúng em xin báo cáo đề tài đồ án xây dựng ứng dụng quản lý thu chi cá nhân Money Checker." |
| **2** | Tính cấp thiết | Nhu cầu quản lý dòng tiền sinh viên • Hạn chế của app có quảng cáo • Giải pháp Offline-First của nhóm. | "Xuất phát từ thực tế giới trẻ thường chi tiêu mất kiểm soát, nhóm chọn xây dựng ứng dụng quản lý thu chi tức thì, bảo mật và không quảng cáo." |
| **3** | Khảo sát Money Manager | 10M+ lượt tải, 4.8 sao • Bàn phím số tự chế • Quản lý đa ví • Biểu đồ & Xuất Excel. | "Nhóm đã phân tích sâu các luồng người dùng của ứng dụng hàng đầu Money Manager để chọn lọc các tính năng tinh hoa vào đồ án." |
| **4** | Mục tiêu đồ án | Ứng dụng Flutter đa nền tảng • Đạt 85-90% tính năng cốt lõi • Truy xuất Hive dưới 5ms • Trải nghiệm mượt mà. | "Mục tiêu là mang lại trải nghiệm ghi chép tài chính dưới 3 giây, mở app tức thì và làm chủ hoàn toàn dữ liệu cá nhân." |
| **5** | Kiến trúc công nghệ | Flutter 3.38 • Hive NoSQL • fl_chart • IndexedStack Navigation • Kiến trúc 3 tầng phân tách. | "Về công nghệ, nhóm dùng Hive NoSQL thay cho SQLite truyền thống, giúp tốc độ đọc ghi binary nhanh vượt trội và không giật lag." |
| **6** | Thiết kế Cơ sở dữ liệu | 4 Hive Box: `Expense` (Thu/Chi), `Account` (Ví tiền), `Budget` (Ngân sách), `Category` (Danh mục). | "Cơ sở dữ liệu được phân chia thành 4 Box độc lập nhưng liên kết chặt chẽ qua định danh, tự động cập nhật số dư thời gian thực." |
| **7** | Phân công nhiệm vụ | TV1: Trưởng nhóm & Core • TV2: Ví & Chuyển khoản • TV3: Ngân sách • TV4: Tìm kiếm & Excel • TV5: Profile & PIN. | "Nhóm áp dụng mô hình Scrum với 5 vai trò rõ ràng, mỗi thành viên phụ trách một module riêng biệt để tránh xung đột mã nguồn." |
| **8** | Demo 1: Trang chủ & Thu chi | Header màu vàng tổng hợp • Bàn phím ảo thông minh • 16 danh mục mẫu • Chọn ngày tháng linh hoạt. | "Tại màn hình Trang chủ, người dùng nắm bắt số dư tức thì và có thể ghi chép chi tiêu cực nhanh qua bàn phím số tự chế." |
| **9** | Demo 2: Đa ví & Chuyển khoản (TV2) | Quản lý Tiền mặt, Ngân hàng, MoMo • Chuyển tiền tự động cân đối số dư • Báo cáo tổng tài sản ròng. | "Module của TV2 cho phép phân chia tài sản vào nhiều ví và thực hiện chuyển tiền giữa các tài khoản một cách chuẩn xác." |
| **10** | Demo 3: Ngân sách & Cảnh báo (TV3) | Thiết lập hạn mức danh mục • 3 cấp màu cảnh báo: Xanh (An toàn), Cam (Chú ý), Đỏ (Bội chi). | "Module Ngân sách của TV3 đóng vai trò trợ lý nhắc nhở, tự động đổi màu cảnh báo khi chi tiêu sắp vượt ngưỡng." |
| **11** | Demo 4: Biểu đồ & Phân tích | Biểu đồ tròn Donut Chart (`fl_chart`) • Xem theo Tuần/Tháng/Năm • Tỷ trọng danh mục chi tiêu. | "Biểu đồ tròn trực quan giúp người dùng nhận ra ngay danh mục nào đang tiêu tốn nhiều tiền nhất để kịp thời điều chỉnh." |
| **12** | Demo 5: Tìm kiếm & Xuất Excel (TV4) | Tìm kiếm tức thì theo ghi chú • Lọc đa tiêu chí • Xuất file `.xlsx` chuẩn format tiền tệ VND. | "Tính năng xuất Excel của TV4 hỗ trợ kết xuất báo cáo chuẩn xác, có thể gửi ngay qua Zalo, Email hoặc in ra giấy." |
| **13** | Demo 6: Profile & Khóa PIN (TV5) | Tự do thêm/sửa/xóa danh mục • Khóa mã PIN 4 số • Bảo mật tuyệt đối dữ liệu tài chính cá nhân. | "TV5 mang đến sự an tâm tối đa với tính năng khóa mã PIN và khả năng cá nhân hóa danh mục theo thói quen của người dùng." |
| **14** | Đánh giá chất lượng kỹ thuật | `flutter analyze` 0 lỗi • `flutter test` 100% pass • Chuyển tab tức thì với `IndexedStack`. | "Toàn bộ mã nguồn đạt chuẩn phân tích tĩnh của Flutter, các bài kiểm thử tự động đều vượt qua với kết quả tuyệt đối." |
| **15** | Kết luận & Q&A | Hoàn thành đúng hạn • Hướng phát triển: Sync Cloud, Quét hóa đơn OCR • Lời cảm ơn Hội đồng Giảng viên. | "Chúng em xin chân thành cảm ơn sự hướng dẫn của Quý Thầy/Cô và rất mong nhận được những góp ý quý báu từ Hội đồng." |

---

# PHẦN 7: HƯỚNG DẪN CÀI ĐẶT, CHẠY & ĐÓNG GÓI BÀI NỘP

### 7.1. Các lệnh terminal thường dùng
```bash
# 1. Tải gói thư viện
flutter pub get

# 2. Sinh mã TypeAdapter cho các Hive Model mới
dart run build_runner build --delete-conflicting-outputs

# 3. Phân tích mã nguồn
flutter analyze

# 4. Chạy kiểm thử tự động
flutter test

# 5. Chạy trên máy ảo/điện thoại Android
flutter run

# 6. Chạy trên trình duyệt Google Chrome
flutter run -d chrome

# 7. Chạy trên máy tính Windows
flutter run -d windows

# 8. Đóng gói file cài đặt Release APK nộp bài
flutter build apk --release
```

### 7.2. Hướng dẫn đóng gói sản phẩm nộp Hội đồng
1. **Mã nguồn:** Toàn bộ thư mục `money_checker` (xóa thư mục `build/` và `.dart_tool/` trước khi nén zip).
2. **File cài đặt di động:** File APK sau khi build tại `build/app/outputs/flutter-apk/app-release.apk`.
3. **Báo cáo đồ án:** File `BAO_CAO_DO_AN_MONEY_CHECKER.docx` (mở bằng Microsoft Word hoặc in ra giấy) hoặc file `BAO_CAO_DO_AN_MONEY_CHECKER.md` (đọc trực tiếp trong VS Code).
4. **Slide thuyết trình:** Dựa trên cấu trúc 15 Slide ở Phần 6 để xuất ra file trình chiếu Powerpoint (.pptx).
