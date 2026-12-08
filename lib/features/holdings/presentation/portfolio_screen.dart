import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/feedback.dart';
import '../../trading/domain/order.dart';
import '../../trading/presentation/providers/portfolio_controller.dart';
import '../domain/holding_valuation.dart';
import 'holdings_providers.dart';
import 'widgets/holding_row.dart';
import 'widgets/portfolio_summary_card.dart';

/// Portfolio summary and live holdings list.
class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(sortedHoldingSymbolsProvider).symbols;
    final sort = ref.watch(holdingsSortControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: [
          _SortMenu(current: sort),
          const _OverflowMenu(),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomScrollView(
        key: const PageStorageKey('portfolio-scroll'),
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
            sliver: SliverToBoxAdapter(child: PortfolioSummaryCard()),
          ),
          if (order.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'No holdings yet',
                message:
                    'Holdings appear here after a successful Buy. Explore the '
                    'market to place your first simulated order.',
                actionLabel: 'Explore market',
                actionIcon: Icons.show_chart_rounded,
                onAction: () => context.go(AppRoutes.market),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Holdings (${order.length}) · sorted by ${sort.shortLabel}',
                  key: const ValueKey('holdings-header'),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              sliver: SliverList.separated(
                itemCount: order.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                // Rows are keyed by symbol so re-sorting moves existing rows
                // (and their flash state) instead of re-binding them by index.
                findItemIndexCallback: (key) {
                  final index = order.indexOf((key as ValueKey<String>).value);
                  return index == -1 ? null : index;
                },
                itemBuilder: (context, index) {
                  final symbol = order[index];
                  return HoldingRow(
                    key: ValueKey<String>(symbol),
                    symbol: symbol,
                    onTap: () => context.push(
                      AppRoutes.ticket(symbol, side: OrderSide.sell),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu({required this.current});

  final HoldingsSort current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<HoldingsSort>(
      tooltip: 'Sort holdings',
      icon: const Icon(Icons.sort_rounded),
      initialValue: current,
      onSelected: (sort) =>
          ref.read(holdingsSortControllerProvider.notifier).setSort(sort),
      itemBuilder: (_) => [
        for (final sort in HoldingsSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: sort == current,
            child: Text(sort.label),
          ),
      ],
    );
  }
}

class _OverflowMenu extends ConsumerWidget {
  const _OverflowMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'More options',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (_) => _confirmReset(context, ref),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'reset',
          child: ListTile(
            leading: Icon(Icons.restart_alt_rounded),
            title: Text('Reset simulation'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset simulation?'),
        content: const Text(
          'This restores the wallet to ₹10,00,000.00 and clears all holdings '
          'and order history. Watchlists are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.negative,
              minimumSize: const Size(88, 44),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref
        .read(portfolioControllerProvider.notifier)
        .resetSimulation();
    if (!context.mounted) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      showFailureSnackBar(context, failure);
    } else {
      showInfoSnackBar(context, 'Simulation reset.');
    }
  }
}
