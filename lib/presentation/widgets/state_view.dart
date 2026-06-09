import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/presentation/widgets/pokeball_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StateView extends StatelessWidget {
  const StateView({
    required this.state,
    required this.onRetry,
    required this.child,
    this.loadingWidget,
    this.loadingMessage,
    this.emptyMessage = 'No hay datos disponibles',
    this.offlineMessage = 'Mostrando datos guardados sin conexión',
    super.key,
  });

  final Rx<ViewState> state;
  final VoidCallback onRetry;
  final Widget child;
  final Widget? loadingWidget;
  final String? loadingMessage;
  final String emptyMessage;
  final String offlineMessage;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (state.value) {
        case ViewState.loading:
        case ViewState.initial:
          return loadingWidget ??
              Center(
                child: PokeballLoader(
                  message: loadingMessage ?? 'Capturando datos...',
                ),
              );
        case ViewState.empty:
          return _StateMessageView(
            icon: Icons.inbox_outlined,
            iconColor: AppColors.primary.withValues(alpha: 0.4),
            title: 'Sin resultados',
            message: emptyMessage,
            onRetry: onRetry,
          );
        case ViewState.error:
          return _StateMessageView(
            icon: Icons.cloud_off_outlined,
            iconColor: AppColors.error.withValues(alpha: 0.7),
            title: 'Algo salió mal',
            message: 'No pudimos cargar los datos. Revisa tu conexión e inténtalo de nuevo.',
            onRetry: onRetry,
          );
        case ViewState.offline:
          return Column(
            children: [
              MaterialBanner(
                content: Text(offlineMessage, style: AppTextStyles.bodyMd),
                leading: Icon(Icons.wifi_off, color: AppColors.tertiary),
                backgroundColor: AppColors.surfaceContainerHigh,
                actions: [
                  TextButton(onPressed: onRetry, child: const Text('Reintentar')),
                ],
              ),
              Expanded(child: child),
            ],
          );
        case ViewState.success:
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            child: KeyedSubtree(
              key: const ValueKey('content'),
              child: child,
            ),
          );
      }
    });
  }
}

class _StateMessageView extends StatelessWidget {
  const _StateMessageView({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(title, style: AppTextStyles.headlineMd, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: AppTextStyles.bodyMd, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(160, 48),
              ),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
