// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'siswa_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SiswaNotifier)
final siswaProvider = SiswaNotifierProvider._();

final class SiswaNotifierProvider
    extends $NotifierProvider<SiswaNotifier, SiswaState> {
  SiswaNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'siswaProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$siswaNotifierHash();

  @$internal
  @override
  SiswaNotifier create() => SiswaNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SiswaState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SiswaState>(value),
    );
  }
}

String _$siswaNotifierHash() => r'1b531276f78f47d88bf07ec9b3315590f3d9dd3a';

abstract class _$SiswaNotifier extends $Notifier<SiswaState> {
  SiswaState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SiswaState, SiswaState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SiswaState, SiswaState>,
              SiswaState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
