import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:money_checker/services/hive_service.dart';

String _pinHash(String pin, String salt) =>
    sha256.convert(utf8.encode('$salt:$pin')).toString();

class PinManagementScreen extends StatelessWidget {
  final bool enabled;
  const PinManagementScreen({super.key, required this.enabled});
  @override
  Widget build(BuildContext context) => _PinSetup(enabled: enabled);
}

class _PinSetup extends StatefulWidget {
  final bool enabled;
  const _PinSetup({required this.enabled});
  @override
  State<_PinSetup> createState() => _PinSetupState();
}

class _PinSetupState extends State<_PinSetup> {
  String first = '';

  void _enter(String value) async {
    if (value == '⌫') {
      setState(() {
        if (first.isNotEmpty) first = first.substring(0, first.length - 1);
      });
      return;
    }
    if (first.length >= 4) return;
    final pin = first + value;
    setState(() {
      first = pin;
    });
    if (pin.length == 4) {
      if (first.length == 4) {
        final salt = DateTime.now().microsecondsSinceEpoch.toString();
        await HiveService.settings.put('pin_salt', salt);
        await HiveService.settings.put('pin_hash', _pinHash(first, salt));
        if (mounted) Navigator.pop(context, true);
      }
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
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              4,
              (i) => Container(
                margin: const EdgeInsets.all(10),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: first.length > i ? Colors.black87 : Colors.grey[300],
                ),
              ),
            ),
          ),
          const Spacer(),
          for (final row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['⌫', '0', '✓'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row
                  .map(
                    (key) => SizedBox(
                      width: 76,
                      height: 66,
                      child: TextButton(
                        onPressed: key == '✓'
                            ? null
                            : () => key == '0' ? _enter(key) : _enter(key),
                        child: Text(
                          key,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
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
  String pin = '';
  String error = '';
  Future<void> _key(String key) async {
    if (key == '⌫') {
      setState(() {
        if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1);
      });
      return;
    }
    if (pin.length >= 4) return;
    pin += key;
    setState(() {});
    if (pin.length == 4) {
      final salt =
          HiveService.settings.get('pin_salt', defaultValue: '') as String;
      final expected = HiveService.settings.get('pin_hash');
      if (expected is String && expected == _pinHash(pin, salt)) {
        if (widget.onVerified != null) {
          widget.onVerified!();
        } else if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        setState(() {
          pin = '';
          error = 'PIN không chính xác';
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
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              4,
              (i) => Container(
                margin: const EdgeInsets.all(10),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: pin.length > i ? Colors.black87 : Colors.grey[300],
                ),
              ),
            ),
          ),
          Text(error, style: const TextStyle(color: Colors.red)),
          const Spacer(),
          for (final row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['⌫', '0', ''],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row
                  .map(
                    (key) => SizedBox(
                      width: 76,
                      height: 66,
                      child: key.isEmpty
                          ? const SizedBox.shrink()
                          : TextButton(
                              onPressed: () => _key(key),
                              child: Text(
                                key,
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                    ),
                  )
                  .toList(),
            ),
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
