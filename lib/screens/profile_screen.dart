import 'package:flutter/material.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/screens/search_screen.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/screens/category_settings_screen.dart';
import 'package:money_checker/services/category_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
                  subtitle: Text('${CategoryService.all.length} danh mục'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategorySettingsScreen(),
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
