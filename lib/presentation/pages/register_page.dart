import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:bodytech/core/utils/validators.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/presentation/controllers/register_controller.dart';
import 'package:bodytech/presentation/widgets/auth_screen_layout.dart';
import 'package:bodytech/presentation/widgets/pokeball_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterPage extends GetView<RegisterController> {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      title: 'Pocket Scholar',
      subtitle: 'Descubre las maravillas del mundo Pokémon.',
      formTitle: 'Crear cuenta',
      formSubtitle: 'Únete a la aventura como Entrenador.',
      form: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LabeledField(
              label: 'Correo electrónico',
              child: TextFormField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'oak@pallet-town.com',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: Validators.email,
              ),
            ),
            const SizedBox(height: 16),
            _LabeledField(
              label: 'Contraseña (mín. 6 caracteres)',
              child: Obx(
                () => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: controller.togglePasswordVisibility,
                      icon: Icon(
                        controller.obscurePassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  validator: Validators.password,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (controller.errorMessage.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  controller.errorMessage.value,
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.error),
                ),
              );
            }),
            const SizedBox(height: 16),
            Obx(
              () => ElevatedButton(
                onPressed: controller.state.value.isLoading ? null : controller.signUp,
                child: controller.state.value.isLoading
                    ? const PokeballLoader(size: 28, light: true)
                    : const Text('Registrarme'),
              ),
            ),
          ],
        ),
      ),
      footer: TextButton(
        onPressed: controller.goToLogin,
        child: RichText(
          text: TextSpan(
            style: AppTextStyles.bodyMd,
            children: [
              const TextSpan(text: '¿Ya tienes cuenta? '),
              TextSpan(
                text: 'Inicia sesión',
                style: AppTextStyles.labelLg.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(label, style: AppTextStyles.labelLg),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppColors.shadowL1,
          ),
          child: child,
        ),
      ],
    );
  }
}
