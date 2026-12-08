import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/stock_catalogue.dart';
import '../../../../shared/widgets/price_chart.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/stock_avatar.dart';

/// One market row. Static parts (symbol, name) never rebuild on ticks; only
/// the embedded [PriceSparkline] and [LiveQuoteCell] listen to this symbol's
/// quote.
class MarketRow extends StatelessWidget {
  const MarketRow({super.key, required this.stock, this.onTap});

  final Stock stock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              StockAvatar(symbol: stock.symbol),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PriceSparkline(symbol: stock.symbol),
              const SizedBox(width: 10),
              // Name and quote share the remaining width equally; the quote is
              // pinned to the right edge so prices line up across rows.
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: LiveQuoteCell(symbol: stock.symbol),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
