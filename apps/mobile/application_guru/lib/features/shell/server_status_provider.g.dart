// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier untuk status server lokal.
/// Digunakan oleh [MainShell] untuk menampilkan dot berdenyut di tab Sesi Ujian.
/// Akan di-update oleh [LocalServerService] di Tahap 6.

@ProviderFor(ServerStatusNotifier)
final serverStatusProvider = ServerStatusNotifierProvider._();

/// Notifier untuk status server lokal.
/// Digunakan oleh [MainShell] untuk menampilkan dot berdenyut di tab Sesi Ujian.
/// Akan di-update oleh [LocalServerService] di Tahap 6.
final class ServerStatusNotifierProvider
    extends $NotifierProvider<ServerStatusNotifier, ServerStatus> {
  /// Notifier untuk status server lokal.
  /// Digunakan oleh [MainShell] untuk menampilkan dot berdenyut di tab Sesi Ujian.
  /// Akan di-update oleh [LocalServerService] di Tahap 6.
  ServerStatusNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverStatusNotifierHash();

  @$internal
  @override
  ServerStatusNotifier create() => ServerStatusNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerStatus>(value),
    );
  }
}

String _$serverStatusNotifierHash() =>
    r'c421b12e7f17b3a4b7fa0efae10b0032a204e4aa';

/// Notifier untuk status server lokal.
/// Digunakan oleh [MainShell] untuk menampilkan dot berdenyut di tab Sesi Ujian.
/// Akan di-update oleh [LocalServerService] di Tahap 6.

abstract class _$ServerStatusNotifier extends $Notifier<ServerStatus> {
  ServerStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ServerStatus, ServerStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ServerStatus, ServerStatus>,
              ServerStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
