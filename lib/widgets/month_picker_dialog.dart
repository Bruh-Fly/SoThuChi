import 'package:flutter/material.dart';
import '../utils/ui_helpers.dart';

// Hộp thoại chọn tháng/năm. Trả về DateTime(năm, tháng) hoặc null nếu Hủy
Future<DateTime?> showMonthPickerDialog(BuildContext context,
    {required int month, required int year}) {

  // Hiển thị hộp thoại và khai báo kiểu dữ liệu kết quả trả về là DateTime
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _MonthPickerDialog(month: month, year: year),
  );
}

// Widget đại diện cho hộp thoại chọn tháng và năm
class _MonthPickerDialog extends StatefulWidget {
  final int month;
  final int year;
  // Constructor yêu cầu truyền tháng và năm ban đầu
  const _MonthPickerDialog({required this.month, required this.year});

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

// Quản lý trạng thái và giao diện của hộp thoại chọn tháng/năm
class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int m = widget.month;
  late int y = widget.year;

  @override
  Widget build(BuildContext context) {
    final nowYear = DateTime.now().year;
    return Dialog(
      backgroundColor: T4.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('tháng $m năm $y',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: T4.text)),
            const SizedBox(height: 12),
            Row(
              children: [
                PopupMenuButton<int>(
                  onSelected: (v) => setState(() => y = v),
                  itemBuilder: (_) => [
                    for (var i = nowYear - 10; i <= nowYear + 5; i++)
                      PopupMenuItem(value: i, child: Text('$i')),
                  ],
                  child: Row(children: [
                    Text('$y', style: TextStyle(fontSize: 17, color: T4.sub)),
                    Icon(Icons.arrow_drop_down, color: T4.sub),
                  ]),
                ),
                const Spacer(),
                IconButton(
                    icon: Icon(Icons.chevron_left, color: T4.text),
                    onPressed: () => setState(() => y--)),
                IconButton(
                    icon: Icon(Icons.chevron_right, color: T4.text),
                    onPressed: () => setState(() => y++)),
              ],
            ),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              childAspectRatio: 1.5,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 1; i <= 12; i++)
                  GestureDetector(
                    onTap: () => setState(() => m = i),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: i == m ? T4.yellow : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Thg $i',
                            style: TextStyle(
                                fontSize: 16, color: i == m ? Colors.black : T4.text)),
                      ),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Hủy',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: T4.text)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, DateTime(y, m)),
                    child: Text('Xác nhận',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: T4.text)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
