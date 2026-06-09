import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detalle sobrevive round-trip Hive toJson/fromCacheJson', () {
    const original = PokemonDetailModel(
      id: 25,
      name: 'pikachu',
      imageUrl: 'https://example.com/pikachu.png',
      height: 4,
      weight: 60,
      types: ['electric'],
      stats: [
        PokemonStatModel(name: 'hp', baseStat: 35),
        PokemonStatModel(name: 'attack', baseStat: 55),
      ],
    );

    final restored = PokemonDetailModel.fromCacheJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.imageUrl, original.imageUrl);
    expect(restored.types, original.types);
    expect(restored.stats.first.baseStat, 35);
  });
}
