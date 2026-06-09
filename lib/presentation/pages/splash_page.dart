import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/presentation/controllers/splash_controller.dart';
import 'package:bodytech/presentation/widgets/pokeball_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      init: SplashController(Get.find<AuthRepository>()),
      builder: (controller) {
        return Scaffold(
          body: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [
                      AppColors.primaryContainer.withValues(alpha: 0.25),
                      AppColors.background,
                    ],
                  ),
                ),
                child: const SizedBox.expand(),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: AppColors.shadowL2,
                      ),
                      child: Icon(
                        Icons.catching_pokemon,
                        size: 64,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Pocket Scholar',
                      style: AppTextStyles.headlineLgMobile,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'BodyTech Pokédex',
                      style: AppTextStyles.bodyMd,
                    ),
                    const SizedBox(height: 40),
                    const PokeballLoader(
                      size: 56,
                      message: 'Iniciando aventura...',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
