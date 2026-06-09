import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/presentation/controllers/home_controller.dart';
import 'package:bodytech/presentation/widgets/fade_in_item.dart';
import 'package:bodytech/presentation/widgets/home_profile_drawer.dart';
import 'package:bodytech/presentation/widgets/pokemon_grid_card.dart';
import 'package:bodytech/presentation/widgets/pokemon_list_skeleton.dart';
import 'package:bodytech/presentation/widgets/state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: controller.scaffoldKey,
      drawer: HomeProfileDrawer(controller: controller),
      body: StateView(
        state: controller.state,
        onRetry: controller.loadPokemon,
        loadingWidget: const PokemonListSkeleton(),
        child: RefreshIndicator(
          onRefresh: controller.loadPokemon,
          color: AppColors.primary,
          child: CustomScrollView(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                automaticallyImplyLeading: false,
                backgroundColor: AppColors.background.withValues(alpha: 0.85),
                surfaceTintColor: Colors.transparent,
                leading: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: controller.openProfileDrawer,
                    customBorder: const CircleBorder(),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceContainerHighest,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Obx(() {
                        final email =
                            controller.userSession.value?.email ?? '';
                        final initial =
                            email.isNotEmpty ? email[0].toUpperCase() : null;
                        return Center(
                          child: initial != null
                              ? Text(
                                  initial,
                                  style: AppTextStyles.labelLg.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                        );
                      }),
                    ),
                  ),
                ),
                leadingWidth: 56,
                title: Text('Pokédex', style: AppTextStyles.headlineLgMobile),
                actions: [
                  IconButton(
                    onPressed: controller.loadPokemon,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Actualizar',
                    color: AppColors.primary,
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'Explora el mundo Pokémon',
                      style: AppTextStyles.headlineMd,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consulta Pokémon por nombre o número de la Pokédex Nacional.',
                      style: AppTextStyles.bodyMd,
                    ),
                    const SizedBox(height: 24),
                    _SearchAndFilterBar(controller: controller),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
              Obx(() {
                controller.displayCount.value;
                controller.isLoadingMore.value;
                final items = controller.displayedPokemonList;
                final filtered = controller.visiblePokemonList;
                if (filtered.isEmpty && controller.allPokemonList.isNotEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: AppColors.primary.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Sin resultados',
                              style: AppTextStyles.headlineMd,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Prueba otro nombre, tipo o restablece los filtros.',
                              style: AppTextStyles.bodyMd,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: controller.clearFilters,
                              child: const Text('Restablecer filtros'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.82,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final pokemon = items[index];
                        return FadeInItem(
                          index: index,
                          child: PokemonGridCard(
                            pokemon: pokemon,
                            onTap: () => Get.toNamed(
                              AppRoutes.detail,
                              arguments: pokemon.id,
                            ),
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                );
              }),
              Obx(() {
                if (!controller.isLoadingMore.value &&
                    !controller.isEnrichingTypes.value) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }

                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  const _SearchAndFilterBar({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              boxShadow: AppColors.shadowL2,
            ),
            child: TextField(
              controller: controller.searchController,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurface),
              decoration: InputDecoration(
                hintText: '¿Qué Pokémon buscas?',
                hintStyle: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.outline,
                ),
                prefixIcon: Icon(Icons.search, color: AppColors.onSurfaceVariant),
                suffixIcon: Obx(() {
                  if (controller.searchQuery.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    onPressed: controller.searchController.clear,
                    icon: Icon(
                      Icons.close,
                      color: AppColors.onSurfaceVariant,
                    ),
                  );
                }),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(
          () {
            controller.searchQuery.value;
            controller.selectedTypes.length;
            final hasFilters = controller.hasActiveFilters;
            return Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              elevation: 0,
              shadowColor: AppColors.primary.withValues(alpha: 0.15),
              child: InkWell(
                onTap: controller.openFilterSheet,
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppColors.shadowL2,
                    border: hasFilters
                        ? Border.all(color: AppColors.secondaryContainer, width: 2)
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.tune, color: AppColors.onPrimary),
                      if (hasFilters)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
