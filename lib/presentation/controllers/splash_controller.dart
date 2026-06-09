import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  SplashController(this._authRepository);

  final AuthRepository _authRepository;

  final Rx<ViewState> state = ViewState.loading.obs;

  @override
  void onInit() {
    super.onInit();
    _resolveInitialRoute();
  }

  Future<void> _resolveInitialRoute() async {
    state.value = ViewState.loading;
    final hasSession = await _authRepository.hasActiveSession();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (hasSession) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
