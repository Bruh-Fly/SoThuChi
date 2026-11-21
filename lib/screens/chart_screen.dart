import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import '../services/budget_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../utils/ui_helpers.dart';
import 'home_screen.dart';
import 'report_screen.dart';
import 'add_expense_screen.dart';
import 'profile_screen.dart';

enum _Mode { week, month, year, range }

// Màn hình Biểu đồ  menu Tuần/Tháng/Năm/Thời gian dải kỳ cuộn ngang · donut + legend · danh sách danh mục
class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  static const Color _yellow = CategoryStyle.primaryYellow;
  static const int _maxLegend = 5; // 4 danh mục lớn nhất + "Khác"
  static const int _maxPeriods = 60;

  bool _isIncome = false; // false: Chi tiêu, true: Thu nhập
  _Mode _mode = _Mode.month;
  DateTime _selected = _startOf(_Mode.month, DateTime.now());
  DateTimeRange? _range; // dùng khi _mode == range

  // Tính kỳ thời gian
  // Chuẩn hóa thời gian về 00:00:00 của ngày (bỏ giờ, phút, giây để so sánh ngày chính xác)
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  // Lấy mốc thời gian bắt đầu của một chu kỳ
  static DateTime _startOf(_Mode m, DateTime d) {
    switch (m) {
      // Kỳ tuần: lùi lại số ngày bằng (thứ hiện tại - 1) để về đúng 00:00:00 thứ Hai
      case _Mode.week:
        return DateTime(d.year, d.month, d.day - (d.weekday - 1)); // thứ Hai

      // Kỳ năm: trả về ngày 01/01 của năm đó lúc 00:00:00
      case _Mode.year:
        return DateTime(d.year);

      // Mặc định kỳ tháng trả về ngày 01 của tháng đó lúc 00:00:00
      default:
        return DateTime(d.year, d.month);
    }
  }

  // Ngày cuối (bao gồm) của kỳ bắt đầu từ [s]
  static DateTime _endOf(_Mode m, DateTime s) {
    switch (m) {
      // Kỳ tuần: từ thứ Hai [s] cộng thêm 6 ngày để ra Chủ Nhật cuối tuần
      case _Mode.week:
        return DateTime(s.year, s.month, s.day + 6);

      // Kỳ năm: ngày cuối cùng luôn cố định là ngày 31 tháng 12
      case _Mode.year:
        return DateTime(s.year, 12, 31);

      // Mặc định kỳ tháng ngày 0 của tháng kế tiếp chính là ngày cuối cùng của tháng hiện tại
      default:
        return DateTime(s.year, s.month + 1, 0);
    }
  }

  // Dịch chuyển mốc thời gian [s] tới hoặc lui theo số bước [step]
  static DateTime _shift(_Mode m, DateTime s, int step) {
    switch (m) {
      // Kỳ tuần: dịch chuyển theo bội số của 7 ngày (step = -1 lùi 1 tuần, step = 1 tiến 1 tuần)
      case _Mode.week:
        return DateTime(s.year, s.month, s.day + 7 * step);

      // Kỳ năm: cộng hoặc trừ trực tiếp số năm tương ứng với [step]
      case _Mode.year:
        return DateTime(s.year + step);

      // Mặc định kỳ tháng cộng hoặc trừ số tháng (Dart tự xử lý chuyển năm khi qua tháng 12 hoặc lùi trước tháng 1)
      default:
        return DateTime(s.year, s.month + step);
    }
  }

  // Số tuần theo chuẩn ISO-8601 đúng cả với các ngày đầu/cuối năm
  static int _isoWeek(DateTime d) {
    // 1. Chuẩn hóa về 00:00:00 UTC để triệt tiêu sai số giờ
    final date = DateTime.utc(d.year, d.month, d.day);

    // 2. Tìm ngày Thứ Năm của tuần hiện tại (chuẩn ISO quy định thứ Năm thuộc năm nào thì tuần đó thuộc về năm đó)
    final thursday = date.add(Duration(days: 4 - date.weekday));

    // 3. Lấy mốc ngày 01/01 theo năm của ngày Thứ Năm vừa tìm được
    final jan1 = DateTime.utc(thursday.year, 1, 1);

    // 4. Lấy khoảng cách ngày chia nguyên cho 7 rồi cộng 1 để ra số thứ tự tuần
    return thursday.difference(jan1).inDays ~/ 7 + 1;
  }

  // Danh sách kỳ, MỚI NHẤT ĐẦU TIÊN ListView reverse nên kỳ mới nhất nằm bên phải
  List<DateTime> _periods(List<Expense> all) {
    // Nếu đang chọn chế độ khoảng thời gian tùy chỉnh thì không tạo danh sách kỳ định sẵn
    if (_mode == _Mode.range) return const [];

    // Lấy thời điểm bắt đầu của kỳ hiện tại, dựa trên chế độ đang chọn và ngày giờ hiện tại
    final cur = _startOf(_mode, DateTime.now());

    // Khởi tạo mốc kỳ cũ nhất: lùi 2 kỳ nếu thống kê theo năm, hoặc lùi 3 kỳ với chế độ khác
    var first = _shift(_mode, cur, _mode == _Mode.year ? -2 : -3);

    // Khởi tạo mốc kỳ mới nhất bằng kỳ hiện tại
    var last = cur;

    // Duyệt qua toàn bộ khoản chi để kiểm tra dữ liệu có nằm ngoài khoảng kỳ ban đầu hay kh
    for (final e in all) {
      final s = _startOf(_mode, e.date);

      // Nếu khoản chi thuộc kỳ cũ hơn mốc đầu tiên, cập nhật mốc kỳ cũ
      if (s.isBefore(first)) first = s;

      // Nếu khoản chi thuộc kỳ mới hơn mốc cuối cùng, cập nhật mốc kỳ mới nhất
      if (s.isAfter(last)) last = s;
    }

    // Tạo danh sách rỗng để lưu các kỳ thời gian theo thứ tự mới nhất đến cũ nhấ
    final result = <DateTime>[];

    // Bắt đầu tạo danh sách từ kỳ mới nhất đã xác định
    var p = last;

    // Tiếp tục khi kỳ hiện tại chưa cũ hơn mốc đầu tiên và số kỳ chưa vượt giới hạn tối đa
    while (!p.isBefore(first) && result.length < _maxPeriods) {
      // Thêm kỳ hiện tại vào danh sách kết quả
      result.add(p);

      // Lùi về kỳ liền trước theo chế độ đang chọn, chẳng hạn tháng trước hoặc năm trước
      p = _shift(_mode, p, -1);
    }

    // Trả về danh sách kỳ theo thứ tự mới nhất trước, cũ nhất sau
    return result;
  }

  // Tạo tên hiển thị cho kỳ thống kê, ví dụ: "Tuần này", "Tháng trước", "2025".
  String _periodLabel(DateTime p) {
    // Lấy thời điểm bắt đầu của kỳ hiện tại theo chế độ đang chọn.
    final cur = _startOf(_mode, DateTime.now());

    // Lấy thời điểm bắt đầu của kỳ ngay trước kỳ hiện tại.
    final prev = _shift(_mode, cur, -1);

    // Chọn cách đặt tên kỳ dựa trên chế độ thống kê.
    switch (_mode) {
      case _Mode.week:
        // Nếu kỳ đang xét là tuần hiện tại thì hiển thị "Tuần này".
        if (p == cur) return 'Tuần này';

        // Nếu kỳ đang xét là tuần liền trước thì hiển thị "Tuần trước".
        if (p == prev) return 'Tuần trước';

        // Với các tuần khác, hiển thị số tuần theo quy ước ISO.
        return 'Tuần ${_isoWeek(p)}';

      case _Mode.year:
        // Nếu kỳ đang xét là năm hiện tại thì hiển thị "Năm nay".
        if (p == cur) return 'Năm nay';

        // Nếu kỳ đang xét là năm liền trước thì hiển thị "Năm ngoái".
        if (p == prev) return 'Năm ngoái';

        // Với các năm khác, hiển thị số năm, ví dụ "2024".
        return '${p.year}';

      default:
        // Với chế độ tháng, hiển thị "Tháng này" nếu là tháng hiện tại.
        if (p == cur) return 'Tháng này';

        // Với chế độ tháng, hiển thị "Tháng trước" nếu là tháng liền trước.
        if (p == prev) return 'Tháng trước';

        // Với các tháng khác, hiển thị tháng và năm, ví dụ "thg 8 2025".
        return 'thg ${p.month} ${p.year}';
    }
  }

  // Tạo chuỗi biểu thị khoảng ngày, ví dụ "1 thg 10 - 24 thg 10".
  String _rangeText(DateTime s, DateTime e) =>
      '${s.day} thg ${s.month} - ${e.day} thg ${e.month}';

  // Định dạng một ngày thành chuỗi có ngày, tháng và năm, ví dụ "24 thg 10, 2026".
  String _fmtDate(DateTime d) => '${d.day} thg ${d.month}, ${d.year}';

  // Lọc danh sách giao dịch theo loại thu/chi và khoảng thời gian được chọn.
  List<Expense> _filter(List<Expense> all) {
    // Khai báo biến ngày bắt đầu của khoảng lọc.
    final DateTime s;

    // Khai báo biến ngày kết thúc của khoảng lọc.
    final DateTime e;

    // Nếu đang chọn khoảng thời gian tùy chỉnh và đã có khoảng ngày hợp lệ.
    if (_mode == _Mode.range && _range != null) {
      // Đưa ngày bắt đầu về đầu ngày để so sánh theo ngày, không phụ thuộc giờ.
      s = _day(_range!.start);

      // Đưa ngày kết thúc về đầu ngày để so sánh theo ngày, không phụ thuộc giờ.
      e = _day(_range!.end);
    } else {
      // Với chế độ tuần, tháng hoặc năm, dùng kỳ đang được chọn làm ngày bắt đầu.
      s = _selected;

      // Tính thời điểm kết thúc của kỳ đang chọn, ví dụ cuối tháng hoặc cuối năm.
      e = _endOf(_mode, _selected);
    }

    // Lọc từng giao dịch và chỉ giữ lại những giao dịch thỏa mãn điều kiện.
    return all.where((x) {
      // Loại bỏ giao dịch nếu không cùng loại với chế độ đang xem (thu hoặc chi).
      if (x.isTransfer) return false;
      if (x.isIncome != _isIncome) return false;

      // Chuẩn hóa ngày giao dịch về đầu ngày trước khi so sánh.
      final d = _day(x.date);

      // Chỉ giữ giao dịch nằm trong khoảng từ s đến e, bao gồm cả hai đầu.
      return !d.isBefore(s) && !d.isAfter(e);
    }).toList(); // Chuyển kết quả lọc thành List<Expense>.
  }

  // Gom nhóm theo danh mục (quy đổi về tiền tệ chính), sắp xếp giảm dần
  List<MapEntry<String, double>> _group(List<Expense> items) {
    final primary = CurrencyService.primaryCurrency;
    final map = <String, double>{};
    for (final e in items) {
      final key = BudgetService.categoryOf(e);
      final converted = CurrencyService.toPrimary(
        e.amount,
        from: e.accountCurrencyCode,
      );
      map[key] = CurrencyService.add(map[key] ?? 0, converted, primary);
    }
    return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  // Donut/legend: top (_maxLegend-1) + "Khác" nếu có nhiều danh mục
  List<MapEntry<String, double>> _legendEntries(
    List<MapEntry<String, double>> sorted,
  ) {
    if (sorted.length <= _maxLegend) return sorted;
    final top = sorted.take(_maxLegend - 1).toList();
    final other = sorted.skip(_maxLegend - 1).fold(0.0, (s, e) => s + e.value);
    return [...top, MapEntry(CategoryStyle.otherName, other)];
  }

  //  Chọn chế độ xem
  Future<void> _onPickMode(String v) async {
    if (v == 'range') {
      final r = await _showRangeDialog();
      if (r != null) {
        setState(() {
          _mode = _Mode.range;
          _range = r;
        });
      }
      return;
    }
    final m = {
      'week': _Mode.week,
      'month': _Mode.month,
      'year': _Mode.year,
    }[v]!;
    setState(() {
      _mode = m;
      _selected = _startOf(m, DateTime.now());
    });
  }

  // Mở hộp thoại chọn khoảng ngày và trả về DateTimeRange, hoặc null nếu người dùng hủy.
  Future<DateTimeRange?> _showRangeDialog() {
    // Lấy ngày giờ hiện tại của thiết bị.
    final now = DateTime.now();

    // Lấy ngày bắt đầu đã chọn trước đó, nếu chưa có thì mặc định là ngày đầu tháng hiện tại.
    var start = _range?.start ?? DateTime(now.year, now.month, 1);

    // Lấy ngày kết thúc đã chọn trước đó, nếu chưa có thì mặc định là ngày cuối tháng hiện tại.
    var end = _range?.end ?? DateTime(now.year, now.month + 1, 0);

    // Hiển thị hộp thoại và nhận kết quả kiểu DateTimeRange khi hộp thoại đóng.
    return showDialog<DateTimeRange>(
      // Xác định vị trí trong cây Widget nơi hộp thoại được mở.
      context: context,

      // Tạo giao diện hộp thoại bằng StatefulBuilder để có thể cập nhật trạng thái bên trong.
      builder: (ctx) => StatefulBuilder(
        // ctx là BuildContext của phần hộp thoại, setD dùng để cập nhật giao diện bên trong nó.
        builder: (ctx, setD) {
          // Tạo hàm chọn ngày: isStart = true thì chọn ngày bắt đầu, false thì chọn ngày kết thúc.
          Future<void> pick(bool isStart) async {
            // Mở bộ chọn ngày và chờ người dùng chọn hoặc hủy.
            final d = await showDatePicker(
              // Sử dụng context của hộp thoại hiện tại để mở bộ chọn ngày.
              context: ctx,

              // Hiển thị ngày bắt đầu hoặc ngày kết thúc hiện tại làm ngày được chọn ban đầu.
              initialDate: isStart ? start : end,

              // Không cho phép chọn ngày trước ngày 01/01/2000.
              firstDate: DateTime(2000),

              // Không cho phép chọn ngày sau ngày 31/12/2100.
              lastDate: DateTime(2100),
            );

            // Nếu người dùng hủy bộ chọn ngày, d sẽ là null và hàm kết thúc tại đây.
            if (d == null) return;

            // Cập nhật trạng thái để giao diện hộp thoại hiển thị ngày mới.
            setD(() {
              // Kiểm tra xem người dùng đang chọn ngày bắt đầu hay ngày kết thúc.
              if (isStart) {
                // Lưu ngày vừa chọn làm ngày bắt đầu.
                start = d;

                // Nếu ngày kết thúc cũ sớm hơn ngày bắt đầu mới thì đưa ngày kết thúc lên bằng ngày bắt đầu.
                if (end.isBefore(start)) end = start;
              } else {
                // Lưu ngày vừa chọn làm ngày kết thúc.
                end = d;

                // Nếu ngày kết thúc mới sớm hơn ngày bắt đầu thì đưa ngày bắt đầu lùi về bằng ngày kết thúc.
                if (end.isBefore(start)) start = end;
              }
            });
          }

          // Tạo một hàng có thể nhấn để chọn ngày, gồm nhãn, ngày hiện tại và biểu tượng mũi tên.
          Widget row(String label, DateTime v, bool isStart) => InkWell(
            // Khi nhấn vào hàng, gọi hàm pick với loại ngày tương ứng.
            onTap: () => pick(isStart),

            // Tạo khoảng đệm để nội dung không sát mép hàng.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),

              // Sắp xếp nhãn, ngày và biểu tượng theo chiều ngang.
              child: Row(
                children: [
                  // Cho phép nhãn chiếm phần không gian còn lại của hàng.
                  Expanded(
                    child: Text(
                      // Hiển thị nhãn, ví dụ "Thời gian bắt đầu".
                      label,

                      // Thiết lập cỡ chữ, độ đậm và màu sắc của nhãn.
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: T4.text,
                      ),
                    ),
                  ),

                  // Hiển thị ngày đang chọn theo định dạng do hàm _fmtDate quy định.
                  Text(
                    _fmtDate(v),
                    style: TextStyle(fontSize: 16, color: T4.sub),
                  ),

                  // Hiển thị mũi tên để người dùng biết hàng này có thể nhấn.
                  Icon(Icons.chevron_right, color: T4.sub),
                ],
              ),
            ),
          );

          // Tạo hộp thoại với màu nền và hình dạng tùy chỉnh.
          return Dialog(
            // Lấy màu nền hộp thoại từ bộ màu giao diện T4.
            backgroundColor: T4.card,

            // Bo tròn bốn góc hộp thoại với bán kính 16.
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            // Tạo khoảng đệm xung quanh nội dung hộp thoại.
            child: Padding(
              padding: const EdgeInsets.all(12),

              // Sắp xếp các hàng và nút theo chiều dọc.
              child: Column(
                // Chỉ chiếm chiều cao cần thiết cho nội dung thay vì kéo dài toàn màn hình.
                mainAxisSize: MainAxisSize.min,

                children: [
                  // Hiển thị hàng chọn ngày bắt đầu.
                  row('Thời gian bắt đầu', start, true),

                  // Kẻ đường phân cách giữa hai hàng chọn ngày.
                  Divider(height: 1, color: T4.line),

                  // Hiển thị hàng chọn ngày kết thúc.
                  row('Thời gian kết thúc', end, false),

                  // Kẻ đường phân cách trước các nút hành động.
                  Divider(height: 1, color: T4.line),

                  // Tạo một khoảng trống nhỏ trước hai nút.
                  const SizedBox(height: 8),

                  // Sắp xếp hai nút Hủy và Xác nhận theo chiều ngang.
                  Row(
                    children: [
                      // Chia phần không gian cho nút Hủy.
                      Expanded(
                        child: TextButton(
                          // Đóng hộp thoại mà không truyền khoảng ngày về nơi gọi hàm.
                          onPressed: () => Navigator.pop(ctx),

                          // Hiển thị nội dung nút Hủy.
                          child: Text(
                            'Hủy',
                            style: TextStyle(fontSize: 17, color: T4.text),
                          ),
                        ),
                      ),

                      // Chia phần không gian cho nút Xác nhận.
                      Expanded(
                        child: TextButton(
                          // Đóng hộp thoại và gửi khoảng ngày đã chọn về nơi gọi hàm.
                          onPressed: () => Navigator.pop(
                            ctx,
                            DateTimeRange(start: start, end: end),
                          ),

                          // Hiển thị nội dung nút Xác nhận.
                          child: Text(
                            'Xác nhận',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: T4.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _modeMenu() {
    PopupMenuItem<String> item(String v, String label, bool on) =>
        PopupMenuItem(
          value: v,
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 17)),
              ),
              if (on) const Icon(Icons.check, color: _yellow),
            ],
          ),
        );
    return PopupMenuButton<String>(
      icon: Icon(Icons.calendar_month_outlined, color: T4.text, size: 28),
      onSelected: _onPickMode,
      itemBuilder: (_) => [
        item('week', 'Tuần', _mode == _Mode.week),
        item('month', 'Tháng', _mode == _Mode.month),
        item('year', 'Năm', _mode == _Mode.year),
        item('range', 'Thời gian', _mode == _Mode.range),
      ],
    );
  }

  // Build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T4.bg,
      body: Column(
        children: [
          T4Header(
            labels: const ['Chi tiêu', 'Thu nhập'],
            index: _isIncome ? 1 : 0,
            onChanged: (i) => setState(() => _isIncome = i == 1),
            trailing: _modeMenu(),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: HiveService.getBox().listenable(),
              builder: (context, Box<Expense> box, _) {
                final all = box.values.toList().cast<Expense>();
                final periods = _periods(all);
                final filtered = _filter(all);
                final sorted = _group(filtered);
                final total = sorted.fold(0.0, (s, e) => s + e.value);
                return Column(
                  children: [
                    _buildPeriodTabs(periods),
                    Expanded(
                      child: filtered.isEmpty
                          ? _buildEmpty()
                          : _buildContent(sorted, total),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, _, _) => const AddExpenseScreen(),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        ),
        backgroundColor: _yellow,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, size: 32, color: Colors.black87),
      ),
    );
  }

  // Dải kỳ thời gian cuộn ngang
  Widget _buildPeriodTabs(List<DateTime> periods) {
    Widget tab(String label, bool sel, {String? sub, VoidCallback? onTap}) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: sel ? _yellow : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                    color: sel ? T4.text : T4.sub,
                  ),
                ),
                if (sub != null)
                  Text(sub, style: TextStyle(fontSize: 12, color: T4.sub)),
              ],
            ),
          ),
        );

    final Widget child;
    if (_mode == _Mode.range && _range != null) {
      child = Row(
        children: [
          Expanded(
            child: tab(
              '${_fmtDate(_range!.start)}  →  ${_fmtDate(_range!.end)}',
              true,
            ),
          ),
        ],
      );
    } else {
      child = ListView.builder(
        scrollDirection: Axis.horizontal,
        reverse: true, // kỳ mới nhất (index 0) nằm sát bên phải
        itemCount: periods.length,
        itemBuilder: (context, i) {
          final p = periods[i];
          final sel = p == _selected;
          return tab(
            _periodLabel(p),
            sel,
            sub: sel && _mode == _Mode.week
                ? _rangeText(p, _endOf(_Mode.week, p))
                : null,
            onTap: () => setState(() => _selected = p),
          );
        },
      );
    }
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: T4.bg,
        border: Border(bottom: BorderSide(color: T4.line)),
      ),
      child: child,
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.pie_chart_outline, size: 72, color: T4.line),
          const SizedBox(height: 12),
          Text(
            'Không có dữ liệu ${_isIncome ? 'thu nhập' : 'chi tiêu'}\ntrong kỳ này',
            textAlign: TextAlign.center,
            style: TextStyle(color: T4.sub, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // Donut + legend + danh sách
  Widget _buildContent(List<MapEntry<String, double>> sorted, double total) {
    final legend = _legendEntries(sorted);
    final maxValue = sorted.first.value;

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Row(
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 52,
                          startDegreeOffset: -90,
                          sections: [
                            for (var i = 0; i < legend.length; i++)
                              PieChartSectionData(
                                color: CategoryStyle.donutColor(i),
                                value: legend[i].value,
                                radius: 26,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: FittedBox(
                          child: Text(
                            CurrencyService.formatCompact(total),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: T4.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < legend.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: T4.bg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: CategoryStyle.donutColor(i),
                                    width: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  legend[i].key,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: T4.text,
                                  ),
                                ),
                              ),
                              Text(
                                fmtPercent(legend[i].value / total * 100),
                                style: TextStyle(fontSize: 16, color: T4.text),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: T4.line),
          for (final e in sorted) _buildCategoryRow(e, total, maxValue),
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(
    MapEntry<String, double> e,
    double total,
    double maxValue,
  ) {
    final color = CategoryStyle.colorOf(e.key);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: T4.line)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: color,
            child: Icon(
              CategoryStyle.iconOf(e.key),
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        e.key,
                        style: TextStyle(fontSize: 19, color: T4.text),
                      ),
                    ),
                    Text(
                      CurrencyService.format(e.value),
                      style: TextStyle(fontSize: 18, color: T4.text),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, cons) {
                    final avail = math.max(0.0, cons.maxWidth - 68);
                    final barW = math.max(10.0, avail * e.value / maxValue);
                    return Row(
                      children: [
                        Container(
                          width: barW,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          fmtPercent(e.value / total * 100),
                          style: TextStyle(fontSize: 14, color: T4.sub),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 5,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.description, 'Trang chủ', false, () {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, _, _) => const HomeScreen(),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );
            }),
            _navItem(Icons.pie_chart_outline, 'Biểu đồ', true, () {}),
            const SizedBox(width: 40),
            _navItem(Icons.assignment, 'Báo cáo', false, () {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, _, _) => const ReportScreen(),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );
            }),
            _navItem(Icons.person_outline, 'Tôi', false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? _yellow : Colors.grey, size: 24),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? _yellow : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
