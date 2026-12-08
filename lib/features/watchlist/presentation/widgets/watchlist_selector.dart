import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/feedback.dart';
import '../../domain/watchlist.dart';
import '../providers/watchlists_controller.dart';

/// Horizontal chips for switching between watchlists.
class WatchlistSelector extends ConsumerWidget {
  const WatchlistSelector({super.key, required this.state});

  final WatchlistsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = state.selected?.id;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: state.lists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final list = state.lists[index];
          return ChoiceChip(
            key: ValueKey('watchlist-chip-${list.id}'),
            label: Text('${list.name} · ${list.symbols.length}'),
            selected: list.id == selectedId,
            showCheckmark: false,
            onSelected: (_) async {
              final result = await ref
                  .read(watchlistsControllerProvider.notifier)
                  .selectWatchlist(list.id);
              final failure = result.failureOrNull;
              if (failure != null && context.mounted) {
                showFailureSnackBar(context, failure);
              }
            },
          );
        },
      ),
    );
  }
}
