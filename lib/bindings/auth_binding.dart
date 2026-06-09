import 'package:bodytech/presentation/controllers/login_controller.dart';
import 'package:bodytech/presentation/controllers/register_controller.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:get/get.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(Get.find<AuthRepository>()),
    );
    Get.lazyPut<RegisterController>(
      () => RegisterController(Get.find<AuthRepository>()),
    );
  }
}
