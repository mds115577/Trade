import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/stock_catalogue.dart';
import '../../../../shared/widgets/price_text.dart';

/// A watchlist row: drag handle, symbol/name and the live quote cell.
///
/// The row holds only the symbol; its price comes from the central feed via
/// [LiveQuoteCell], so reordering can never attach a price to the wrong row.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    super.key,
    required this.symbol,
    required this.index,
    this.onTap,
  });

  final String symbol;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = StockCatalogue.find(symbol)?.name ?? symbol;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 14, 10),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Semantics(
                  label: 'Reorder $symbol',
                  button: true,
                  child: SizedBox(
                    key: ValueKey('drag-$symbol'),
                    width: 44,
                    height: 44,
                    child: const Icon(
                      Icons.drag_indicator_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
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
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: LiveQuoteCell(symbol: symbol),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red "Remove" background revealed while swiping a row away.
class RemoveSwipeBackground extends StatelessWidget {
  const RemoveSwipeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.negative.withValues(alpha: 0.85),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline_rounded, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'Remove',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
