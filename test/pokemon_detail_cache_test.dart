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
      moves: [
        PokemonMoveModel(
          name: 'thunder-shock',
          learnMethod: 'level-up',
          levelLearnedAt: 1,
          type: 'electric',
          power: 40,
          accuracy: 100,
          pp: 30,
          damageClass: 'special',
        ),
      ],
    );

    final restored = PokemonDetailModel.fromCacheJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.imageUrl, original.imageUrl);
    expect(restored.types, original.types);
    expect(restored.stats.first.baseStat, 35);
    expect(restored.moves.length, 1);
    expect(restored.moves.first.name, 'thunder-shock');
    expect(restored.moves.first.power, 40);
    expect(restored.moves.first.pp, 30);
  });

  test('fromApiJson parsea movimientos únicos del Pokémon', () {
    final detail = PokemonDetailModel.fromApiJson({
      'id': 25,
      'name': 'pikachu',
      'height': 4,
      'weight': 60,
      'sprites': {
        'front_default': 'https://example.com/pikachu.png',
      },
      'types': [
        {'type': {'name': 'electric'}},
      ],
      'stats': [
        {
          'base_stat': 35,
          'stat': {'name': 'hp'},
        },
      ],
      'moves': [
        {
          'move': {
            'name': 'thunder-shock',
            'url': 'https://pokeapi.co/api/v2/move/84/',
          },
          'version_group_details': [
            {
              'level_learned_at': 1,
              'move_learn_method': {'name': 'level-up'},
              'version_group': {'name': 'red-blue'},
            },
          ],
        },
        {
          'move': {
            'name': 'thunder-shock',
            'url': 'https://pokeapi.co/api/v2/move/84/',
          },
          'version_group_details': [
            {
              'level_learned_at': 5,
              'move_learn_method': {'name': 'level-up'},
              'version_group': {'name': 'yellow'},
            },
          ],
        },
        {
          'move': {
            'name': 'quick-attack',
            'url': 'https://pokeapi.co/api/v2/move/98/',
          },
          'version_group_details': [
            {
              'level_learned_at': 0,
              'move_learn_method': {'name': 'machine'},
              'version_group': {'name': 'red-blue'},
            },
          ],
        },
      ],
    });

    expect(detail.moves.length, 1);
    expect(detail.moves.first.name, 'thunder-shock');
    expect(detail.moves.first.levelLearnedAt, 1);
    expect(detail.moves.first.learnMethod, 'level-up');
  });

  test('fromMoveApiJson enriquece datos del movimiento', () {
    const base = PokemonMoveModel(
      name: 'thunder-shock',
      learnMethod: 'level-up',
      levelLearnedAt: 1,
      moveApiUrl: 'https://pokeapi.co/api/v2/move/84/',
    );

    final enriched = PokemonMoveModel.fromMoveApiJson(
      {
        'type': {'name': 'electric'},
        'power': 40,
        'accuracy': 100,
        'pp': 30,
        'damage_class': {'name': 'special'},
      },
      base: base,
    );

    expect(enriched.type, 'electric');
    expect(enriched.power, 40);
    expect(enriched.accuracy, 100);
    expect(enriched.pp, 30);
    expect(enriched.damageClass, 'special');
  });
}
