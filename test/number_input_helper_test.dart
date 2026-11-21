import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/utils/number_input_helper.dart';

void main() {
  group('formatEditableAmount (A-01)', () {
    test('giữ nguyên số nguyên không thêm .0', () {
      expect(formatEditableAmount(0), '0');
      expect(formatEditableAmount(100.0), '100');
      expect(formatEditableAmount(150000), '150000');
    });

    test('giữ nguyên phần thập phân không cắt sang int', () {
      expect(formatEditableAmount(12.5), '12.5');
      expect(formatEditableAmount(12.50), '12.5');
      expect(formatEditableAmount(0.75), '0.75');
      expect(formatEditableAmount(99.99), '99.99');
    });
  });

  group('parseEditableAmount (A-10)', () {
    test('không nhân 10 khi parse 100.0 hoặc 12.5', () {
      expect(parseEditableAmount('100.0'), 100.0);
      expect(parseEditableAmount('12.5'), 12.5);
      expect(parseEditableAmount('12.50'), 12.5);
      expect(parseEditableAmount('0.125'), 0.125);
    });

    test('hỗ trợ dấu phân tách hàng nghìn và thập phân kiểu Việt và Mỹ', () {
      expect(parseEditableAmount('1.000.000'), 1000000.0);
      expect(parseEditableAmount('1,000,000'), 1000000.0);
      expect(parseEditableAmount('1.000'), 1000.0);
      expect(parseEditableAmount('1,234.56'), 1234.56);
      expect(parseEditableAmount('1.234,56'), 1234.56);
      expect(parseEditableAmount('12,5'), 12.5);
    });

    test('xử lý số âm và chuỗi rỗng/không hợp lệ', () {
      expect(parseEditableAmount('-50.25'), -50.25);
      expect(parseEditableAmount(''), isNull);
      expect(parseEditableAmount('abc'), isNull);
    });
  });

  group('applyKeypadInput (nhập thập phân theo decimalDigits)', () {
    test('VND (0 chữ số lẻ) chặn dấu chấm thập phân', () {
      expect(applyKeypadInput('12', '.', maxDecimals: 0), '12');
      expect(applyKeypadInput('12', '000', maxDecimals: 0), '12000');
    });

    test('USD (2 chữ số lẻ) cho phép tối đa 2 chữ số sau dấu chấm', () {
      var s = '0';
      for (final k in ['1', '2', '.', '5', '6', '7']) {
        s = applyKeypadInput(s, k, maxDecimals: 2);
      }
      expect(s, '12.56');
      // Không cho nhập dấu chấm thứ hai
      expect(applyKeypadInput('12.5', '.', maxDecimals: 2), '12.5');
    });

    test('KWD (3 chữ số lẻ) cho phép tối đa 3 chữ số sau dấu chấm', () {
      var s = '0';
      for (final k in ['1', '.', '2', '3', '4', '5']) {
        s = applyKeypadInput(s, k, maxDecimals: 3);
      }
      expect(s, '1.234');
    });
  });
}
