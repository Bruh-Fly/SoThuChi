import 'package:flutter/foundation.dart';

/// Giữ state giao diện của màn Trang chủ (tháng & năm đang xem).
class HomeController extends ChangeNotifier {
  int _selectedMonth;
  int _selectedYear;

  HomeController({DateTime? initialDate})
    : _selectedMonth = (initialDate ?? DateTime.now()).month,
      _selectedYear = (initialDate ?? DateTime.now()).year;

  int get selectedMonth => _selectedMonth;
  int get selectedYear => _selectedYear;

  void setMonth(int month) {
    if (month == _selectedMonth) return;
    _selectedMonth = month;
    notifyListeners();
  }

  void setYear(int year) {
    if (year == _selectedYear) return;
    _selectedYear = year;
    notifyListeners();
  }

  void setMonthYear(int month, int year) {
    if (month == _selectedMonth && year == _selectedYear) return;
    _selectedMonth = month;
    _selectedYear = year;
    notifyListeners();
  }

  void previousMonth() {
    if (_selectedMonth == 1) {
      _selectedMonth = 12;
      _selectedYear -= 1;
    } else {
      _selectedMonth -= 1;
    }
    notifyListeners();
  }

  void nextMonth() {
    if (_selectedMonth == 12) {
      _selectedMonth = 1;
      _selectedYear += 1;
    } else {
      _selectedMonth += 1;
    }
    notifyListeners();
  }
}
