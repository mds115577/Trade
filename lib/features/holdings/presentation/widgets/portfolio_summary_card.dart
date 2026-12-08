import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../shared/widgets/price_text.dart';
import '../holdings_providers.dart';

/// Invested, current value, total P&L (₹ and %) and available cash.
class PortfolioSummaryCard extends ConsumerWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current value', style: theme.textTheme.bodySmall),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                MoneyFormatter.inr(summary.currentValue),
                key: const ValueKey('summary-current'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: AppTheme.tabular,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SignedValueText(
              key: const ValueKey('summary-pnl'),
              text:
                  '${MoneyFormatter.signedInr(summary.pnl)} '
                  '(${MoneyFormatter.signedPercent(summary.pnlPercent)}) total P&L',
              sign: summary.pnlSign,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Invested',
                    value: MoneyFormatter.inr(summary.invested),
                    valueKey: 'summary-invested',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Metric(
                    label: 'Cash available',
                    value: MoneyFormatter.inr(summary.cash),
                    valueKey: 'summary-cash',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final String valueKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            key: ValueKey<String>(valueKey),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.textPrimary,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ),
      ],
    );
  }
}
