import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _tabs),
      floatingActionButton: _selectedIndex == 3
          ? null
          : FloatingActionButton(
              tooltip: 'Thêm giao dịch',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addExpense),
              child: const Icon(Icons.add, size: 30),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
        },
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.description_outlined),
            selectedIcon: const Icon(Icons.description),
            label: l10n?.navHome ?? 'Trang chủ',
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline),
            selectedIcon: const Icon(Icons.pie_chart),
            label: l10n?.navChart ?? 'Biểu đồ',
          ),
          NavigationDestination(
            icon: const Icon(Icons.assignment_outlined),
            selectedIcon: const Icon(Icons.assignment),
            label: l10n?.navReport ?? 'Báo cáo',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n?.navProfile ?? 'Tôi',
          ),
        ],
      ),
    );
  }
}
