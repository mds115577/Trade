import '../features/trading/domain/order.dart';

/// Route paths. Only stable identifiers (symbols, order ids) travel in
/// routes; screens read live quotes and portfolio state themselves.
abstract final class AppRoutes {
  static const market = '/market';
  static const watchlists = '/watchlists';
  static const portfolio = '/portfolio';
  static const orders = '/orders';

  static const ticketPattern = '/ticket/:symbol';
  static const confirmationPattern = '/order-confirmation/:orderId';

  static String ticket(String symbol, {OrderSide side = OrderSide.buy}) =>
      '/ticket/${Uri.encodeComponent(symbol)}?side=${side.name}';

  static String confirmation(String orderId) =>
      '/order-confirmation/${Uri.encodeComponent(orderId)}';
}
