import 'package:bodytech/domain/entities/pokemon_detail.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';

abstract class PokemonRepository {
  Future<List<PokemonListItem>> getPokemonList();

  Future<PokemonDetail> getPokemonDetail(int id);
}
