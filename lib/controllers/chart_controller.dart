import 'package:flutter/material.dart';

import '../services/chart_analytics_service.dart';

/// Giữ state giao diện của màn Biểu đồ (thu/chi, chế độ kỳ, mốc thời gian, khoảng ngày).
class ChartController extends ChangeNotifier {
  bool _isIncome = false;
  ChartMode _mode = ChartMode.month;
  DateTime _selected = ChartAnalyticsService.startOf(
    ChartMode.month,
    DateTime.now(),
  );
  DateTimeRange? _range;

  bool get isIncome => _isIncome;
  ChartMode get mode => _mode;
  DateTime get selected => _selected;
  DateTimeRange? get range => _range;

  void setIncome(bool value) {
    if (_isIncome == value) return;
    _isIncome = value;
    notifyListeners();
  }

  void setMode(ChartMode mode) {
    _mode = mode;
    _selected = ChartAnalyticsService.startOf(mode, DateTime.now());
    notifyListeners();
  }

  void setRange(DateTimeRange range) {
    _mode = ChartMode.range;
    _range = range;
    notifyListeners();
  }

  void setSelected(DateTime period) {
    if (_selected == period) return;
    _selected = period;
    notifyListeners();
  }
}
