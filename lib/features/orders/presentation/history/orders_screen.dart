import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../trading/domain/order.dart';
import '../../../trading/presentation/providers/portfolio_controller.dart';
import '../widgets/side_chip.dart';

/// Persisted order history, newest first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      portfolioControllerProvider.select(
        (async) => async.whenData((portfolio) => portfolio.orders),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: switch (async) {
        AsyncValue(hasValue: true, :final value?) when value.isEmpty =>
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message:
                'Orders you place from the market, a watchlist or your '
                'portfolio appear here, newest first.',
            actionLabel: 'Explore market',
            actionIcon: Icons.show_chart_rounded,
            onAction: () => context.go(AppRoutes.market),
          ),
        AsyncValue(hasValue: true, :final value?) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final order = value[index];
            return _OrderTile(key: ValueKey(order.id), order: order);
          },
        ),
        AsyncError() => ErrorView(
          message: 'Order history could not be loaded.',
          onRetry: () => ref.invalidate(portfolioControllerProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBuy = order.side == OrderSide.buy;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.confirmation(order.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SideChip(side: order.side),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      order.symbol,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${isBuy ? '-' : '+'}${MoneyFormatter.inr(order.totalValue)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isBuy ? AppColors.textPrimary : AppColors.positive,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${MoneyFormatter.quantity(order.quantity)} × '
                      '${MoneyFormatter.inr(order.executionPrice)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                  ),
                  Text(
                    DateFormatter.dateTime(order.createdAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
