import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fixtures.dart';

void main() {
  group('PokemonListItemModel', () {
    test('fromApiJson parsea url de PokeAPI a id e imagen', () {
      final model = PokemonListItemModel.fromApiJson({
        'name': 'bulbasaur',
        'url': 'https://pokeapi.co/api/v2/pokemon/1/',
      });

      expect(model.id, 1);
      expect(model.name, 'bulbasaur');
      expect(model.imageUrl, contains('/1.png'));
    });

    test('toJson/fromCacheJson mantiene datos del listado en Hive', () {
      final json = testPokemonList.first.toJson();
      final restored = PokemonListItemModel.fromCacheJson(json);

      expect(restored.id, testPokemonList.first.id);
      expect(restored.name, testPokemonList.first.name);
      expect(restored.imageUrl, testPokemonList.first.imageUrl);
    });
  });
}
