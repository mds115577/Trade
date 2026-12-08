import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/market/market_feed.dart';
import '../../core/market/market_models.dart';
import '../../core/market/quote_providers.dart';
import '../../core/money/money_formatter.dart';

/// Compact trend line for a list row: the latest [points] prices of
/// [symbol], green above the reference price and red below it.
///
/// Like [LiveQuoteCell], it watches only its own symbol's quote, so a tick
/// on another symbol never rebuilds or repaints it.
class PriceSparkline extends ConsumerWidget {
  const PriceSparkline({
    super.key,
    required this.symbol,
    this.points = 60,
    this.width = 56,
    this.height = 28,
  });

  final String symbol;
  final int points;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final prices = quote == null
        ? const <Decimal>[]
        : ref.read(marketFeedProvider.notifier).historyOf(symbol, last: points);
    // The row already states price and change in text; the line is visual.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          key: ValueKey('sparkline-$symbol'),
          width: width,
          height: height,
          child: CustomPaint(
            painter: PriceChartPainter(
              points: _toDoubles(prices),
              reference: quote?.previousClose.toDouble(),
              color: _colorFor(quote),
              version: quote?.sequence ?? -1,
              strokeWidth: 1.6,
              showLastPoint: false,
            ),
          ),
        ),
      ),
    );
  }
}

/// Live chart of [symbol]'s prices since the app opened, with the reference
/// price dashed and the session high and low underneath. Sized to sit inside
/// another card (the order ticket header).
class PriceChart extends ConsumerWidget {
  const PriceChart({super.key, required this.symbol, this.height = 72});

  final String symbol;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final prices = quote == null
        ? const <Decimal>[]
        : ref.read(marketFeedProvider.notifier).historyOf(symbol);
    final high = prices.isEmpty ? null : prices.reduce(_max);
    final low = prices.isEmpty ? null : prices.reduce(_min);
    const statStyle = TextStyle(
      fontSize: 11,
      color: AppColors.textMuted,
      fontFeatures: AppTheme.tabular,
    );

    return Column(
      key: ValueKey('price-chart-$symbol'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label:
              '$symbol price chart since the app opened, ${prices.length} '
              '${prices.length == 1 ? 'price' : 'prices'}',
          child: RepaintBoundary(
            child: SizedBox(
              height: height,
              child: CustomPaint(
                painter: PriceChartPainter(
                  points: _toDoubles(prices),
                  reference: quote?.previousClose.toDouble(),
                  color: _colorFor(quote),
                  version: quote?.sequence ?? -1,
                  strokeWidth: 2,
                  showLastPoint: true,
                  fill: true,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            CustomPaint(
              size: const Size(14, 2),
              painter: _DashPainter(AppColors.textMuted),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                quote == null
                    ? 'Since app opened'
                    : 'Prev. close ${MoneyFormatter.inr(quote.previousClose)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: statStyle,
              ),
            ),
            if (high != null && low != null) ...[
              Text(
                'H ${MoneyFormatter.inr(high)}',
                key: const ValueKey('chart-high'),
                style: statStyle,
              ),
              const SizedBox(width: 8),
              Text(
                'L ${MoneyFormatter.inr(low)}',
                key: const ValueKey('chart-low'),
                style: statStyle,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

Decimal _max(Decimal a, Decimal b) => a >= b ? a : b;
Decimal _min(Decimal a, Decimal b) => a <= b ? a : b;

// Decimal → double only here, for drawing (allowed by the money rules for
// chart coordinates). No money calculation uses these values.
List<double> _toDoubles(List<Decimal> prices) => [
  for (final price in prices) price.toDouble(),
];

Color _colorFor(StockQuote? quote) => quote == null
    ? AppColors.textMuted
    : AppColors.forSign(quote.changeSign == 0 ? 1 : quote.changeSign);

/// Paints a price line scaled to its own range (always including the
/// reference price), with an optional gradient fill, dashed reference line
/// and a dot on the latest price.
class PriceChartPainter extends CustomPainter {
  PriceChartPainter({
    required this.points,
    required this.reference,
    required this.color,
    required this.version,
    this.strokeWidth = 2,
    this.showLastPoint = false,
    this.fill = false,
  });

  final List<double> points;
  final double? reference;
  final Color color;

  /// The quote sequence these points were read at; a new tick means a new
  /// version and a repaint.
  final int version;
  final double strokeWidth;
  final bool showLastPoint;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    var lo = double.infinity;
    var hi = double.negativeInfinity;
    for (final p in points) {
      if (p < lo) lo = p;
      if (p > hi) hi = p;
    }
    final ref = reference;
    if (ref != null) {
      if (ref < lo) lo = ref;
      if (ref > hi) hi = ref;
    }
    if (lo == double.infinity) return; // nothing to draw

    // A flat series still gets a visible band (0.2% of price, min ₹0.10).
    var span = hi - lo;
    final minSpan = (hi.abs() * 0.002).clamp(0.10, double.infinity);
    if (span < minSpan) {
      final mid = (hi + lo) / 2;
      lo = mid - minSpan / 2;
      hi = mid + minSpan / 2;
      span = minSpan;
    }
    // Keep the stroke inside the box.
    final pad = strokeWidth + (showLastPoint ? 3 : 0);
    final top = pad;
    final height = size.height - pad * 2;
    double y(double price) => top + (hi - price) / span * height;

    if (ref != null) {
      _dashedLine(
        canvas,
        Offset(0, y(ref)),
        Offset(size.width, y(ref)),
        Paint()
          ..color = AppColors.textMuted.withValues(alpha: 0.7)
          ..strokeWidth = 1,
      );
    }
    if (points.isEmpty) return;

    final right = size.width - (showLastPoint ? pad : 0);
    final step = points.length == 1 ? 0.0 : right / (points.length - 1);
    final line = Path()..moveTo(0, y(points.first));
    if (points.length == 1) {
      line.lineTo(right, y(points.first));
    } else {
      for (var i = 1; i < points.length; i++) {
        line.lineTo(i * step, y(points[i]));
      }
    }

    if (fill) {
      final area = Path.from(line)
        ..lineTo(right, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    if (showLastPoint) {
      final last = Offset(right, y(points.last));
      canvas
        ..drawCircle(last, 6, Paint()..color = color.withValues(alpha: 0.25))
        ..drawCircle(last, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(PriceChartPainter old) =>
      old.version != version ||
      old.points.length != points.length ||
      old.color != color ||
      old.reference != reference;
}

void _dashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
  const dash = 4.0;
  const gap = 4.0;
  final length = (to - from).distance;
  final dir = (to - from) / length;
  for (var d = 0.0; d < length; d += dash + gap) {
    final end = (d + dash).clamp(0, length).toDouble();
    canvas.drawLine(from + dir * d, from + dir * end, paint);
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => _dashedLine(
    canvas,
    Offset(0, size.height / 2),
    Offset(size.width, size.height / 2),
    Paint()
      ..color = color
      ..strokeWidth = 1.5,
  );

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
