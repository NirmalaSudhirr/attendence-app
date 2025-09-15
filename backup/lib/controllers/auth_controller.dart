import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Text controllers for login form
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // Login method
  Future<void> login() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final bool success = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (success) {
        // Clear form
        emailController.clear();
        passwordController.clear();

        // Navigate to appropriate screen based on user role
        if (_authService.isSuperUser) {
          Get.offAllNamed(AppRoutes.superUserDashboard);
        } else if (_authService.isAdmin) {
          Get.offAllNamed(AppRoutes.adminDashboard);
        } else {
          Get.offAllNamed(AppRoutes.employeeDashboard);
        }
      } else {
        errorMessage.value = 'Invalid email or password';
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // Logout method
  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}
