// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervensi_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(IntervensiNotifier)
final intervensiProvider = IntervensiNotifierProvider._();

final class IntervensiNotifierProvider
    extends $NotifierProvider<IntervensiNotifier, IntervensiState> {
  IntervensiNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'intervensiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$intervensiNotifierHash();

  @$internal
  @override
  IntervensiNotifier create() => IntervensiNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IntervensiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IntervensiState>(value),
    );
  }
}

String _$intervensiNotifierHash() =>
    r'f2dc615178c44af528d9fcc6837436ea386afd59';

abstract class _$IntervensiNotifier extends $Notifier<IntervensiState> {
  IntervensiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<IntervensiState, IntervensiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<IntervensiState, IntervensiState>,
              IntervensiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
