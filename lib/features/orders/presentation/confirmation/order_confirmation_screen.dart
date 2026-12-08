import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_catalogue.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../trading/domain/order.dart';
import '../../../trading/presentation/providers/portfolio_controller.dart';
import '../widgets/side_chip.dart';

/// Shows the executed order, looked up by id from persisted order history.
class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});

  final String orderId;

  void _done(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.market);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order confirmation'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _done(context),
          ),
        ],
      ),
      body: order == null
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
              message: 'No order with id $orderId exists in your history.',
              actionLabel: 'View orders',
              actionIcon: Icons.receipt_long_rounded,
              onAction: () => context.go(AppRoutes.orders),
            )
          : _ConfirmationBody(
              order: order,
              onDone: () => _done(context),
              onPortfolio: () => context.go(AppRoutes.portfolio),
            ),
    );
  }
}

class _ConfirmationBody extends StatelessWidget {
  const _ConfirmationBody({
    required this.order,
    required this.onDone,
    required this.onPortfolio,
  });

  final Order order;
  final VoidCallback onDone;
  final VoidCallback onPortfolio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = StockCatalogue.find(order.symbol)?.name ?? order.symbol;
    final isBuy = order.side == OrderSide.buy;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.positive.withValues(alpha: 0.15),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.positive,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isBuy ? 'Buy order executed' : 'Sell order executed',
            key: const ValueKey('confirmation-title'),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Simulated execution at the live mock price.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      SideChip(side: order.side),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.symbol,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(name, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  _DetailRow(
                    label: 'Quantity',
                    value: MoneyFormatter.quantity(order.quantity),
                    valueKey: 'confirm-quantity',
                  ),
                  _DetailRow(
                    label: 'Execution price',
                    value: MoneyFormatter.inr(order.executionPrice),
                    valueKey: 'confirm-price',
                  ),
                  _DetailRow(
                    label: isBuy ? 'Total debited' : 'Total credited',
                    value: MoneyFormatter.inr(order.totalValue),
                    valueKey: 'confirm-total',
                    emphasize: true,
                  ),
                  _DetailRow(
                    label: 'Executed at',
                    value: DateFormatter.dateTime(order.createdAt),
                  ),
                  _DetailRow(label: 'Order ID', value: order.id),
                  const Divider(height: 28),
                  _DetailRow(
                    label: 'Updated wallet balance',
                    value: MoneyFormatter.inr(order.walletBalanceAfter),
                    valueKey: 'confirm-wallet',
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'The execution price was read at the moment you submitted and may '
            'differ slightly from the estimate shown on the ticket.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onPortfolio,
            icon: const Icon(Icons.pie_chart_rounded),
            label: const Text('View portfolio'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onDone, child: const Text('Done')),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueKey,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final String? valueKey;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Text(
              value,
              key: valueKey == null ? null : ValueKey<String>(valueKey!),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
                fontFeatures: AppTheme.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
