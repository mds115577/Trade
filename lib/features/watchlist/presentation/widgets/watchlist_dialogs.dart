import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/watchlist_operations.dart';

/// Asks for a watchlist name. [validate] returns an error message or null.
/// Resolves to the trimmed name, or null if cancelled.
Future<String?> showWatchlistNameDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String? Function(String name) validate,
  String initialName = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _WatchlistNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      validate: validate,
      initialName: initialName,
    ),
  );
}

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.validate,
    required this.initialName,
  });

  final String title;
  final String confirmLabel;
  final String? Function(String name) validate;
  final String initialName;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  final ValueNotifier<String?> _error = ValueNotifier(null);

  @override
  void dispose() {
    _controller.dispose();
    _error.dispose();
    super.dispose();
  }

  void _submit() {
    final error = widget.validate(_controller.text);
    _error.value = error;
    if (error == null) Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: ValueListenableBuilder<String?>(
        valueListenable: _error,
        builder: (context, error, _) => TextField(
          key: const ValueKey('watchlist-name-field'),
          controller: _controller,
          autofocus: true,
          maxLength: WatchlistOperations.maxNameLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Watchlist name',
            errorText: error,
          ),
          onChanged: (_) => _error.value = null,
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Destructive confirmation for deleting a watchlist.
Future<bool> confirmDeleteWatchlist(
  BuildContext context, {
  required String name,
  required int symbolCount,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete “$name”?'),
      content: Text(
        symbolCount == 0
            ? 'This watchlist is empty. Your holdings are not affected.'
            : 'This removes the watchlist and its $symbolCount '
                  '${symbolCount == 1 ? 'stock' : 'stocks'}. Your holdings '
                  'are not affected.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.negative,
            minimumSize: const Size(88, 44),
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
