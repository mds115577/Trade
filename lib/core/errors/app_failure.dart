import 'package:flutter/foundation.dart';

/// Base type for expected, user-presentable failures.
@immutable
abstract class AppFailure implements Exception {
  const AppFailure();

  /// Concise, actionable message suitable for the UI.
  String get message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Local storage could not be opened or read.
class StorageReadFailure extends AppFailure {
  const StorageReadFailure([this.cause]);
  final Object? cause;

  @override
  String get message => 'Saved data could not be loaded. Please retry.';
}

/// A write to local storage failed; nothing was confirmed.
class StorageWriteFailure extends AppFailure {
  const StorageWriteFailure([this.cause]);
  final Object? cause;

  @override
  String get message => 'Your change could not be saved. Please retry.';
}

/// Stored data exists but cannot be decoded. It is never discarded silently:
/// the user is offered a retry, or an explicit reset that keeps a backup copy.
class CorruptDataFailure extends AppFailure {
  const CorruptDataFailure({required this.storageKey, required this.detail});
  final String storageKey;
  final String detail;

  @override
  String get message =>
      'Saved data ($storageKey) is unreadable. You can retry, or reset it '
      '(a backup copy is kept).';
}
