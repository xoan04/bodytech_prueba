import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/data/datasources/local/pokemon_local_datasource.dart';
import 'package:bodytech/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:bodytech/domain/entities/pokemon_detail.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';

/// Estrategia offline-first:
/// - Online: consulta API; persiste en Hive solo si no existe cache previa.
/// - Offline: lee desde Hive.
/// - Detalle: cache por id sin duplicados (clave `detail_{id}`).
class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl({
    required PokemonRemoteDataSource remoteDataSource,
    required PokemonLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remote = remoteDataSource,
        _local = localDataSource,
        _networkInfo = networkInfo;

  final PokemonRemoteDataSource _remote;
  final PokemonLocalDataSource _local;
  final NetworkInfo _networkInfo;

  @override
  Future<List<PokemonListItem>> getPokemonList() async {
    final connected = await _networkInfo.isConnected;

    if (connected) {
      try {
        final remoteList = await _remote.fetchPokemonList();
        final hasCache = await _local.hasListCache();
        if (!hasCache) {
          await _local.cacheList(remoteList);
        } else {
          final cached = await _local.getCachedList();
          final needsTypeMigration = cached.any((item) => item.types.isEmpty);
          if (needsTypeMigration) {
            await _local.cacheList(remoteList);
          }
        }
        return remoteList;
      } on ServerException {
        return _loadListFromCacheOrFail();
      }
    }

    return _loadListFromCacheOrFail(offline: true);
  }

  Future<List<PokemonListItem>> _loadListFromCacheOrFail({
    bool offline = false,
  }) async {
    try {
      return await _local.getCachedList();
    } on CacheException {
      if (offline) {
        throw const NetworkFailure(
          'Sin conexión y no hay datos guardados localmente',
        );
      }
      throw const ServerFailure('No se pudo obtener el listado');
    }
  }

  @override
  Future<List<PokemonListItem>> enrichListItemsWithTypes(
    List<PokemonListItem> items,
  ) async {
    if (items.isEmpty) return const [];

    final connected = await _networkInfo.isConnected;
    if (!connected) return items;

    try {
      final models = items
          .map(PokemonListItemModel.fromEntity)
          .toList(growable: false);
      return _remote.enrichListItemsWithTypes(models);
    } on ServerException {
      return items;
    }
  }

  @override
  Future<void> savePokemonList(List<PokemonListItem> items) async {
    await _local.cacheList(
      items.map(PokemonListItemModel.fromEntity).toList(),
    );
  }

  @override
  Future<PokemonDetail> getPokemonDetail(int id) async {
    final connected = await _networkInfo.isConnected;

    if (connected) {
      try {
        final detail = await _remote.fetchPokemonDetail(id);
        await _local.cacheDetail(detail);
        return detail;
      } on ServerException {
        return _loadDetailFromCacheOrFail(id, offline: false);
      }
    }

    return _loadDetailFromCacheOrFail(id, offline: true);
  }

  Future<PokemonDetail> _loadDetailFromCacheOrFail(
    int id, {
    required bool offline,
  }) async {
    try {
      final cached = await _local.getCachedDetail(id);
      if (cached != null) return cached;
    } on CacheException {
      // Cache corrupta: continuar hacia error controlado.
    }

    if (offline) {
      throw const NetworkFailure(
        'Sin conexión y el detalle no está disponible offline',
      );
    }
    throw const ServerFailure('No se pudo obtener el detalle');
  }
}
