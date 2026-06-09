import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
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
    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceContainerHighest,
          backgroundImage: NetworkImage(pokemon.imageUrl),
        ),
        title: Text(
          pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
          style: AppTextStyles.titleLg,
        ),
        subtitle: Text(
          '#${pokemon.id.toString().padLeft(3, '0')}',
          style: AppTextStyles.labelLg,
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.primary),
      ),
    );
  }
}
