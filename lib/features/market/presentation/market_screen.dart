import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

import '../../../core/constants/stock_catalogue.dart';
import '../../../shared/widgets/simulated_badge.dart';
import 'widgets/feed_settings_sheet.dart';
import 'widgets/feed_status_bar.dart';
import 'widgets/market_row.dart';

/// Live overview of all ten supported stocks.
///
/// The list structure is static (the catalogue never changes), so this screen
/// itself never rebuilds on ticks; only each row's quote cell does.
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text('Market', overflow: TextOverflow.ellipsis)),
            SizedBox(width: 10),
            // Scales down rather than overflowing on narrow screens or with
            // large system text.
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: SimulatedBadge()),
            ),
          ],
        ),
        actions: const [FeedSettingsButton(), SizedBox(width: 4)],
      ),
      body: Column(
        children: [
          const FeedStatusBar(),
          Expanded(
            child: ListView.separated(
              key: const PageStorageKey('market-list'),
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              itemCount: StockCatalogue.all.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final stock = StockCatalogue.all[index];
                return MarketRow(
                  key: ValueKey(stock.symbol),
                  stock: stock,
                  onTap: () => context.push(AppRoutes.ticket(stock.symbol)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
