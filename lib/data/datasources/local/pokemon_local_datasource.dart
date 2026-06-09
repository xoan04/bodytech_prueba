import 'package:bodytech/core/constants/hive_constants.dart';
import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

abstract class PokemonLocalDataSource {
  Future<List<PokemonListItemModel>> getCachedList();

  Future<void> cacheList(List<PokemonListItemModel> items);

  Future<bool> hasListCache();

  Future<PokemonDetailModel?> getCachedDetail(int id);

  Future<void> cacheDetail(PokemonDetailModel detail);
}

class PokemonLocalDataSourceImpl implements PokemonLocalDataSource {
  Box<dynamic> get _box => Hive.box(HiveConstants.pokemonBox);

  @override
  Future<List<PokemonListItemModel>> getCachedList() async {
    final raw = _box.get(HiveConstants.listCacheKey);
    if (raw == null) {
      throw CacheException('No hay listado en cache');
    }
    final list = (raw as List)
        .map(
          (item) => PokemonListItemModel.fromCacheJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
    if (list.isEmpty) {
      throw CacheException('Cache vacía');
    }
    return list;
  }

  @override
  Future<void> cacheList(List<PokemonListItemModel> items) async {
    await _box.put(
      HiveConstants.listCacheKey,
      items.map((e) => e.toJson()).toList(),
    );
    await _box.put(HiveConstants.hasListCacheKey, true);
  }

  @override
  Future<bool> hasListCache() async {
    return _box.get(HiveConstants.hasListCacheKey, defaultValue: false)
        as bool;
  }

  @override
  Future<PokemonDetailModel?> getCachedDetail(int id) async {
    final raw = _box.get('detail_$id');
    if (raw == null) return null;
    try {
      return PokemonDetailModel.fromCacheJson(
        Map<String, dynamic>.from(raw as Map),
      );
    } catch (_) {
      throw CacheException('Detalle cacheado corrupto para id $id');
    }
  }

  @override
  Future<void> cacheDetail(PokemonDetailModel detail) async {
    await _box.put('detail_${detail.id}', detail.toJson());
  }
}
