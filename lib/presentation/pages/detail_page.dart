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
      appBar: AppBar(title: const Text('Detalle')),
      body: StateView(
        state: controller.state,
        onRetry: controller.loadDetail,
        loadingWidget: const PokemonDetailSkeleton(),
        loadingMessage: 'Analizando Pokémon...',
        child: Obx(() {
          final pokemon = controller.pokemon.value;
          if (pokemon == null) return const SizedBox.shrink();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Image.network(
                  pokemon.imageUrl,
                  height: 200,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 120),
                ),
                const SizedBox(height: 16),
                Text(
                  pokemon.name[0].toUpperCase() + pokemon.name.substring(1),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text('#${pokemon.id.toString().padLeft(3, '0')}'),
                const SizedBox(height: 24),
                _InfoRow(label: 'Altura', value: '${pokemon.height / 10} m'),
                _InfoRow(label: 'Peso', value: '${pokemon.weight / 10} kg'),
                _InfoRow(label: 'Tipos', value: pokemon.types.join(', ')),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Estadísticas base',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                ...pokemon.stats.map(
                  (stat) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(stat.name.toUpperCase()),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: stat.baseStat / 200,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${stat.baseStat}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }
}
