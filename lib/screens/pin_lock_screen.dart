import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/utils/motion_utils.dart';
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.enabled ? 'Đổi mã PIN' : 'Bật khóa PIN'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 40,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        widget.enabled ? 'Nhập PIN mới' : 'Tạo mã PIN 4 số',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mã PIN được lưu dưới dạng mã băm có salt trên thiết bị.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  PinPad(
                    filledLength: _pin.length,
                    onKeyPressed: _enter,
                    trailingKey: '✓',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PinEntryScreen extends StatefulWidget {
  final String title;
  final VoidCallback? onVerified;
  const PinEntryScreen({super.key, required this.title, this.onVerified});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String _error = '';
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: MotionUtils.emphasis,
  );
  late final Animation<double> _shakeOffset = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 10.0, end: -6.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
  ]).animate(_shakeController);

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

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
        HapticFeedback.lightImpact();
        if (widget.onVerified != null) {
          widget.onVerified!();
        } else if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        HapticFeedback.heavyImpact();
        if (!MotionUtils.isReduced(context)) {
          _shakeController.forward(from: 0.0);
        }
        setState(() {
          _pin = '';
          _error = 'PIN không chính xác';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 40,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 16),
                      Icon(
                        Icons.lock_outline,
                        size: 48,
                        color: theme.colorScheme.onSurface,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Nhập mã PIN 4 số',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AnimatedBuilder(
                    animation: _shakeOffset,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(_shakeOffset.value, 0),
                      child: child,
                    ),
                    child: PinPad(filledLength: _pin.length, onKeyPressed: _key),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
