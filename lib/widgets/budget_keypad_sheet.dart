import 'package:flutter/material.dart';
import '../utils/ui_helpers.dart';

// Bàn phím số nhập ngân sách. Trả về số tiền, hoặc null nếu đóng
// Mở bàn phím nhập ngân sách
Future<double?> showBudgetKeypad(
  BuildContext context, {
  required String title,
  double initial = 0,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: T4.bg,
    builder: (_) => _Keypad(title: title, initial: initial),
  );
}

// Widget đại diện cho bàn phím nhập ngân sách
class _Keypad extends StatefulWidget {
  final String title;
  final double initial;

  // Constructor nhận tiêu đề và số tiền ban đầu dưới dạng tham số bắt buộc
  const _Keypad({required this.title, required this.initial});

  @override
  State<_Keypad> createState() => _KeypadState();
}

// Quản lý trạng thái và giao diện có thể thay đổi của bàn phím
class _KeypadState extends State<_Keypad> {
  // Khởi tạo chuỗi chữ số từ số tiền ban đầu đã làm tròn, hoặc chuỗi rỗng nếu số tiền không lớn hơn 0
  late String digits = widget.initial > 0
      ? widget.initial.round().toString()
      : '';

  // Xử lý khi người dùng nhấn một phím số hoặc phím "000".
  void _press(String k) {
    // Không cho nhập thêm nếu tổng số ký tự sau khi nhấn vượt quá 12.
    if (digits.length + k.length > 12) return;

    // Không cho nhập 0 hoặc 000 làm chữ số đầu tiên khi chuỗi đang rỗng.
    if (digits.isEmpty && (k == '0' || k == '000')) return;

    // Nối chữ số vừa nhấn vào cuối chuỗi và yêu cầu Flutter cập nhật giao diện.
    setState(() => digits += k);
  }

  // Xóa một ký tự ở cuối chuỗi chữ số.
  void _back() {
    // Chỉ xóa khi chuỗi có ít nhất một ký tự.
    if (digits.isNotEmpty) {
      // Giữ lại toàn bộ ký tự ngoại trừ ký tự cuối cùng rồi cập nhật giao diện.
      setState(() => digits = digits.substring(0, digits.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget key(Widget child, VoidCallback? onTap, {Color? bg}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: bg ?? T4.key,
          borderRadius: BorderRadius.circular(4),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(height: 54, child: Center(child: child)),
          ),
        ),
      ),
    );

    Widget nk(String k) => key(
      Text(k, style: TextStyle(fontSize: 26, color: T4.text)),
      () => _press(k),
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          12 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: T4.text,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 56,
              width: double.infinity,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: T4.key,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: T4.yellow.withValues(alpha: 0.5)),
              ),
              child: Text(
                digits.isEmpty ? '0' : fmtMoney(double.parse(digits)),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: T4.text,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                nk('7'),
                nk('8'),
                nk('9'),
                key(
                  Icon(Icons.arrow_drop_down, color: T4.text, size: 32),
                  () => Navigator.pop(context),
                ),
              ],
            ),
            Row(
              children: [
                nk('4'),
                nk('5'),
                nk('6'),
                key(
                  Icon(Icons.delete_outline, color: T4.text),
                  () => setState(() => digits = ''),
                ),
              ],
            ),
            Row(
              children: [
                nk('1'),
                nk('2'),
                nk('3'),
                key(const SizedBox(), null),
              ],
            ),
            Row(
              children: [
                nk('000'),
                nk('0'),
                key(Icon(Icons.backspace_outlined, color: T4.text), _back),
                key(
                  const Icon(Icons.check_circle_outline, color: Colors.black),
                  () => Navigator.pop(
                    context,
                    digits.isEmpty ? 0.0 : double.parse(digits),
                  ),
                  bg: T4.yellow,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
