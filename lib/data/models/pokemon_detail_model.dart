import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:bodytech/domain/entities/pokemon_detail.dart';

class PokemonStatModel extends PokemonStat {
  const PokemonStatModel({
    required super.name,
    required super.baseStat,
  });

  /// Formato crudo de la API PokeAPI.
  factory PokemonStatModel.fromApiJson(Map<String, dynamic> json) {
    return PokemonStatModel(
      name: json['stat']['name'] as String,
      baseStat: json['base_stat'] as int,
    );
  }

  /// Formato persistido en Hive (`toJson`).
  factory PokemonStatModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonStatModel(
      name: json['name'] as String,
      baseStat: json['baseStat'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'baseStat': baseStat,
      };
}

class PokemonDetailModel extends PokemonDetail {
  const PokemonDetailModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.height,
    required super.weight,
    required super.types,
    required super.stats,
  });

  /// Formato crudo de la API PokeAPI.
  factory PokemonDetailModel.fromApiJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final sprites = json['sprites'] as Map<String, dynamic>;
    final imageUrl = sprites['other']?['official-artwork']?['front_default'] ??
        sprites['front_default'] ??
        '';

    return PokemonDetailModel(
      id: id,
      name: json['name'] as String,
      imageUrl: imageUrl as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      stats: (json['stats'] as List)
          .map(
            (s) => PokemonStatModel.fromApiJson(s as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  /// Formato persistido en Hive (`toJson`).
  factory PokemonDetailModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonDetailModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: (json['types'] as List).map((t) => t as String).toList(),
      stats: (json['stats'] as List)
          .map(
            (s) => PokemonStatModel.fromCacheJson(
              Map<String, dynamic>.from(s as Map),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'height': height,
        'weight': weight,
        'types': types,
        'stats': stats
            .map((s) => {'name': s.name, 'baseStat': s.baseStat})
            .toList(),
      };

  PokemonListItemModel toListItemModel() {
    return PokemonListItemModel(id: id, name: name, imageUrl: imageUrl);
  }
}
