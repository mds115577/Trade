import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/holdings/presentation/portfolio_screen.dart';
import '../features/market/presentation/market_screen.dart';
import '../features/orders/presentation/confirmation/order_confirmation_screen.dart';
import '../features/orders/presentation/history/orders_screen.dart';
import '../features/orders/presentation/ticket/order_ticket_screen.dart';
import '../features/trading/domain/order.dart';
import '../features/watchlist/presentation/screens/watchlists_screen.dart';
import '../shared/widgets/app_scaffold.dart';
import 'routes.dart';

export 'routes.dart';

part 'router.g.dart';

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
      // Ticket and confirmation are pushed above the bottom navigation.
      GoRoute(
        path: AppRoutes.ticketPattern,
        parentNavigatorKey: rootKey,
        builder: (context, state) => OrderTicketScreen(
          symbol: state.pathParameters['symbol']!,
          initialSide: OrderSide.fromName(state.uri.queryParameters['side']),
        ),
      ),
      GoRoute(
        path: AppRoutes.confirmationPattern,
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            OrderConfirmationScreen(orderId: state.pathParameters['orderId']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
