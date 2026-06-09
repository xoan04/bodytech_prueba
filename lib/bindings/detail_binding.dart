import 'package:bodytech/presentation/controllers/detail_controller.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:get/get.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailController>(
      () => DetailController(
        pokemonRepository: Get.find<PokemonRepository>(),
        networkInfo: Get.find<NetworkInfo>(),
      ),
    );
  }
}
