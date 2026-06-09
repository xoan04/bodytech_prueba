import 'package:bodytech/presentation/controllers/home_controller.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:get/get.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        pokemonRepository: Get.find<PokemonRepository>(),
        authRepository: Get.find<AuthRepository>(),
        networkInfo: Get.find<NetworkInfo>(),
      ),
    );
  }
}
