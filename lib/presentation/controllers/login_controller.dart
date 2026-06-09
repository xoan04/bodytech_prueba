import 'package:bodytech/core/constants/app_routes.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/utils/view_state.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  LoginController(this._authRepository);

  final AuthRepository _authRepository;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final Rx<ViewState> state = ViewState.initial.obs;
  final RxString errorMessage = ''.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> signIn() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    state.value = ViewState.loading;
    errorMessage.value = '';

    try {
      await _authRepository.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      state.value = ViewState.success;
      Get.offAllNamed(AppRoutes.home);
    } on AuthFailure catch (e) {
      state.value = ViewState.error;
      errorMessage.value = e.message;
    }
  }

  void goToRegister() => Get.toNamed(AppRoutes.register);
}
