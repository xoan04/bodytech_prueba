import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:get/get.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  Future<GetNavConfig?> redirectDelegate(GetNavConfig route) async {
    final authRepository = Get.find<AuthRepository>();
    final hasSession = await authRepository.hasActiveSession();
    if (!hasSession) {
      return GetNavConfig.fromRoute(AppRoutes.login);
    }
    return null;
  }
}
