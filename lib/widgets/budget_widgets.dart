import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/budget_service.dart';
import '../theme/app_colors.dart';
import '../utils/motion_utils.dart';
import '../utils/ui_helpers.dart';
import 'common/amount_text.dart';

class BudgetRing extends StatelessWidget {
  final BudgetSummary summary;
  const BudgetRing({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = T4.statusColorOf(context, summary.status);
    final targetValue = summary.hasBudget ? math.min(1.0, summary.ratio) : 0.0;
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: targetValue),
              duration: MotionUtils.of(context, MotionUtils.emphasis),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, _) => CircularProgressIndicator(
                value: animatedValue,
                strokeWidth: 5,
                color: color,
                backgroundColor: scheme.outlineVariant,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.hasBudget ? fmtPercent(summary.ratio * 100) : '--',
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
              const SizedBox(height: 2),
              Text(
                T4.statusLabel(summary.status),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) {
    final lineColor = Theme.of(context).colorScheme.outlineVariant;
    return LayoutBuilder(
      builder: (context, cons) {
        final n = math.max(1, (cons.maxWidth / 6).floor());
        return Row(
          children: List.generate(
            n,
            (_) => Expanded(
              child: Container(
                height: 1,
                margin: const EdgeInsets.only(right: 3),
                color: lineColor,
              ),
            ),
          ),
        );
      },
    );
  }
}

class BudgetInfoCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color? iconColor;
  final BudgetSummary summary;
  final Widget trailing;
  final VoidCallback? onTap;

  const BudgetInfoCard({
    super.key,
    required this.title,
    required this.summary,
    required this.trailing,
    this.icon,
    this.iconColor,
    this.onTap,
  });

  Widget _row(
    BuildContext context,
    String label,
    double amount, {
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AmountText(
                amount: amount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final negative = summary.remaining < 0;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: iconColor ?? colors.brandYellow,
                      child: Icon(icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  trailing,
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _row(context, 'Ngân sách:', summary.limit),
                        const SizedBox(height: 10),
                        _row(
                          context,
                          'Chi tiêu:',
                          summary.spent,
                          valueColor: colors.expense,
                        ),
                        const SizedBox(height: 12),
                        const _Dashed(),
                        const SizedBox(height: 12),
                        _row(
                          context,
                          'Còn lại:',
                          summary.remaining,
                          valueColor: negative
                              ? colors.expense
                              : colors.income,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  BudgetRing(summary: summary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
