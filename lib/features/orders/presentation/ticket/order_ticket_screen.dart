import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_catalogue.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/money/quantity_parser.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/price_chart.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/simulated_badge.dart';
import '../../../../shared/widgets/stock_avatar.dart';
import '../../../trading/domain/order.dart';
import '../../../trading/presentation/providers/portfolio_controller.dart';
import 'order_ticket_controller.dart';

/// Buy/Sell ticket for one symbol. Only the symbol and initial side come
/// from the route; live price and portfolio state are read from providers.
class OrderTicketScreen extends StatelessWidget {
  const OrderTicketScreen({
    super.key,
    required this.symbol,
    required this.initialSide,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  Widget build(BuildContext context) {
    final stock = StockCatalogue.find(symbol);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order ticket'),
        leading: IconButton(
          tooltip: 'Close ticket',
          icon: const Icon(Icons.close_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.market),
        ),
        actions: const [
          Center(child: SimulatedBadge()),
          SizedBox(width: 16),
        ],
      ),
      body: stock == null
          ? EmptyState(
              icon: Icons.help_outline_rounded,
              title: 'Unknown stock',
              message: '“$symbol” is not one of the 10 supported stocks.',
              actionLabel: 'Back to market',
              actionIcon: Icons.show_chart_rounded,
              onAction: () => context.go(AppRoutes.market),
            )
          : _TicketBody(stock: stock, initialSide: initialSide),
    );
  }
}

class _TicketBody extends StatelessWidget {
  const _TicketBody({required this.stock, required this.initialSide});

  final Stock stock;
  final OrderSide initialSide;

  @override
  Widget build(BuildContext context) {
    final args = (stock.symbol, initialSide);
    // Scrollable content above a pinned submit bar; the body resizes for the
    // keyboard so the CTA is never hidden behind it.
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _TicketHeader(stock: stock),
              const SizedBox(height: 16),
              _SideSelector(args: args),
              const SizedBox(height: 16),
              _AvailabilityCard(args: args),
              const SizedBox(height: 16),
              _QuantityField(args: args),
              // Order-level errors (e.g. insufficient balance) sit right under
              // the quantity they refer to, so they stay above the fold.
              _OrderErrorBanner(args: args),
              const SizedBox(height: 16),
              _EstimateCard(args: args),
            ],
          ),
        ),
        _SubmitBar(args: args),
      ],
    );
  }
}

typedef _Args = (String symbol, OrderSide initialSide);

class _TicketHeader extends StatelessWidget {
  const _TicketHeader({required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                StockAvatar(symbol: stock.symbol, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.symbol,
                        key: const ValueKey('ticket-symbol'),
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        stock.name,
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('LTP (live)', style: theme.textTheme.labelSmall),
                      LiveQuoteCell(
                        symbol: stock.symbol,
                        priceStyle: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            PriceChart(symbol: stock.symbol),
          ],
        ),
      ),
    );
  }
}

class _SideSelector extends ConsumerWidget {
  const _SideSelector({required this.args});

  final _Args args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = orderTicketControllerProvider(args.$1, args.$2);
    final side = ref.watch(provider.select((state) => state.side));
    final submitting = ref.watch(provider.select((state) => state.submitting));
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<OrderSide>(
        segments: const [
          ButtonSegment(
            value: OrderSide.buy,
            label: Text('Buy'),
            icon: Icon(Icons.add_shopping_cart_rounded),
          ),
          ButtonSegment(
            value: OrderSide.sell,
            label: Text('Sell'),
            icon: Icon(Icons.sell_outlined),
          ),
        ],
        selected: {side},
        showSelectedIcon: false,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? (side == OrderSide.buy
                          ? AppColors.positive
                          : AppColors.negative)
                      .withValues(alpha: 0.22)
                : null,
          ),
        ),
        onSelectionChanged: submitting
            ? null
            : (selection) =>
                  ref.read(provider.notifier).setSide(selection.first),
      ),
    );
  }
}

class _AvailabilityCard extends ConsumerWidget {
  const _AvailabilityCard({required this.args});

  final _Args args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = args.$1;
    final side = ref.watch(
      orderTicketControllerProvider(symbol, args.$2).select((s) => s.side),
    );
    final String label;
    final String value;
    final String? detail;
    if (side == OrderSide.buy) {
      final balance = ref.watch(walletBalanceProvider);
      label = 'Available cash';
      value = balance == null ? '—' : MoneyFormatter.inr(balance);
      detail = null;
    } else {
      final holding = ref.watch(holdingProvider(symbol));
      label = 'Available to sell';
      value = holding == null
          ? '0 shares'
          : '${MoneyFormatter.quantity(holding.quantity)} '
                '${holding.quantity == 1 ? 'share' : 'shares'}';
      detail = holding == null
          ? 'You do not hold $symbol.'
          : 'Avg cost ${MoneyFormatter.inr(holding.averageCost)}';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                if (detail != null)
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            value,
            key: const ValueKey('ticket-available'),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityField extends ConsumerStatefulWidget {
  const _QuantityField({required this.args});

  final _Args args;

  @override
  ConsumerState<_QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends ConsumerState<_QuantityField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final provider = orderTicketControllerProvider(args.$1, args.$2);
    final submitting = ref.watch(provider.select((s) => s.submitting));
    final error = ref.watch(
      ticketViewProvider(args.$1, args.$2).select((v) => v.quantityError),
    );
    return TextField(
      key: const ValueKey('quantity-field'),
      controller: _controller,
      enabled: !submitting,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      // Length cap only: invalid characters are reported, not silently
      // dropped, so "1.5" shows an error instead of becoming "15".
      inputFormatters: [LengthLimitingTextInputFormatter(12)],
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTheme.tabular,
      ),
      decoration: InputDecoration(
        labelText: 'Quantity (shares)',
        hintText: 'e.g. 10',
        errorText: error,
        errorMaxLines: 2,
      ),
      onChanged: (text) => ref.read(provider.notifier).setQuantity(text),
    );
  }
}

class _EstimateCard extends ConsumerWidget {
  const _EstimateCard({required this.args});

  final _Args args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(ticketViewProvider(args.$1, args.$2));
    final theme = Theme.of(context);
    final price = view.price;
    final quantityText = switch (view.quantity) {
      ValidQuantity(:final value) when price != null =>
        '${MoneyFormatter.quantity(value)} × ${MoneyFormatter.inr(price)}',
      _ when price == null => 'Live price unavailable',
      _ => 'Enter a quantity to see the estimate',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Estimated order value', style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              view.estimate == null ? '—' : MoneyFormatter.inr(view.estimate!),
              key: const ValueKey('ticket-estimate'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: AppTheme.tabular,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              quantityText,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontFeatures: AppTheme.tabular,
              ),
            ),
            const Divider(height: 24),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Executes at current simulated market price. The final '
                    'price is read at the moment you submit and may differ '
                    'slightly from this estimate. No brokerage, taxes or '
                    'slippage.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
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

class _OrderErrorBanner extends ConsumerWidget {
  const _OrderErrorBanner({required this.args});

  final _Args args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = ref.watch(
      ticketViewProvider(args.$1, args.$2).select((v) => v.orderError),
    );
    if (failure == null) return const SizedBox.shrink();
    final banner = Container(
      key: const ValueKey('ticket-error'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.negative.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.negative.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.negative),
          const SizedBox(width: 10),
          Expanded(child: Text(failure.message)),
        ],
      ),
    );
    return Padding(padding: const EdgeInsets.only(top: 12), child: banner);
  }
}

class _SubmitBar extends ConsumerWidget {
  const _SubmitBar({required this.args});

  final _Args args;

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    FocusScope.of(context).unfocus();
    final order = await ref
        .read(orderTicketControllerProvider(args.$1, args.$2).notifier)
        .submit();
    if (order != null && context.mounted) {
      context.pushReplacement(AppRoutes.confirmation(order.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = orderTicketControllerProvider(args.$1, args.$2);
    final side = ref.watch(provider.select((s) => s.side));
    final submitting = ref.watch(provider.select((s) => s.submitting));
    final canSubmit = ref.watch(
      ticketViewProvider(args.$1, args.$2).select((v) => v.canSubmit),
    );
    final color = side == OrderSide.buy
        ? AppColors.positive
        : AppColors.negative;
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('submit-order'),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.surfaceHigh,
              ),
              onPressed: canSubmit ? () => _submit(context, ref) : null,
              child: submitting
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text('${side.verb} ${args.$1}'),
            ),
          ),
        ),
      ),
    );
  }
}
