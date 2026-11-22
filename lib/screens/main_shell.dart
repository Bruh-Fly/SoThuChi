import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../utils/motion_utils.dart';
import '../widgets/common/responsive_center.dart';
import 'add_expense_screen.dart';
import 'chart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';

/// Khung điều hướng chính duy nhất: Material 3 [NavigationBar] + [IndexedStack].
/// Giữ nguyên trạng thái của cả 4 tab khi chuyển đổi, kèm chuyển cảnh mượt (F-01)
/// và hiệu ứng container transform từ FAB sang màn Thêm giao dịch (F-02).
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  late int _selectedIndex = widget.initialIndex;
  late final AnimationController _tabFadeController = AnimationController(
    vsync: this,
    duration: MotionUtils.fast,
    value: 1.0,
  );
  late final Animation<double> _tabOpacity = Tween<double>(begin: 0.82, end: 1.0)
      .animate(
        CurvedAnimation(parent: _tabFadeController, curve: Curves.easeOut),
      );

  static const List<Widget> _tabs = <Widget>[
    HomeScreen(),
    ChartScreen(),
    ReportScreen(),
    ProfileScreen(),
  ];

  @override
  void dispose() {
    _tabFadeController.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
    if (MotionUtils.isReduced(context)) {
      _tabFadeController.value = 1.0;
    } else {
      _tabFadeController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Scaffold(
      body: ResponsiveCenter(
        maxWidth: 840,
        child: FadeTransition(
          opacity: _tabOpacity,
          child: IndexedStack(index: _selectedIndex, children: _tabs),
        ),
      ),
      floatingActionButton: _selectedIndex == 3
          ? null
          : OpenContainer<void>(
              transitionType: ContainerTransitionType.fadeThrough,
              transitionDuration: MotionUtils.of(
                context,
                MotionUtils.emphasis,
              ),
              closedElevation: 4,
              openElevation: 0,
              closedShape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              closedColor: colors.brandYellow,
              openColor: theme.colorScheme.surface,
              closedBuilder: (ctx, openContainer) => FloatingActionButton(
                elevation: 0,
                highlightElevation: 0,
                tooltip: 'Thêm giao dịch',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  openContainer();
                },
                child: const Icon(Icons.add, size: 30),
              ),
              openBuilder: (ctx, _) => const AddExpenseScreen(),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onSelectTab,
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
