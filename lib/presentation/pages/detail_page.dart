import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/core/utils/pokemon_type_style.dart';
import 'package:bodytech/domain/entities/pokemon_move.dart';
import 'package:bodytech/presentation/controllers/detail_controller.dart';
import 'package:bodytech/presentation/widgets/pokemon_detail_skeleton.dart';
import 'package:bodytech/presentation/widgets/state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DetailPage extends GetView<DetailController> {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StateView(
        state: controller.state,
        onRetry: controller.loadDetail,
        loadingWidget: const PokemonDetailSkeleton(),
        loadingMessage: 'Analizando Pokémon...',
        child: Obx(() {
          final pokemon = controller.pokemon.value;
          if (pokemon == null) return const SizedBox.shrink();

          final primaryType =
              pokemon.types.isNotEmpty ? pokemon.types.first : null;
          final gradient = PokemonTypeStyle.heroGradientForType(primaryType);
          final typeStyle = primaryType == null
              ? PokemonTypeStyle.forCardIndex(1)
              : PokemonTypeStyle.forTypeName(primaryType);
          final name =
              pokemon.name[0].toUpperCase() + pokemon.name.substring(1);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 340,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: gradient,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -40,
                            right: -40,
                            child: Icon(
                              typeStyle.icon,
                              size: 220,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  _GlassIconButton(
                                    icon: Icons.arrow_back,
                                    onPressed: Get.back,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Transform.translate(
                              offset: const Offset(0, 48),
                              child: Image.network(
                                pokemon.imageUrl,
                                height: 200,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.catching_pokemon,
                                  size: 120,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                      child: Column(
                        children: [
                          Text(
                            name,
                            style: AppTextStyles.headlineLgMobile,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '#${pokemon.id.toString().padLeft(3, '0')}',
                            style: AppTextStyles.labelLg.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            alignment: WrapAlignment.center,
                            children: pokemon.types.map((type) {
                              final style = PokemonTypeStyle.forTypeName(type);
                              return _TypeChip(
                                label: type[0].toUpperCase() + type.substring(1),
                                style: style,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _BentoCard(
                                  icon: Icons.height,
                                  label: 'Altura',
                                  value: '${pokemon.height / 10} m',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _BentoCard(
                                  icon: Icons.monitor_weight_outlined,
                                  label: 'Peso',
                                  value: '${pokemon.weight / 10} kg',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Estadísticas base',
                              style: AppTextStyles.titleLg,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...pokemon.stats.map(
                            (stat) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _StatRow(
                                name: stat.name,
                                value: stat.baseStat,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Movimientos por nivel (${pokemon.moves.length})',
                              style: AppTextStyles.titleLg,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (pokemon.moves.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'No hay movimientos disponibles.',
                                style: AppTextStyles.bodyMd,
                              ),
                            )
                          else
                            ...pokemon.moves.map(
                              (move) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _MoveTile(move: move),
                              ),
                            ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.2),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.label, required this.style});

  final String label;
  final PokemonTypeStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: style.chipColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.chipTextColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelLg.copyWith(
              color: style.chipTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowL1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.labelLg),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleLg),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.name, required this.value});

  final String name;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            name.toUpperCase(),
            style: AppTextStyles.labelMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (value / 200).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceContainerHigh,
              color: AppColors.statBar,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            style: AppTextStyles.labelLg,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _MoveTile extends StatelessWidget {
  const _MoveTile({required this.move});

  final PokemonMove move;

  @override
  Widget build(BuildContext context) {
    final displayName = move.name
        .split('-')
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
    final typeStyle = move.type != null
        ? PokemonTypeStyle.forTypeName(move.type!)
        : PokemonTypeStyle.forTypeName('normal');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowL1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(displayName, style: AppTextStyles.titleLg),
              ),
              if (move.type != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: typeStyle.chipColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    move.type![0].toUpperCase() + move.type!.substring(1),
                    style: AppTextStyles.labelMd.copyWith(
                      color: typeStyle.chipTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _MoveStat(label: 'Poder', value: _formatStat(move.power)),
              _MoveStat(label: 'Precisión', value: _formatStat(move.accuracy)),
              _MoveStat(label: 'PP', value: move.pp?.toString() ?? '—'),
              if (move.damageClass != null)
                _MoveStat(
                  label: 'Clase',
                  value: _formatDamageClass(move.damageClass!),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _learnLabel(move),
            style: AppTextStyles.labelMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _formatStat(int? value) {
    if (value == null) return '—';
    return value == 0 ? '—' : '$value';
  }

  String _formatDamageClass(String value) {
    switch (value) {
      case 'physical':
        return 'Físico';
      case 'special':
        return 'Especial';
      case 'status':
        return 'Estado';
      default:
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String _learnLabel(PokemonMove move) {
    switch (move.learnMethod) {
      case 'level-up':
        return 'Aprendido al nivel ${move.levelLearnedAt ?? '—'}';
      case 'machine':
        return 'Aprendido por MT/MO';
      case 'egg':
        return 'Movimiento huevo';
      case 'tutor':
        return 'Movimiento tutor';
      default:
        return 'Método: ${move.learnMethod}';
    }
  }
}

class _MoveStat extends StatelessWidget {
  const _MoveStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: AppTextStyles.labelMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          TextSpan(
            text: value,
            style: AppTextStyles.labelMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
