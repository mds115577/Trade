import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/market/market_models.dart';
import '../../core/market/quote_providers.dart';
import '../../core/money/money_formatter.dart';
import 'price_flash.dart';

/// Live LTP + day change for one symbol. Watches only that symbol's quote,
/// so it rebuilds only when that symbol ticks.
class LiveQuoteCell extends ConsumerWidget {
  const LiveQuoteCell({
    super.key,
    required this.symbol,
    this.priceStyle,
    this.alignment = CrossAxisAlignment.end,
  });

  final String symbol;
  final TextStyle? priceStyle;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final theme = Theme.of(context);
    final style = (priceStyle ?? theme.textTheme.titleMedium)?.copyWith(
      fontFeatures: AppTheme.tabular,
      fontWeight: FontWeight.w700,
    );
    // Scales down instead of overflowing when a large move or system text
    // scaling makes the numbers wider than the space the row allows.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment == CrossAxisAlignment.start
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Column(
        crossAxisAlignment: alignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          PriceFlash(
            symbol: symbol,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                quote == null ? '—' : MoneyFormatter.price(quote.lastPrice),
                key: ValueKey('ltp-$symbol'),
                style: style,
                semanticsLabel: quote == null
                    ? 'Price unavailable'
                    : 'Last traded price ${MoneyFormatter.inr(quote.lastPrice)}',
              ),
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: QuoteChangeText(quote: quote),
          ),
        ],
      ),
    );
  }
}

/// "▲ +12.35 (+0.87%)" with colour *and* arrow/sign so direction is not
/// conveyed by colour alone.
class QuoteChangeText extends StatelessWidget {
  const QuoteChangeText({super.key, required this.quote, this.fontSize = 13});

  final StockQuote? quote;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final quote = this.quote;
    if (quote == null) {
      return Text(
        'Price unavailable',
        style: TextStyle(fontSize: fontSize, color: AppColors.textMuted),
      );
    }
    final sign = quote.changeSign;
    final color = AppColors.forSign(sign);
    final arrow = switch (sign) {
      > 0 => '▲',
      < 0 => '▼',
      _ => '•',
    };
    return Text(
      '$arrow ${MoneyFormatter.signedChange(quote.change)} '
      '(${MoneyFormatter.signedPercent(quote.changePercent)})',
      key: ValueKey('change-${quote.symbol}'),
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        fontFeatures: AppTheme.tabular,
      ),
    );
  }
}

/// Signed money / percent value coloured by sign, with explicit +/- prefix.
class SignedValueText extends StatelessWidget {
  const SignedValueText({
    super.key,
    required this.text,
    required this.sign,
    this.style,
    this.textAlign,
  });

  final String text;
  final int sign;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: (style ?? const TextStyle()).copyWith(
        color: AppColors.forSign(sign),
        fontFeatures: AppTheme.tabular,
      ),
    );
  }
}
