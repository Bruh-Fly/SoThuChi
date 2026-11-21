import 'package:flutter/material.dart';

import '../services/currency_service.dart';
import '../theme/app_colors.dart';

Future<double?> showBudgetKeypad(
  BuildContext context, {
  required String title,
  double initial = 0,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _Keypad(title: title, initial: initial),
  );
}

class _Keypad extends StatefulWidget {
  final String title;
  final double initial;

  const _Keypad({required this.title, required this.initial});

  @override
  State<_Keypad> createState() => _KeypadState();
}

class _KeypadState extends State<_Keypad> {
  late String digits = widget.initial > 0
      ? widget.initial.round().toString()
      : '';

  void _press(String k) {
    if (digits.length + k.length > 12) return;
    if (digits.isEmpty && (k == '0' || k == '000')) return;
    setState(() => digits += k);
  }

  void _back() {
    if (digits.isNotEmpty) {
      setState(() => digits = digits.substring(0, digits.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    Widget key(Widget child, VoidCallback? onTap, {Color? bg}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: bg ?? colors.keypadKeyBg,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(height: 54, child: Center(child: child)),
          ),
        ),
      ),
    );

    Widget nk(String k) => key(
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(k, style: theme.textTheme.headlineSmall),
      ),
      () => _press(k),
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          12 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              height: 56,
              width: double.infinity,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colors.brandYellow.withValues(alpha: 0.6),
                ),
              ),
              child: Text(
                digits.isEmpty
                    ? CurrencyService.format(0)
                    : CurrencyService.format(double.parse(digits)),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                nk('7'),
                nk('8'),
                nk('9'),
                key(
                  Icon(Icons.arrow_drop_down, color: scheme.onSurface, size: 30),
                  () => Navigator.pop(context),
                ),
              ],
            ),
            Row(
              children: [
                nk('4'),
                nk('5'),
                nk('6'),
                key(
                  Icon(Icons.delete_outline, color: scheme.onSurface),
                  () => setState(() => digits = ''),
                ),
              ],
            ),
            Row(
              children: [
                nk('1'),
                nk('2'),
                nk('3'),
                key(const SizedBox(), null),
              ],
            ),
            Row(
              children: [
                nk('000'),
                nk('0'),
                key(Icon(Icons.backspace_outlined, color: scheme.onSurface), _back),
                key(
                  Icon(Icons.check_circle_outline, color: colors.onBrandYellow),
                  () => Navigator.pop(
                    context,
                    digits.isEmpty ? 0.0 : double.parse(digits),
                  ),
                  bg: colors.brandYellow,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
