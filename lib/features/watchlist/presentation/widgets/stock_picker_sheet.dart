import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/stock_catalogue.dart';
import '../../../../shared/widgets/stock_avatar.dart';
import '../../domain/watchlist.dart';
import '../providers/watchlists_controller.dart';

Future<void> showStockPicker(BuildContext context, {required String listId}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => StockPickerSheet(listId: listId),
  );
}

/// Searchable picker limited to the ten supported stocks. Stays open so
/// several stocks can be added; already-added stocks are marked and explain
/// why they cannot be added again.
class StockPickerSheet extends ConsumerStatefulWidget {
  const StockPickerSheet({super.key, required this.listId});

  final String listId;

  @override
  ConsumerState<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends ConsumerState<StockPickerSheet> {
  final TextEditingController _search = TextEditingController();
  final ValueNotifier<String?> _message = ValueNotifier(null);

  @override
  void dispose() {
    _search.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _onTap(Watchlist list, Stock stock) async {
    if (list.contains(stock.symbol)) {
      _message.value = '${stock.symbol} is already in “${list.name}”.';
      return;
    }
    final result = await ref
        .read(watchlistsControllerProvider.notifier)
        .addSymbol(list.id, stock.symbol);
    if (!mounted) return;
    _message.value =
        result.failureOrNull?.message ??
        'Added ${stock.symbol} to “${list.name}”.';
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(
      watchlistsControllerProvider.select(
        (async) => async.value?.byId(widget.listId),
      ),
    );
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);

    if (list == null) {
      return const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('This watchlist no longer exists.'),
        ),
      );
    }

    final allAdded = StockCatalogue.all.every((s) => list.contains(s.symbol));

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Add to “${list.name}”',
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${list.symbols.length} of ${StockCatalogue.all.length} added',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  key: const ValueKey('stock-search'),
                  controller: _search,
                  decoration: const InputDecoration(
                    hintText: 'Search symbol or company',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              if (allAdded)
                const _Banner(
                  text:
                      'All 10 supported stocks are already in this watchlist.',
                ),
              ValueListenableBuilder<String?>(
                valueListenable: _message,
                builder: (context, message, _) => message == null
                    ? const SizedBox(height: 8)
                    : _Banner(text: message, key: const ValueKey('picker-msg')),
              ),
              Flexible(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _search,
                  builder: (context, value, _) {
                    final query = value.text.trim().toLowerCase();
                    final stocks = StockCatalogue.all
                        .where(
                          (s) =>
                              query.isEmpty ||
                              s.symbol.toLowerCase().contains(query) ||
                              s.name.toLowerCase().contains(query),
                        )
                        .toList();
                    if (stocks.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No supported stock matches your search.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: stocks.length,
                      itemBuilder: (context, index) {
                        final stock = stocks[index];
                        final added = list.contains(stock.symbol);
                        return ListTile(
                          key: ValueKey('pick-${stock.symbol}'),
                          leading: StockAvatar(symbol: stock.symbol, size: 36),
                          title: Text(stock.symbol),
                          subtitle: Text(stock.name),
                          trailing: added
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.positive,
                                      size: 20,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Added',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                )
                              : const Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.accent,
                                ),
                          onTap: () => _onTap(list, stock),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
