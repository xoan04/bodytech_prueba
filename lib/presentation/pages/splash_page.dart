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
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.catching_pokemon,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'BodyTech Pokédex',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 32),
                  const PokeballLoader(
                    size: 64,
                    message: 'Iniciando aventura...',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
