import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/core/utils/pokemon_type_style.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';
import 'package:flutter/material.dart';

class PokemonGridCard extends StatelessWidget {
  const PokemonGridCard({
    required this.pokemon,
    required this.onTap,
    super.key,
  });

  final PokemonListItem pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primaryType = pokemon.types.isNotEmpty ? pokemon.types.first : null;
    final style = primaryType != null
        ? PokemonTypeStyle.forTypeName(primaryType)
        : PokemonTypeStyle.forCardIndex(pokemon.id);
    final name = pokemon.name[0].toUpperCase() + pokemon.name.substring(1);
    final number = '#${pokemon.id.toString().padLeft(3, '0')}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            color: style.cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.shadowL1,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  style.icon,
                  size: 56,
                  color: style.chipColor.withValues(alpha: 0.12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      name,
                      style: AppTextStyles.titleLg,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: pokemon.types.isEmpty
                          ? [
                              _TypeChip(
                                type: 'unknown',
                                style: PokemonTypeStyle.forTypeName('normal'),
                              ),
                            ]
                          : pokemon.types
                              .map((type) => _TypeChip(
                                    type: type,
                                    style: PokemonTypeStyle.forTypeName(type),
                                  ))
                              .toList(),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Transform.translate(
                        offset: const Offset(8, 8),
                        child: Image.network(
                          pokemon.imageUrl,
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.catching_pokemon,
                            size: 72,
                            color: style.chipColor.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type, required this.style});

  final String type;
  final PokemonTypeStyle style;

  @override
  Widget build(BuildContext context) {
    final label = type == 'unknown'
        ? '—'
        : type[0].toUpperCase() + type.substring(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: style.chipColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 12, color: style.chipTextColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: style.chipTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
