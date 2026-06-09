import 'package:bodytech/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PokemonTypeStyle {
  const PokemonTypeStyle({
    required this.cardColor,
    required this.chipColor,
    required this.chipTextColor,
    required this.icon,
  });

  final Color cardColor;
  final Color chipColor;
  final Color chipTextColor;
  final IconData icon;

  static PokemonTypeStyle forCardIndex(int index) {
    const styles = [
      PokemonTypeStyle(
        cardColor: AppColors.cardGrass,
        chipColor: AppColors.chipGrass,
        chipTextColor: Colors.white,
        icon: Icons.eco_outlined,
      ),
      PokemonTypeStyle(
        cardColor: AppColors.cardFire,
        chipColor: AppColors.chipFire,
        chipTextColor: Colors.white,
        icon: Icons.local_fire_department_outlined,
      ),
      PokemonTypeStyle(
        cardColor: AppColors.cardWater,
        chipColor: AppColors.chipWater,
        chipTextColor: Colors.white,
        icon: Icons.water_drop_outlined,
      ),
      PokemonTypeStyle(
        cardColor: AppColors.cardElectric,
        chipColor: AppColors.chipElectric,
        chipTextColor: AppColors.onSurface,
        icon: Icons.bolt_outlined,
      ),
    ];
    return styles[index % styles.length];
  }

  static PokemonTypeStyle forTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'grass':
        return forCardIndex(0);
      case 'fire':
        return forCardIndex(1);
      case 'water':
        return forCardIndex(2);
      case 'electric':
        return forCardIndex(3);
      case 'flying':
        return const PokemonTypeStyle(
          cardColor: AppColors.cardFire,
          chipColor: AppColors.chipFlying,
          chipTextColor: Colors.white,
          icon: Icons.air_outlined,
        );
      case 'poison':
        return const PokemonTypeStyle(
          cardColor: AppColors.cardGrass,
          chipColor: AppColors.chipPoison,
          chipTextColor: Colors.white,
          icon: Icons.bubble_chart_outlined,
        );
      case 'bug':
        return const PokemonTypeStyle(
          cardColor: AppColors.cardGrass,
          chipColor: Color(0xFF91C12F),
          chipTextColor: Colors.white,
          icon: Icons.bug_report_outlined,
        );
      case 'normal':
        return const PokemonTypeStyle(
          cardColor: AppColors.surfaceContainerLow,
          chipColor: AppColors.chipNormal,
          chipTextColor: Colors.white,
          icon: Icons.catching_pokemon,
        );
      case 'psychic':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFF5E8FF),
          chipColor: Color(0xFFEE599E),
          chipTextColor: Colors.white,
          icon: Icons.psychology_outlined,
        );
      case 'ground':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFF5EDE3),
          chipColor: Color(0xFFDBA252),
          chipTextColor: Colors.white,
          icon: Icons.landscape_outlined,
        );
      case 'rock':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFEDE9E0),
          chipColor: Color(0xFFC5B489),
          chipTextColor: Colors.white,
          icon: Icons.terrain_outlined,
        );
      case 'ghost':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFE8E4F5),
          chipColor: Color(0xFF735797),
          chipTextColor: Colors.white,
          icon: Icons.visibility_off_outlined,
        );
      case 'fighting':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFFDE9E4),
          chipColor: Color(0xFFCE4069),
          chipTextColor: Colors.white,
          icon: Icons.sports_martial_arts_outlined,
        );
      case 'ice':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFE0F7FA),
          chipColor: Color(0xFF51C4E7),
          chipTextColor: Colors.white,
          icon: Icons.ac_unit_outlined,
        );
      case 'dragon':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFE8E4FF),
          chipColor: Color(0xFF7038F8),
          chipTextColor: Colors.white,
          icon: Icons.whatshot_outlined,
        );
      case 'dark':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFE8E4E0),
          chipColor: Color(0xFF705746),
          chipTextColor: Colors.white,
          icon: Icons.dark_mode_outlined,
        );
      case 'steel':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFE8EDF2),
          chipColor: Color(0xFFB7B7CE),
          chipTextColor: AppColors.onSurface,
          icon: Icons.shield_outlined,
        );
      case 'fairy':
        return const PokemonTypeStyle(
          cardColor: Color(0xFFFFE8F5),
          chipColor: Color(0xFFD685AD),
          chipTextColor: Colors.white,
          icon: Icons.auto_awesome_outlined,
        );
      default:
        return const PokemonTypeStyle(
          cardColor: AppColors.surfaceContainerLow,
          chipColor: AppColors.chipNormal,
          chipTextColor: Colors.white,
          icon: Icons.catching_pokemon,
        );
    }
  }

  static List<Color> heroGradientForType(String? type) {
    final style = type == null ? forCardIndex(1) : forTypeName(type);
    if (style.chipColor == AppColors.chipFire) {
      return [AppColors.fireGradientStart, AppColors.fireGradientEnd];
    }
    if (style.chipColor == AppColors.chipWater) {
      return [const Color(0xFF76BDFE), const Color(0xFF4A90E2)];
    }
    if (style.chipColor == AppColors.chipGrass) {
      return [const Color(0xFF48D0B0), const Color(0xFF2EAF8F)];
    }
    if (style.chipColor == AppColors.chipElectric) {
      return [const Color(0xFFFFCE4B), const Color(0xFFFFB020)];
    }
    return [AppColors.primaryContainer, AppColors.primary];
  }
}
