import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/domain/entities/pokemon_detail.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
import 'package:get/get.dart';

class DetailController extends GetxController {
  DetailController({
    required PokemonRepository pokemonRepository,
    required NetworkInfo networkInfo,
  })  : _pokemonRepository = pokemonRepository,
        _networkInfo = networkInfo;

  final PokemonRepository _pokemonRepository;
  final NetworkInfo _networkInfo;

  final Rx<ViewState> state = ViewState.initial.obs;
  final Rxn<PokemonDetail> pokemon = Rxn<PokemonDetail>();
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineMode = false.obs;

  late final int pokemonId;

  @override
  void onInit() {
    super.onInit();
    pokemonId = Get.arguments as int;
    loadDetail();
  }

  Future<void> loadDetail() async {
    state.value = ViewState.loading;
    errorMessage.value = '';
    isOfflineMode.value = !(await _networkInfo.isConnected);

    try {
      final detail = await _pokemonRepository.getPokemonDetail(pokemonId);
      pokemon.value = detail;
      state.value = ViewState.success;
      if (isOfflineMode.value) {
        state.value = ViewState.offline;
      }
    } on NetworkFailure catch (e) {
      state.value = ViewState.offline;
      errorMessage.value = e.message;
    } on ServerFailure catch (e) {
      state.value = ViewState.error;
      errorMessage.value = e.message;
    }
  }
}
