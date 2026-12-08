import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/errors/result.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/watchlist.dart';
import '../../domain/watchlist_operations.dart';
import '../providers/watchlists_controller.dart';
import '../widgets/stock_picker_sheet.dart';
import '../widgets/watchlist_dialogs.dart';
import '../widgets/watchlist_row.dart';
import '../widgets/watchlist_selector.dart';

/// Watchlists: select, create, rename, delete, add, remove and reorder.
///
/// This screen watches watchlist structure only; quote ticks rebuild just the
/// per-row quote cells.
class WatchlistsScreen extends ConsumerWidget {
  const WatchlistsScreen({super.key, this.onOpenTicket});

  /// Opens the order ticket for a symbol (wired by the router).
  final void Function(BuildContext context, String symbol)? onOpenTicket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(watchlistsControllerProvider);
    final state = async.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlists'),
        actions: [
          IconButton(
            tooltip: 'Create watchlist',
            icon: const Icon(Icons.playlist_add_rounded),
            onPressed: state == null
                ? null
                : () => _create(context, ref, state),
          ),
          if (state?.selected case final selected?)
            _WatchlistMenu(state: state!, list: selected),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: switch (state?.selected) {
        final Watchlist list when list.symbols.isNotEmpty =>
          FloatingActionButton.extended(
            heroTag: 'add-stock',
            onPressed: () => showStockPicker(context, listId: list.id),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add stock'),
          ),
        _ => null,
      },
      body: switch (async) {
        AsyncValue(hasValue: true) => _Body(
          state: state!,
          onCreate: () => _create(context, ref, state),
          onOpenTicket: onOpenTicket,
        ),
        AsyncError(:final error) => ErrorView(
          message: 'Watchlists could not be loaded. $error',
          onRetry: () => ref.invalidate(watchlistsControllerProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }

  static Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    WatchlistsState state,
  ) async {
    final name = await showWatchlistNameDialog(
      context,
      title: 'New watchlist',
      confirmLabel: 'Create',
      validate: (name) => WatchlistOperations.validateName(
        ref.read(watchlistsControllerProvider).value ?? state,
        name,
      ),
    );
    if (name == null) return;
    final result = await ref
        .read(watchlistsControllerProvider.notifier)
        .createWatchlist(name);
    if (!context.mounted) return;
    _report(context, result, 'Created “$name”.');
  }

  static void _report(
    BuildContext context,
    Result<Object?> result,
    String successMessage,
  ) {
    final failure = result.failureOrNull;
    if (failure != null) {
      showFailureSnackBar(context, failure);
    } else {
      showInfoSnackBar(context, successMessage);
    }
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.onCreate,
    required this.onOpenTicket,
  });

  final WatchlistsState state;
  final VoidCallback onCreate;
  final void Function(BuildContext context, String symbol)? onOpenTicket;

  @override
  Widget build(BuildContext context) {
    final selected = state.selected;
    if (selected == null) {
      return EmptyState(
        icon: Icons.bookmarks_outlined,
        title: 'No watchlists yet',
        message:
            'Create a watchlist to follow live simulated prices for the '
            'stocks you care about.',
        actionLabel: 'Create watchlist',
        actionIcon: Icons.playlist_add_rounded,
        onAction: onCreate,
      );
    }
    return Column(
      children: [
        WatchlistSelector(state: state),
        Expanded(
          child: selected.symbols.isEmpty
              ? EmptyState(
                  key: ValueKey('empty-${selected.id}'),
                  icon: Icons.add_chart_rounded,
                  title: '“${selected.name}” is empty',
                  message:
                      'Add any of the 10 supported stocks to see their live '
                      'prices here.',
                  actionLabel: 'Add stock',
                  onAction: () => showStockPicker(context, listId: selected.id),
                )
              : _SymbolList(
                  key: ValueKey('list-${selected.id}'),
                  list: selected,
                  onOpenTicket: onOpenTicket,
                ),
        ),
      ],
    );
  }
}

class _SymbolList extends ConsumerWidget {
  const _SymbolList({super.key, required this.list, this.onOpenTicket});

  final Watchlist list;
  final void Function(BuildContext context, String symbol)? onOpenTicket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(watchlistsControllerProvider.notifier);
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Drag ⠿ to reorder · swipe left to remove · tap to trade',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: list.symbols.length,
            onReorderItem: (oldIndex, newIndex) async {
              final result = await controller.reorderSymbols(
                list.id,
                oldIndex,
                newIndex,
              );
              final failure = result.failureOrNull;
              if (failure != null && context.mounted) {
                showFailureSnackBar(context, failure);
              }
            },
            itemBuilder: (context, index) {
              final symbol = list.symbols[index];
              return Dismissible(
                // Keyed by symbol (unique within a list), never by index.
                key: ValueKey(symbol),
                direction: DismissDirection.endToStart,
                background: const RemoveSwipeBackground(),
                onDismissed: (_) => _remove(context, ref, symbol, index),
                child: Column(
                  children: [
                    WatchlistRow(
                      symbol: symbol,
                      index: index,
                      onTap: onOpenTicket == null
                          ? null
                          : () => onOpenTicket!(context, symbol),
                    ),
                    const Divider(height: 1),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    String symbol,
    int index,
  ) async {
    final controller = ref.read(watchlistsControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final result = await controller.removeSymbol(list.id, symbol);
    if (!context.mounted) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      showFailureSnackBar(context, failure);
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed $symbol from “${list.name}”.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () =>
                controller.addSymbol(list.id, symbol, index: index),
          ),
        ),
      );
  }
}

class _WatchlistMenu extends ConsumerWidget {
  const _WatchlistMenu({required this.state, required this.list});

  final WatchlistsState state;
  final Watchlist list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_MenuAction>(
      tooltip: 'Watchlist options',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => switch (action) {
        _MenuAction.rename => _rename(context, ref),
        _MenuAction.delete => _delete(context, ref),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _MenuAction.rename,
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text('Rename “${list.name}”'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: _MenuAction.delete,
          child: ListTile(
            leading: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.negative,
            ),
            title: Text('Delete “${list.name}”'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showWatchlistNameDialog(
      context,
      title: 'Rename watchlist',
      confirmLabel: 'Save',
      initialName: list.name,
      validate: (name) => WatchlistOperations.validateName(
        ref.read(watchlistsControllerProvider).value ?? state,
        name,
        excludingId: list.id,
      ),
    );
    if (name == null || name == list.name) return;
    final result = await ref
        .read(watchlistsControllerProvider.notifier)
        .renameWatchlist(list.id, name);
    if (!context.mounted) return;
    WatchlistsScreen._report(context, result, 'Renamed to “$name”.');
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDeleteWatchlist(
      context,
      name: list.name,
      symbolCount: list.symbols.length,
    );
    if (!confirmed) return;
    final result = await ref
        .read(watchlistsControllerProvider.notifier)
        .deleteWatchlist(list.id);
    if (!context.mounted) return;
    WatchlistsScreen._report(context, result, 'Deleted “${list.name}”.');
  }
}

enum _MenuAction { rename, delete }
