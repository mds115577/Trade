import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_failure.dart';
import '../core/market/market_feed.dart';
import '../core/storage/storage_keys.dart';
import '../core/storage/storage_providers.dart';
import '../core/utils/clock.dart';
import '../features/trading/presentation/providers/portfolio_controller.dart';
import '../features/watchlist/presentation/providers/watchlists_controller.dart';
import '../shared/widgets/loading_view.dart';
import 'theme/app_colors.dart';

const Object _ready = 'ready';
const Object _loading = 'loading';

/// Reduces an [AsyncValue] to ready / loading / the error, so the gate only
/// rebuilds when that phase changes (not on every data update).
Object _phaseOf(AsyncValue<Object?> value) {
  if (value.hasValue) return _ready;
  if (value.hasError) return value.error!;
  return _loading;
}

/// Startup sequence: open storage → restore persisted state → start the
/// market feed → render the app. Shows a splash while loading and a
/// recoverable error screen (Retry, and for unreadable data an explicit reset
/// that keeps a backup copy) if anything fails.
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = <_StartupStep>[
      _StartupStep(
        phase: ref.watch(keyValueStoreProvider.select(_phaseOf)),
        retry: () => ref.invalidate(keyValueStoreProvider),
      ),
      _StartupStep(
        phase: ref.watch(watchlistsControllerProvider.select(_phaseOf)),
        retry: () => ref.invalidate(watchlistsControllerProvider),
        storageKey: StorageKeys.watchlists,
      ),
      _StartupStep(
        phase: ref.watch(portfolioControllerProvider.select(_phaseOf)),
        retry: () => ref.invalidate(portfolioControllerProvider),
        storageKey: StorageKeys.portfolio,
      ),
    ];

    for (final step in steps) {
      final phase = step.phase;
      if (phase == _loading) return const _Splash();
      if (phase != _ready) {
        final corrupt = phase is CorruptDataFailure;
        return _StartupError(
          message: phase is AppFailure
              ? phase.message
              : 'Something went wrong while starting the app.',
          // Retry every step that is not ready, not just the first one.
          onRetry: () {
            for (final other in steps) {
              if (other.phase != _ready) other.retry();
            }
          },
          onReset: corrupt && step.storageKey != null
              ? () => _reset(ref, step.storageKey!, step.retry)
              : null,
        );
      }
    }

    // Everything is restored: make sure the single feed is running.
    ref.read(marketFeedProvider);
    return child;
  }

  static Future<void> _reset(
    WidgetRef ref,
    String key,
    VoidCallback reload,
  ) async {
    final store = await ref.read(keyValueStoreProvider.future);
    await backupAndResetKey(store, ref.read(clockProvider), key);
    reload();
  }
}

class _StartupStep {
  const _StartupStep({
    required this.phase,
    required this.retry,
    this.storageKey,
  });

  final Object phase;
  final VoidCallback retry;
  final String? storageKey;
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: AppColors.background,
      child: LoadingView(label: 'Restoring your portfolio…'),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({
    required this.message,
    required this.onRetry,
    this.onReset,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: ErrorView(
          message: message,
          onRetry: onRetry,
          secondaryLabel: onReset == null
              ? null
              : 'Reset this data (keep backup)',
          onSecondary: onReset,
        ),
      ),
    );
  }
}
