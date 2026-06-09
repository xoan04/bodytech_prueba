import 'package:bodytech/bindings/auth_binding.dart';
import 'package:bodytech/bindings/detail_binding.dart';
import 'package:bodytech/bindings/home_binding.dart';
import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/presentation/pages/detail_page.dart';
import 'package:bodytech/presentation/pages/home_page.dart';
import 'package:bodytech/presentation/pages/login_page.dart';
import 'package:bodytech/presentation/pages/register_page.dart';
import 'package:bodytech/presentation/pages/splash_page.dart';
import 'package:bodytech/routes/auth_middleware.dart';
import 'package:get/get.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailPage(),
      binding: DetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
