import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../trading/domain/order.dart';

/// BUY / SELL label with colour *and* text, so it is not colour-only.
class SideChip extends StatelessWidget {
  const SideChip({super.key, required this.side});

  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final color = side == OrderSide.buy
        ? AppColors.positive
        : AppColors.negative;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        side.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
