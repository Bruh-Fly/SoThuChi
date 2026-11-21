import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/widgets/common/pin_pad.dart';

String _pinHash(String pin, String salt) =>
    sha256.convert(utf8.encode('$salt:$pin')).toString();

class PinManagementScreen extends StatefulWidget {
  final bool enabled;
  const PinManagementScreen({super.key, required this.enabled});

  @override
  State<PinManagementScreen> createState() => _PinManagementScreenState();
}

class _PinManagementScreenState extends State<PinManagementScreen> {
  String _pin = '';

  Future<void> _enter(String value) async {
    if (value == '⌫') {
      setState(() {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      });
      return;
    }
    if (_pin.length >= 4) return;
    final next = _pin + value;
    setState(() => _pin = next);
    if (next.length == 4) {
      final salt = DateTime.now().microsecondsSinceEpoch.toString();
      await HiveService.settings.put('pin_salt', salt);
      await HiveService.settings.put('pin_hash', _pinHash(next, salt));
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: const Color(0xFFFFD740),
      title: Text(
        widget.enabled ? 'Đổi mã PIN' : 'Bật khóa PIN',
        style: const TextStyle(color: Colors.black),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 36),
          Text(
            widget.enabled ? 'Nhập PIN mới' : 'Tạo mã PIN 4 số',
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Mã PIN được lưu dưới dạng mã băm có salt trên thiết bị.'),
          const Spacer(),
          PinPad(
            filledLength: _pin.length,
            onKeyPressed: _enter,
            trailingKey: '✓',
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class PinEntryScreen extends StatefulWidget {
  final String title;
  final VoidCallback? onVerified;
  const PinEntryScreen({super.key, required this.title, this.onVerified});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  String _pin = '';
  String _error = '';

  Future<void> _key(String key) async {
    if (key == '⌫') {
      setState(() {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      });
      return;
    }
    if (_pin.length >= 4) return;
    _pin += key;
    setState(() {});
    if (_pin.length == 4) {
      final salt =
          HiveService.settings.get('pin_salt', defaultValue: '') as String;
      final expected = HiveService.settings.get('pin_hash');
      if (expected is String && expected == _pinHash(_pin, salt)) {
        if (widget.onVerified != null) {
          widget.onVerified!();
        } else if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        setState(() {
          _pin = '';
          _error = 'PIN không chính xác';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: const Color(0xFFFFD740),
      title: Text(widget.title, style: const TextStyle(color: Colors.black)),
    ),
    body: SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 44),
          const Icon(Icons.lock_outline, size: 54),
          const SizedBox(height: 14),
          const Text(
            'Nhập mã PIN 4 số',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(_error, style: const TextStyle(color: Colors.red)),
          const Spacer(),
          PinPad(filledLength: _pin.length, onKeyPressed: _key),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class PinLockGate extends StatefulWidget {
  final Widget child;
  const PinLockGate({super.key, required this.child});

  @override
  State<PinLockGate> createState() => _PinLockGateState();
}

class _PinLockGateState extends State<PinLockGate> with WidgetsBindingObserver {
  bool _locked = HiveService.settings.get('pin_hash') is String;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        HiveService.settings.get('pin_hash') is String) {
      setState(() => _locked = true);
    }
  }

  @override
  Widget build(BuildContext context) => _locked
      ? PinEntryScreen(
          title: 'Mở khóa ứng dụng',
          key: const ValueKey('app-lock'),
          onVerified: () => setState(() => _locked = false),
        )
      : widget.child;
}
