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
          return _MessageView(
            icon: Icons.inbox_outlined,
            message: emptyMessage,
            onRetry: onRetry,
          );
        case ViewState.error:
          return _MessageView(
            icon: Icons.error_outline,
            message: 'Ocurrió un error',
            onRetry: onRetry,
          );
        case ViewState.offline:
          return Column(
            children: [
              MaterialBanner(
                content: Text(offlineMessage),
                leading: const Icon(Icons.wifi_off),
                backgroundColor: Colors.orange.shade50,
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

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
