import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/core/constants/api_constants.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/core/utils/pokemon_type_style.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';
import 'package:bodytech/domain/entities/user_session.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  HomeController({
    required PokemonRepository pokemonRepository,
    required AuthRepository authRepository,
    required NetworkInfo networkInfo,
  })  : _pokemonRepository = pokemonRepository,
        _authRepository = authRepository,
        _networkInfo = networkInfo;

  final PokemonRepository _pokemonRepository;
  final AuthRepository _authRepository;
  final NetworkInfo _networkInfo;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  final Rx<ViewState> state = ViewState.initial.obs;
  final RxList<PokemonListItem> allPokemonList = <PokemonListItem>[].obs;
  final RxString searchQuery = ''.obs;
  final RxList<String> selectedTypes = <String>[].obs;
  final RxInt displayCount = 0.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isEnrichingTypes = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineMode = false.obs;
  final Rxn<UserSession> userSession = Rxn<UserSession>();

  List<String> get availableTypes {
    final types = <String>{};
    for (final pokemon in allPokemonList) {
      types.addAll(pokemon.types);
    }
    final sorted = types.toList()..sort();
    return sorted;
  }

  List<PokemonListItem> get visiblePokemonList {
    final query = searchQuery.value.trim().toLowerCase();
    var items = List<PokemonListItem>.from(allPokemonList);

    if (selectedTypes.isNotEmpty) {
      items = items
          .where(
            (pokemon) =>
                pokemon.types.any((type) => selectedTypes.contains(type)),
          )
          .toList();
    }

    if (query.isNotEmpty) {
      final idQuery = int.tryParse(query.replaceAll('#', '').trim());
      items = items.where((pokemon) {
        if (idQuery != null) {
          return pokemon.id == idQuery ||
              pokemon.id.toString().contains(query.replaceAll('#', ''));
        }
        return pokemon.name.toLowerCase().contains(query);
      }).toList();
    }

    items.sort((a, b) => a.id.compareTo(b.id));
    return items;
  }

  List<PokemonListItem> get displayedPokemonList {
    final items = visiblePokemonList;
    if (displayCount.value >= items.length) return items;
    return items.take(displayCount.value).toList(growable: false);
  }

  bool get hasMoreToLoad => displayCount.value < visiblePokemonList.length;

  bool get hasActiveFilters =>
      searchQuery.value.trim().isNotEmpty || selectedTypes.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    scrollController.addListener(_onScroll);
    loadPokemon();
    loadUserSession();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients || isLoadingMore.value) return;

    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      loadMorePokemon();
    }
  }

  Future<void> loadUserSession() async {
    userSession.value = await _authRepository.getCachedSession();
  }

  Future<void> loadPokemon() async {
    state.value = ViewState.loading;
    errorMessage.value = '';
    isLoadingMore.value = false;
    isEnrichingTypes.value = false;
    displayCount.value = 0;
    isOfflineMode.value = !(await _networkInfo.isConnected);

    try {
      final items = await _pokemonRepository.getPokemonList();
      allPokemonList.assignAll(items);
      state.value = items.isEmpty ? ViewState.empty : ViewState.success;
      if (isOfflineMode.value && items.isNotEmpty) {
        state.value = ViewState.offline;
      }

      if (items.isEmpty) return;

      if (isOfflineMode.value) {
        displayCount.value = visiblePokemonList.length;
        return;
      }

      displayCount.value = _initialDisplayCount;
      await _enrichTypesForDisplayedItems();
    } on NetworkFailure catch (e) {
      allPokemonList.clear();
      displayCount.value = 0;
      state.value = ViewState.offline;
      errorMessage.value = e.message;
    } on ServerFailure catch (e) {
      allPokemonList.clear();
      displayCount.value = 0;
      state.value = ViewState.error;
      errorMessage.value = e.message;
    } on EmptyFailure catch (e) {
      allPokemonList.clear();
      displayCount.value = 0;
      state.value = ViewState.empty;
      errorMessage.value = e.message;
    }
  }

  int get _initialDisplayCount {
    final total = allPokemonList.length;
    if (total <= ApiConstants.homeInitialBatch) return total;
    return ApiConstants.homeInitialBatch;
  }

  Future<void> loadMorePokemon() async {
    if (isLoadingMore.value || !hasMoreToLoad || isOfflineMode.value) return;

    isLoadingMore.value = true;
    final previousCount = displayCount.value;
    displayCount.value = _nextDisplayCount;

    try {
      await _enrichTypesForRange(previousCount, displayCount.value);
    } finally {
      isLoadingMore.value = false;
    }
  }

  int get _nextDisplayCount {
    final total = visiblePokemonList.length;
    return (displayCount.value + ApiConstants.homeLoadMoreBatch).clamp(0, total);
  }

  Future<void> _enrichTypesForDisplayedItems() async {
    await _enrichTypesForRange(0, displayCount.value);
  }

  Future<void> _enrichTypesForRange(int start, int end) async {
    if (isOfflineMode.value) return;

    final slice = visiblePokemonList
        .skip(start)
        .take(end - start)
        .where((pokemon) => pokemon.types.isEmpty)
        .toList(growable: false);

    if (slice.isEmpty) {
      await _persistListIfComplete();
      return;
    }

    isEnrichingTypes.value = true;
    try {
      final enriched = await _pokemonRepository.enrichListItemsWithTypes(slice);
      _mergeEnrichedItems(enriched);
      await _persistListIfComplete();
    } finally {
      isEnrichingTypes.value = false;
    }
  }

  void _mergeEnrichedItems(List<PokemonListItem> enriched) {
    for (final item in enriched) {
      final index = allPokemonList.indexWhere((pokemon) => pokemon.id == item.id);
      if (index >= 0) {
        allPokemonList[index] = item;
      }
    }
  }

  Future<void> _persistListIfComplete() async {
    if (isOfflineMode.value) return;
    if (allPokemonList.any((pokemon) => pokemon.types.isEmpty)) return;
    await _pokemonRepository.savePokemonList(allPokemonList.toList());
  }

  void openProfileDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  void openFilterSheet() {
    Get.bottomSheet(
      _TypeFilterSheet(controller: this),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void toggleTypeFilter(String type) {
    if (selectedTypes.contains(type)) {
      selectedTypes.remove(type);
    } else {
      selectedTypes.add(type);
    }
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedTypes.clear();
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }
}

class _TypeFilterSheet extends StatelessWidget {
  const _TypeFilterSheet({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Filtrar por tipo', style: AppTextStyles.headlineMd),
          const SizedBox(height: 8),
          Text(
            'Selecciona uno o más tipos. Se muestran Pokémon que coincidan con alguno.',
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: 20),
          Flexible(
            child: Obx(() {
              final types = controller.availableTypes;
              if (types.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No hay tipos disponibles. Actualiza el listado.',
                      style: AppTextStyles.bodyMd,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: types.map((type) {
                    final selected = controller.selectedTypes.contains(type);
                    final style = PokemonTypeStyle.forTypeName(type);
                    final label = type[0].toUpperCase() + type.substring(1);

                    return FilterChip(
                      selected: selected,
                      showCheckmark: false,
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            style.icon,
                            size: 14,
                            color: selected
                                ? style.chipTextColor
                                : style.chipColor,
                          ),
                          const SizedBox(width: 6),
                          Text(label),
                        ],
                      ),
                      selectedColor: style.chipColor,
                      labelStyle: AppTextStyles.labelLg.copyWith(
                        color: selected
                            ? style.chipTextColor
                            : AppColors.onSurface,
                      ),
                      side: BorderSide(
                        color: selected
                            ? style.chipColor
                            : AppColors.outlineVariant,
                      ),
                      onSelected: (_) => controller.toggleTypeFilter(type),
                    );
                  }).toList(),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: controller.hasActiveFilters
                        ? controller.clearFilters
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.35),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Limpiar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: Get.back,
                    child: const Text('Aplicar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
