import 'package:bodytech/domain/entities/pokemon_detail.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';

abstract class PokemonRepository {
  Future<List<PokemonListItem>> getPokemonList();

  Future<List<PokemonListItem>> enrichListItemsWithTypes(
    List<PokemonListItem> items,
  );

  Future<void> savePokemonList(List<PokemonListItem> items);

  Future<PokemonDetail> getPokemonDetail(int id);
}
