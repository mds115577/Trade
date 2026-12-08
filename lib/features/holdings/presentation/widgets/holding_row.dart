import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../shared/widgets/price_flash.dart';
import '../../../../shared/widgets/price_text.dart';
import '../holdings_providers.dart';

/// Two-line holding card: symbol, quantity, average cost, LTP, current
/// value and P&L. Watches only this symbol's valuation.
class HoldingRow extends ConsumerWidget {
  const HoldingRow({super.key, required this.symbol, this.onTap});

  final String symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref.watch(holdingValuationProvider(symbol));
    if (row == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    const secondary = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 12.5,
      fontFeatures: AppTheme.tabular,
    );
    final shares = row.holding.quantity;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          symbol,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${MoneyFormatter.quantity(shares)} '
                          '${shares == 1 ? 'share' : 'shares'} · '
                          'Avg ${MoneyFormatter.inr(row.holding.averageCost)}',
                          key: ValueKey('holding-qty-$symbol'),
                          style: secondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MoneyFormatter.inr(row.currentValue),
                        key: ValueKey('holding-value-$symbol'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabular,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Invested ${MoneyFormatter.inr(row.invested)}',
                        style: secondary,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('LTP ', style: secondary),
                  PriceFlash(
                    symbol: symbol,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      child: Text(
                        row.lastPrice == null
                            ? '—'
                            : MoneyFormatter.inr(row.lastPrice!),
                        key: ValueKey('holding-ltp-$symbol'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFeatures: AppTheme.tabular,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: SignedValueText(
                        key: ValueKey('holding-pnl-$symbol'),
                        text:
                            '${MoneyFormatter.signedInr(row.pnl)} '
                            '(${MoneyFormatter.signedPercent(row.pnlPercent)})',
                        sign: row.pnlSign,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              if (!row.hasQuote)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Live price unavailable — valued at cost.',
                    style: TextStyle(fontSize: 12, color: AppColors.warning),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
