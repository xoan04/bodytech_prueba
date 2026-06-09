import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/presentation/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeProfileDrawer extends StatelessWidget {
  const HomeProfileDrawer({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  Text('Mi perfil', style: AppTextStyles.headlineMd),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                final session = controller.userSession.value;
                final email = session?.email ?? '—';
                final uid = session?.uid ?? '—';
                final initials = _initialsFromEmail(email);

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryContainer,
                              AppColors.primary,
                            ],
                          ),
                          boxShadow: AppColors.shadowL2,
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: AppTextStyles.headlineMd.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Entrenador',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: AppTextStyles.titleLg,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      _ProfileInfoTile(
                        icon: Icons.mail_outline,
                        label: 'Correo',
                        value: email,
                      ),
                      const SizedBox(height: 12),
                      _ProfileInfoTile(
                        icon: Icons.badge_outlined,
                        label: 'ID de usuario',
                        value: uid,
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _ProfileInfoTile(
                          icon: Icons.wifi_tethering,
                          label: 'Conexión',
                          value: controller.isOfflineMode.value
                              ? 'Sin conexión (modo offline)'
                              : 'En línea',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _ProfileInfoTile(
                          icon: Icons.catching_pokemon,
                          label: 'Pokémon en cache',
                          value: '${controller.allPokemonList.length}',
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      controller.loadPokemon();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Actualizar listado'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.35),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      controller.signOut();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initialsFromEmail(String email) {
    if (email == '—' || !email.contains('@')) return '?';
    final local = email.split('@').first;
    if (local.isEmpty) return '?';
    return local[0].toUpperCase();
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowL1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelLg),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
