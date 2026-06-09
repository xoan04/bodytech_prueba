import 'package:bodytech/domain/entities/pokemon_list_item.dart';
import 'package:flutter/material.dart';

class PokemonListTile extends StatelessWidget {
  const PokemonListTile({
    required this.pokemon,
    required this.onTap,
    super.key,
  });

  final PokemonListItem pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          backgroundImage: NetworkImage(pokemon.imageUrl),
        ),
        title: Text(
          pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('#${pokemon.id.toString().padLeft(3, '0')}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
