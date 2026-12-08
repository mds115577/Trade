import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_failure.dart';
import '../core/storage/storage_providers.dart';
import '../shared/widgets/loading_view.dart';
import 'theme/app_colors.dart';

/// Shows a splash while local storage and persisted state load, and a
/// recoverable error screen if they fail. Renders [child] once ready.
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(keyValueStoreProvider);
    return switch (store) {
      AsyncData() => child,
      AsyncError(:final error) => _StartupError(
        message: error is AppFailure
            ? error.message
            : 'Local storage could not be opened.',
        onRetry: () => ref.invalidate(keyValueStoreProvider),
      ),
      _ => const _Splash(),
    };
  }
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
  const _StartupError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: ErrorView(message: message, onRetry: onRetry),
      ),
    );
  }
}
