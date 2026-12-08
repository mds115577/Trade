import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // Automatic retries are disabled: storage and decoding failures are
    // surfaced to the user with an explicit Retry action instead.
    ProviderScope(retry: (_, _) => null, child: const TradingApp()),
  );
}
