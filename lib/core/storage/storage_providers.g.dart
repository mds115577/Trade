// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens local storage once for the app's lifetime. Tests override this with
/// an [InMemoryKeyValueStore].

@ProviderFor(keyValueStore)
final keyValueStoreProvider = KeyValueStoreProvider._();

/// Opens local storage once for the app's lifetime. Tests override this with
/// an [InMemoryKeyValueStore].

final class KeyValueStoreProvider
    extends
        $FunctionalProvider<
          AsyncValue<KeyValueStore>,
          KeyValueStore,
          FutureOr<KeyValueStore>
        >
    with $FutureModifier<KeyValueStore>, $FutureProvider<KeyValueStore> {
  /// Opens local storage once for the app's lifetime. Tests override this with
  /// an [InMemoryKeyValueStore].
  KeyValueStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyValueStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyValueStoreHash();

  @$internal
  @override
  $FutureProviderElement<KeyValueStore> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<KeyValueStore> create(Ref ref) {
    return keyValueStore(ref);
  }
}

String _$keyValueStoreHash() => r'3d5518dd21ccafc2ad17dae310a500d474491c2b';
