import 'package:flutter/material.dart';

import '../app_routes.dart';
import 'chart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';

/// Khung điều hướng chính duy nhất: Material 3 [NavigationBar] + [IndexedStack].
/// Giữ nguyên trạng thái của cả 4 tab khi chuyển đổi; các màn thêm/chi tiết mở ở root Navigator.
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex = widget.initialIndex;

  static const List<Widget> _tabs = <Widget>[
    HomeScreen(),
    ChartScreen(),
    ReportScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _tabs),
      floatingActionButton: _selectedIndex == 3
          ? null
          : FloatingActionButton(
              tooltip: 'Thêm giao dịch',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addExpense),
              backgroundColor: const Color(0xFFFFD740),
              foregroundColor: Colors.black87,
              child: const Icon(Icons.add, size: 30),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Biểu đồ',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Báo cáo',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Tôi',
          ),
        ],
      ),
    );
  }
}
