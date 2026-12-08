import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Compact initials badge for a symbol.
class StockAvatar extends StatelessWidget {
  const StockAvatar({super.key, required this.symbol, this.size = 40});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = symbol.length <= 2 ? symbol : symbol.substring(0, 2);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          initials,
          style: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
