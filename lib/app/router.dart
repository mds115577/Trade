import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/holdings/presentation/portfolio_screen.dart';
import '../features/market/presentation/market_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/watchlist/presentation/screens/watchlists_screen.dart';
import '../shared/widgets/app_scaffold.dart';

part 'router.g.dart';

/// Route paths. Only stable identifiers (symbols, order ids) are passed in
/// routes; screens look up live state themselves.
abstract final class AppRoutes {
  static const market = '/market';
  static const watchlists = '/watchlists';
  static const portfolio = '/portfolio';
  static const orders = '/orders';
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.market,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppScaffold(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.market,
                builder: (context, state) => const MarketScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.watchlists,
                builder: (context, state) => const WatchlistsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.portfolio,
                builder: (context, state) => const PortfolioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
