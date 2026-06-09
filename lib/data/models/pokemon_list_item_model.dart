import 'package:bodytech/domain/entities/pokemon_list_item.dart';

class PokemonListItemModel extends PokemonListItem {
  const PokemonListItemModel({
    required super.id,
    required super.name,
    required super.imageUrl,
  });

  /// Formato crudo de la API PokeAPI (`results[]`).
  factory PokemonListItemModel.fromApiJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    final id = int.parse(url.split('/').where((e) => e.isNotEmpty).last);
    return PokemonListItemModel(
      id: id,
      name: json['name'] as String,
      imageUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
    );
  }

  /// Formato persistido en Hive (`toJson`).
  factory PokemonListItemModel.fromCacheJson(Map<String, dynamic> json) {
    return PokemonListItemModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
      };

  factory PokemonListItemModel.fromEntity(PokemonListItem item) {
    return PokemonListItemModel(
      id: item.id,
      name: item.name,
      imageUrl: item.imageUrl,
    );
  }
}
