import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/market_models.dart';

/// App-bar button that opens the developer feed controls.
class FeedSettingsButton extends ConsumerWidget {
  const FeedSettingsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stress = ref.watch(
      feedModeControllerProvider.select((mode) => mode == FeedMode.stress),
    );
    return IconButton(
      tooltip: 'Feed settings',
      icon: Icon(
        Icons.speed_rounded,
        color: stress ? AppColors.warning : AppColors.textSecondary,
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (_) => const FeedSettingsSheet(),
      ),
    );
  }
}

/// Developer control for the simulated feed's speed.
class FeedSettingsSheet extends ConsumerWidget {
  const FeedSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(feedModeControllerProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Simulated feed', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Developer control. Prices are generated on the device and are '
              'not real exchange data.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<FeedMode>(
                segments: const [
                  ButtonSegment(
                    value: FeedMode.paused,
                    icon: Icon(Icons.pause_rounded),
                    label: Text('Paused'),
                  ),
                  ButtonSegment(
                    value: FeedMode.normal,
                    icon: Icon(Icons.play_arrow_rounded),
                    label: Text('Normal'),
                  ),
                  ButtonSegment(
                    value: FeedMode.stress,
                    icon: Icon(Icons.bolt_rounded),
                    label: Text('Stress'),
                  ),
                ],
                selected: {mode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => ref
                    .read(feedModeControllerProvider.notifier)
                    .setMode(selection.first),
              ),
            ),
            const SizedBox(height: 16),
            _ModeDescription(mode: mode),
            if (!mode.isRunning) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => ref.read(marketFeedProvider.notifier).tick(),
                icon: const Icon(Icons.skip_next_rounded),
                label: const Text('Step one batch'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeDescription extends StatelessWidget {
  const _ModeDescription({required this.mode});

  final FeedMode mode;

  @override
  Widget build(BuildContext context) {
    final text = switch (mode) {
      FeedMode.paused =>
        'No automatic ticks. Prices hold their current values; use "Step one '
            'batch" to advance manually.',
      FeedMode.normal =>
        '2–5 random stocks tick every ${mode.interval.inMilliseconds} ms '
            '(about ${mode.expectedUpdatesPerSecond.toStringAsFixed(1)} '
            'updates/s).',
      FeedMode.stress =>
        'All 10 stocks tick every ${mode.interval.inMilliseconds} ms: '
            '${1000 ~/ mode.interval.inMilliseconds} ticks/s per stock, '
            '${mode.expectedUpdatesPerSecond.toStringAsFixed(0)} updates/s '
            'overall.',
    };
    return Text(text, style: const TextStyle(color: AppColors.textSecondary));
  }
}
