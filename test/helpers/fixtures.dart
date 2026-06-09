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
  ),
  const PokemonListItemModel(
    id: 2,
    name: 'ivysaur',
    imageUrl: 'https://example.com/2.png',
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
);
