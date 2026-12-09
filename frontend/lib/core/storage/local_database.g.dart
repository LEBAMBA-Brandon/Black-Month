// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La base est ouverte dans `main()` puis injectée par `overrideWithValue`.
/// Les tests l'injectent avec `databaseFactoryMemory`.

@ProviderFor(localDatabase)
final localDatabaseProvider = LocalDatabaseProvider._();

/// La base est ouverte dans `main()` puis injectée par `overrideWithValue`.
/// Les tests l'injectent avec `databaseFactoryMemory`.

final class LocalDatabaseProvider
    extends $FunctionalProvider<Database, Database, Database>
    with $Provider<Database> {
  /// La base est ouverte dans `main()` puis injectée par `overrideWithValue`.
  /// Les tests l'injectent avec `databaseFactoryMemory`.
  LocalDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localDatabaseHash();

  @$internal
  @override
  $ProviderElement<Database> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Database create(Ref ref) {
    return localDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Database value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Database>(value),
    );
  }
}

String _$localDatabaseHash() => r'6caf4e19fc88ff481a0e63dd7a243645f58c166c';

@ProviderFor(keyValueCache)
final keyValueCacheProvider = KeyValueCacheProvider._();

final class KeyValueCacheProvider
    extends $FunctionalProvider<KeyValueCache, KeyValueCache, KeyValueCache>
    with $Provider<KeyValueCache> {
  KeyValueCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyValueCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyValueCacheHash();

  @$internal
  @override
  $ProviderElement<KeyValueCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KeyValueCache create(Ref ref) {
    return keyValueCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyValueCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KeyValueCache>(value),
    );
  }
}

String _$keyValueCacheHash() => r'83ae9229a2fecc3b76d0109e219a5e719fa231e9';
