// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kelas_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(KelasNotifier)
final kelasProvider = KelasNotifierProvider._();

final class KelasNotifierProvider
    extends $NotifierProvider<KelasNotifier, KelasState> {
  KelasNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kelasProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kelasNotifierHash();

  @$internal
  @override
  KelasNotifier create() => KelasNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KelasState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KelasState>(value),
    );
  }
}

String _$kelasNotifierHash() => r'0020b71b6afb61623c5a19e857a5eb736a1d51a3';

abstract class _$KelasNotifier extends $Notifier<KelasState> {
  KelasState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KelasState, KelasState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KelasState, KelasState>,
              KelasState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
