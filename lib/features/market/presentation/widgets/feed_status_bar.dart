import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/market_models.dart';
import '../../../../core/market/quote_providers.dart';

/// Feed status strip: mode, measured updates/sec and market breadth.
class FeedStatusBar extends StatelessWidget {
  const FeedStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        children: [
          _StressBanner(),
          Row(
            children: [
              Expanded(child: _FeedModeIndicator()),
              _BreadthIndicator(),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeedModeIndicator extends ConsumerWidget {
  const _FeedModeIndicator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(feedModeControllerProvider);
    final stats = ref.watch(feedStatsControllerProvider);
    final color = switch (mode) {
      FeedMode.paused => AppColors.textMuted,
      FeedMode.normal => AppColors.positive,
      FeedMode.stress => AppColors.warning,
    };
    final label = mode.isRunning ? 'Live · ${mode.label}' : 'Feed paused';
    final rate = mode.isRunning && stats.batches > 0
        ? ' · ${stats.updatesPerSecond.toStringAsFixed(0)} updates/s'
        : '';
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '$label$rate',
            key: const ValueKey('feed-status'),
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ),
      ],
    );
  }
}

class _BreadthIndicator extends ConsumerWidget {
  const _BreadthIndicator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breadth = ref.watch(marketBreadthProvider);
    const style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      fontFeatures: AppTheme.tabular,
    );
    return Semantics(
      label:
          '${breadth.advancing} advancing, ${breadth.declining} declining, '
          '${breadth.unchanged} unchanged',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '▲ ${breadth.advancing}',
            style: style.copyWith(color: AppColors.positive),
          ),
          const SizedBox(width: 10),
          Text(
            '▼ ${breadth.declining}',
            style: style.copyWith(color: AppColors.negative),
          ),
        ],
      ),
    );
  }
}

class _StressBanner extends ConsumerWidget {
  const _StressBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stress = ref.watch(
      feedModeControllerProvider.select((mode) => mode == FeedMode.stress),
    );
    if (!stress) return const SizedBox.shrink();
    final target = FeedMode.stress.expectedUpdatesPerSecond.toStringAsFixed(0);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Text(
        'STRESS MODE · every stock ticks every '
        '${FeedMode.stress.interval.inMilliseconds} ms (target $target updates/s)',
        style: const TextStyle(
          color: AppColors.warning,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
