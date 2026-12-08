// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_ticket_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OrderTicketController)
final orderTicketControllerProvider = OrderTicketControllerFamily._();

final class OrderTicketControllerProvider
    extends $NotifierProvider<OrderTicketController, TicketState> {
  OrderTicketControllerProvider._({
    required OrderTicketControllerFamily super.from,
    required (String, OrderSide) super.argument,
  }) : super(
         retry: null,
         name: r'orderTicketControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$orderTicketControllerHash();

  @override
  String toString() {
    return r'orderTicketControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  OrderTicketController create() => OrderTicketController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TicketState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TicketState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OrderTicketControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$orderTicketControllerHash() =>
    r'1135364daf3fc4a52a3f2188e4105491c747ceb0';

final class OrderTicketControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          OrderTicketController,
          TicketState,
          TicketState,
          TicketState,
          (String, OrderSide)
        > {
  OrderTicketControllerFamily._()
    : super(
        retry: null,
        name: r'orderTicketControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OrderTicketControllerProvider call(String symbol, OrderSide initialSide) =>
      OrderTicketControllerProvider._(
        argument: (symbol, initialSide),
        from: this,
      );

  @override
  String toString() => r'orderTicketControllerProvider';
}

abstract class _$OrderTicketController extends $Notifier<TicketState> {
  late final _$args = ref.$arg as (String, OrderSide);
  String get symbol => _$args.$1;
  OrderSide get initialSide => _$args.$2;

  TicketState build(String symbol, OrderSide initialSide);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TicketState, TicketState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TicketState, TicketState>,
              TicketState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

@ProviderFor(ticketView)
final ticketViewProvider = TicketViewFamily._();

final class TicketViewProvider
    extends $FunctionalProvider<TicketView, TicketView, TicketView>
    with $Provider<TicketView> {
  TicketViewProvider._({
    required TicketViewFamily super.from,
    required (String, OrderSide) super.argument,
  }) : super(
         retry: null,
         name: r'ticketViewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ticketViewHash();

  @override
  String toString() {
    return r'ticketViewProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<TicketView> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TicketView create(Ref ref) {
    final argument = this.argument as (String, OrderSide);
    return ticketView(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TicketView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TicketView>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TicketViewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ticketViewHash() => r'220636aa9b24096312409b8f78b4f29e31e1cef6';

final class TicketViewFamily extends $Family
    with $FunctionalFamilyOverride<TicketView, (String, OrderSide)> {
  TicketViewFamily._()
    : super(
        retry: null,
        name: r'ticketViewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TicketViewProvider call(String symbol, OrderSide initialSide) =>
      TicketViewProvider._(argument: (symbol, initialSide), from: this);

  @override
  String toString() => r'ticketViewProvider';
}
