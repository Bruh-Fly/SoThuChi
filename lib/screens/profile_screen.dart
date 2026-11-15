import 'package:flutter/material.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/screens/search_screen.dart';
import 'package:money_checker/services/hive_service.dart';
import '../utils/category_icons.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static final _defaults = <Map<String, dynamic>>[
    {
      'name': 'Mua sắm',
      'icon': Icons.shopping_cart.codePoint,
      'color': 0xffe5a93c,
    },
    {'name': 'Đồ ăn', 'icon': Icons.restaurant.codePoint, 'color': 0xffff9800},
    {
      'name': 'Điện thoại',
      'icon': Icons.phone_android.codePoint,
      'color': 0xff2196f3,
    },
    {
      'name': 'Giải trí',
      'icon': Icons.videogame_asset.codePoint,
      'color': 0xff9c27b0,
    },
    {'name': 'Giáo dục', 'icon': Icons.school.codePoint, 'color': 0xff4caf50},
    {
      'name': 'Sắc đẹp',
      'icon': Icons.content_cut.codePoint,
      'color': 0xffe91e63,
    },
    {
      'name': 'Thể thao',
      'icon': Icons.directions_run.codePoint,
      'color': 0xff009688,
    },
    {'name': 'Xã hội', 'icon': Icons.groups.codePoint, 'color': 0xff3f51b5},
    {
      'name': 'Đi lại',
      'icon': Icons.directions_bus.codePoint,
      'color': 0xff03a9f4,
    },
    {'name': 'Quần áo', 'icon': Icons.checkroom.codePoint, 'color': 0xff795548},
    {
      'name': 'Ô tô',
      'icon': Icons.directions_car.codePoint,
      'color': 0xff607d8b,
    },
    {'name': 'Rượu', 'icon': Icons.local_bar.codePoint, 'color': 0xfff44336},
    {
      'name': 'Thuốc lá',
      'icon': Icons.smoking_rooms.codePoint,
      'color': 0xff9e9e9e,
    },
    {
      'name': 'Thiết bị điện tử',
      'icon': Icons.computer.codePoint,
      'color': 0xff00bcd4,
    },
    {'name': 'Du lịch', 'icon': Icons.flight.codePoint, 'color': 0xff8bc34a},
    {'name': 'Sức khỏe', 'icon': Icons.favorite.codePoint, 'color': 0xffff5722},
  ];

  List<Map<String, dynamic>> get _categories {
    final stored = HiveService.settings.get('categories');
    if (stored is List) {
      return stored
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }
    return _defaults.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<void> _saveCategory([Map<String, dynamic>? current]) async {
    final controller = TextEditingController(
      text: current?['name'] as String? ?? '',
    );
    var icon = current?['icon'] as int? ?? Icons.category.codePoint;
    var color = current?['color'] as int? ?? 0xffffd740;
    const icons = supportedCategoryIcons;
    const colors = <int>[
      0xffffd740,
      0xfff44336,
      0xffe91e63,
      0xff9c27b0,
      0xff3f51b5,
      0xff03a9f4,
      0xff009688,
      0xff4caf50,
      0xffff9800,
      0xff795548,
    ];
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(current == null ? 'Thêm danh mục' : 'Sửa danh mục'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  maxLength: 30,
                  decoration: const InputDecoration(labelText: 'Tên danh mục'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: icons
                      .map(
                        (item) => InkWell(
                          onTap: () =>
                              setDialogState(() => icon = item.codePoint),
                          child: CircleAvatar(
                            backgroundColor: icon == item.codePoint
                                ? const Color(0xFFFFD740)
                                : Colors.grey[100],
                            child: Icon(item, color: Colors.black87),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: colors
                      .map(
                        (value) => InkWell(
                          onTap: () => setDialogState(() => color = value),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Color(value),
                            child: color == value
                                ? const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFD740),
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(dialogContext, {
                    'name': name,
                    'icon': icon,
                    'color': color,
                  });
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null) return;
    final items = _categories;
    final index = current == null
        ? -1
        : items.indexWhere((item) => item['name'] == current['name']);
    if (items.any((item) => item['name'] == result['name']) &&
        (index < 0 || items[index]['name'] != result['name'])) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tên danh mục đã tồn tại.')),
        );
      }
      return;
    }
    if (index < 0) {
      items.add(result);
    } else {
      items[index] = result;
    }
    await HiveService.settings.put('categories', items);
    if (mounted) setState(() {});
  }

  Future<void> _deleteCategory(Map<String, dynamic> category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa danh mục?'),
        content: Text(
          'Danh mục "${category['name']}" sẽ bị xóa khỏi danh sách chọn. Giao dịch cũ vẫn được giữ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final items = _categories
      ..removeWhere((item) => item['name'] == category['name']);
    await HiveService.settings.put('categories', items);
    if (mounted) setState(() {});
  }

  Future<void> _changePin(bool enabled) async {
    if (enabled) {
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const PinEntryScreen(title: 'Nhập PIN hiện tại'),
        ),
      );
      if (verified != true || !mounted) return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PinManagementScreen(enabled: enabled)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _disablePin() async {
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const PinEntryScreen(title: 'Xác nhận PIN'),
      ),
    );
    if (verified != true) return;
    await HiveService.settings.delete('pin_hash');
    await HiveService.settings.delete('pin_salt');
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = HiveService.settings.get('pin_hash') is String;
    final categories = _categories;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        title: const Text(
          'Tôi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFFFF1B8),
                  child: Icon(Icons.person, size: 30, color: Colors.black87),
                ),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Money Checker',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Quản lý chi tiêu cá nhân',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.search),
                  title: const Text('Tìm kiếm giao dịch'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Quản lý danh mục'),
                  subtitle: Text('${categories.length} danh mục'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _CategoryScreen(
                        onAdd: () => _saveCategory(),
                        onEdit: _saveCategory,
                        onDelete: _deleteCategory,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(hasPin ? 'Đổi mã PIN' : 'Bật khóa PIN'),
                  subtitle: Text(
                    hasPin
                        ? 'Yêu cầu PIN khi mở lại ứng dụng'
                        : 'Khóa ứng dụng bằng mã PIN',
                  ),
                  trailing: Switch(
                    value: hasPin,
                    activeTrackColor: const Color(0xFFFFD740),
                    onChanged: (_) => _changePin(hasPin),
                  ),
                ),
                if (hasPin)
                  ListTile(
                    leading: const Icon(Icons.lock_open),
                    title: const Text('Tắt khóa PIN'),
                    onTap: _disablePin,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryScreen extends StatefulWidget {
  final Future<void> Function() onAdd;
  final Future<void> Function(Map<String, dynamic>) onEdit;
  final Future<void> Function(Map<String, dynamic>) onDelete;
  const _CategoryScreen({
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<_CategoryScreen> {
  List<Map<String, dynamic>> get _items {
    final stored = HiveService.settings.get('categories');
    if (stored is List) {
      return stored
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }
    return _ProfileScreenState._defaults
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7F7F7),
    appBar: AppBar(
      backgroundColor: const Color(0xFFFFD740),
      title: const Text('Danh mục', style: TextStyle(color: Colors.black)),
      actions: [
        IconButton(
          onPressed: () async {
            await widget.onAdd();
            if (mounted) setState(() {});
          },
          icon: const Icon(Icons.add, color: Colors.black),
        ),
      ],
    ),
    body: ListView(
      children: _items.map((category) {
        final color = Color(category['color'] as int);
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: .2),
            child: Icon(
              categoryIconFromCodePoint(category['icon'] as int),
              color: color,
            ),
          ),
          title: Text(category['name'] as String),
          trailing: Wrap(
            children: [
              IconButton(
                onPressed: () async {
                  await widget.onEdit(category);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () async {
                  await widget.onDelete(category);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}
