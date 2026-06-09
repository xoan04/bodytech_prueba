import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/presentation/controllers/home_controller.dart';
import 'package:bodytech/presentation/widgets/pokemon_list_tile.dart';
import 'package:bodytech/presentation/widgets/fade_in_item.dart';
import 'package:bodytech/presentation/widgets/pokemon_list_skeleton.dart';
import 'package:bodytech/presentation/widgets/state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        actions: [
          IconButton(
            onPressed: controller.loadPokemon,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
          IconButton(
            onPressed: controller.signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: StateView(
        state: controller.state,
        onRetry: controller.loadPokemon,
        loadingWidget: const PokemonListSkeleton(),
        child: Obx(
          () => RefreshIndicator(
            onRefresh: controller.loadPokemon,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: controller.pokemonList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final pokemon = controller.pokemonList[index];
                return FadeInItem(
                  index: index,
                  child: PokemonListTile(
                    pokemon: pokemon,
                    onTap: () => Get.toNamed(
                      AppRoutes.detail,
                      arguments: pokemon.id,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
