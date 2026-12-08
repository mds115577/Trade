import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/market/market_models.dart';
import '../../core/market/quote_providers.dart';

/// Briefly tints [child] green or red when [symbol] ticks up or down.
///
/// One lightweight [AnimationController] per visible cell (disposed with the
/// cell) drives only this decoration via [AnimatedBuilder]; [child] is not
/// rebuilt by the animation and no other row is affected.
class PriceFlash extends ConsumerStatefulWidget {
  const PriceFlash({
    super.key,
    required this.symbol,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
  });

  final String symbol;
  final Widget child;
  final BorderRadius borderRadius;

  @override
  ConsumerState<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends ConsumerState<PriceFlash>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 650);
  static const _peakAlpha = 0.30;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );
  Color _flashColor = Colors.transparent;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onQuote(StockQuote? previous, StockQuote? next) {
    if (previous == null || next == null) return;
    if (next.sequence == previous.sequence) return;
    final color = switch (next.direction) {
      PriceDirection.up => AppColors.positive,
      PriceDirection.down => AppColors.negative,
      PriceDirection.unchanged => null,
    };
    if (color == null) return;
    _flashColor = color;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StockQuote?>(quoteProvider(widget.symbol), _onQuote);
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final fade = Curves.easeOutCubic.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _flashColor.withValues(alpha: (1 - fade) * _peakAlpha),
            borderRadius: widget.borderRadius,
          ),
          child: child,
        );
      },
    );
  }
}
