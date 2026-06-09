import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:bodytech/data/models/user_session_model.dart';

const testSession = UserSessionModel(
  uid: 'user-123',
  email: 'ash@pokemon.com',
);

final testPokemonList = [
  const PokemonListItemModel(
    id: 1,
    name: 'bulbasaur',
    imageUrl: 'https://example.com/1.png',
    types: ['grass', 'poison'],
  ),
  const PokemonListItemModel(
    id: 4,
    name: 'charmander',
    imageUrl: 'https://example.com/4.png',
    types: ['fire'],
  ),
];

const testPokemonDetail = PokemonDetailModel(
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
      moveApiUrl: 'https://pokeapi.co/api/v2/move/84/',
    ),
  ],
);
