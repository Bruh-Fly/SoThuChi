import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_checker/services/biometric_auth_service.dart';
import 'package:money_checker/services/pin_security_service.dart';
import 'package:money_checker/services/privacy_service.dart';
import 'package:money_checker/utils/motion_utils.dart';
import 'package:money_checker/widgets/common/pin_pad.dart';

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
      await PinSecurityService.setPin(next);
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
                        'Mã PIN được lưu dưới dạng mã băm SHA-256 kèm salt ngẫu nhiên an toàn trên thiết bị.',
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
  Timer? _lockoutTimer;
  Duration _lockoutRemaining = Duration.zero;
  bool _biometricAvailable = false;
  bool _biometricRunning = false;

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
  void initState() {
    super.initState();
    _syncLockoutState();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    if (!BiometricAuthService.enabled) return;
    final available = await BiometricAuthService.isAvailable();
    if (!mounted) return;
    setState(() => _biometricAvailable = available);
    if (available && _lockoutRemaining == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lockoutRemaining == Duration.zero) {
          _authenticateWithBiometrics();
        }
      });
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    if (_biometricRunning || _lockoutRemaining > Duration.zero) return;
    setState(() => _biometricRunning = true);
    final status = await BiometricAuthService.authenticate();
    if (!mounted) return;
    setState(() => _biometricRunning = false);

    if (status == BiometricAuthStatus.success) {
      HapticFeedback.lightImpact();
      if (widget.onVerified != null) {
        widget.onVerified!();
      } else {
        Navigator.pop(context, true);
      }
      return;
    }

    // Mọi ca thất bại / hủy / chưa đăng ký / bị khóa tạm đều quay về nhập PIN.
    final fallbackMsg = BiometricAuthService.messageFor(status);
    if (fallbackMsg != null) {
      setState(() => _error = fallbackMsg);
    }
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _syncLockoutState() {
    final remaining = PinSecurityService.lockoutRemaining();
    if (remaining > Duration.zero) {
      _startLockoutCountdown(remaining);
    }
  }

  void _startLockoutCountdown(Duration duration) {
    _lockoutTimer?.cancel();
    setState(() {
      _lockoutRemaining = duration;
      _error = 'Nhập sai quá nhiều lần. Thử lại sau ${_formatSecs(duration)}.';
    });
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = PinSecurityService.lockoutRemaining();
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (remaining <= Duration.zero) {
        timer.cancel();
        setState(() {
          _lockoutRemaining = Duration.zero;
          _error = '';
        });
      } else {
        setState(() {
          _lockoutRemaining = remaining;
          _error =
              'Nhập sai quá nhiều lần. Thử lại sau ${_formatSecs(remaining)}.';
        });
      }
    });
  }

  String _formatSecs(Duration d) {
    final totalSecs = d.inSeconds + (d.inMilliseconds % 1000 > 0 ? 1 : 0);
    if (totalSecs >= 60) {
      final m = totalSecs ~/ 60;
      final s = totalSecs % 60;
      return '${m}p ${s.toString().padLeft(2, '0')}s';
    }
    return '${totalSecs}s';
  }

  Future<void> _key(String key) async {
    if (_lockoutRemaining > Duration.zero) return;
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
      final result = await PinSecurityService.verify(_pin);
      if (!mounted) return;
      if (result.success) {
        HapticFeedback.lightImpact();
        if (widget.onVerified != null) {
          widget.onVerified!();
        } else {
          Navigator.pop(context, true);
        }
      } else {
        HapticFeedback.heavyImpact();
        if (!MotionUtils.isReduced(context)) {
          _shakeController.forward(from: 0.0);
        }
        if (result.locked) {
          _pin = '';
          _startLockoutCountdown(result.lockoutRemaining);
        } else {
          setState(() {
            _pin = '';
            _error =
                'PIN không chính xác. Còn ${result.remainingAttempts} lần thử.';
          });
        }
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
                        _lockoutRemaining > Duration.zero
                            ? Icons.lock_clock_outlined
                            : Icons.lock_outline,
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
                    child: IgnorePointer(
                      ignoring: _lockoutRemaining > Duration.zero,
                      child: Opacity(
                        opacity: _lockoutRemaining > Duration.zero ? 0.45 : 1.0,
                        child: PinPad(
                          filledLength: _pin.length,
                          onKeyPressed: _key,
                        ),
                      ),
                    ),
                  ),
                  if (BiometricAuthService.enabled &&
                      _biometricAvailable &&
                      _lockoutRemaining == Duration.zero)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: OutlinedButton.icon(
                        onPressed: _biometricRunning
                            ? null
                            : _authenticateWithBiometrics,
                        icon: const Icon(Icons.fingerprint),
                        label: const Text('Mở khóa bằng sinh trắc học'),
                      ),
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
  bool _locked = PinSecurityService.hasPin;
  bool _privacyCovered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PrivacyService.syncPlatformFlag();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Bỏ qua sự kiện lifecycle do chính hộp thoại BiometricPrompt của hệ thống phát ra.
    if (BiometricAuthService.isAuthenticating) return;

    final shouldCover = PrivacyService.enabled || PinSecurityService.hasPin;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      setState(() {
        if (shouldCover) _privacyCovered = true;
        if (state == AppLifecycleState.paused && PinSecurityService.hasPin) {
          _locked = true;
        }
      });
    } else if (state == AppLifecycleState.resumed) {
      if (_privacyCovered) {
        setState(() => _privacyCovered = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final obscured = _locked || _privacyCovered;
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: obscured,
          child: IgnorePointer(ignoring: obscured, child: widget.child),
        ),
        if (_privacyCovered && !_locked)
          Positioned.fill(
            child: Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sổ thu chi',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_locked)
          Positioned.fill(
            child: PinEntryScreen(
              title: 'Mở khóa ứng dụng',
              key: const ValueKey('app-lock'),
              onVerified: () => setState(() {
                _locked = false;
                _privacyCovered = false;
              }),
            ),
          ),
      ],
    );
  }
}
