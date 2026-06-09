import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/domain/entities/pokemon_list_item.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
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

  final Rx<ViewState> state = ViewState.initial.obs;
  final RxList<PokemonListItem> pokemonList = <PokemonListItem>[].obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPokemon();
  }

  Future<void> loadPokemon() async {
    state.value = ViewState.loading;
    errorMessage.value = '';
    isOfflineMode.value = !(await _networkInfo.isConnected);

    try {
      final items = await _pokemonRepository.getPokemonList();
      pokemonList.assignAll(items);
      state.value = items.isEmpty ? ViewState.empty : ViewState.success;
      if (isOfflineMode.value && items.isNotEmpty) {
        state.value = ViewState.offline;
      }
    } on NetworkFailure catch (e) {
      pokemonList.clear();
      state.value = ViewState.offline;
      errorMessage.value = e.message;
    } on ServerFailure catch (e) {
      pokemonList.clear();
      state.value = ViewState.error;
      errorMessage.value = e.message;
    } on EmptyFailure catch (e) {
      pokemonList.clear();
      state.value = ViewState.empty;
      errorMessage.value = e.message;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }
}
