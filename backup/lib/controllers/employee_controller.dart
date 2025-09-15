import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class EmployeeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  // Success message
  final RxString successMessage = ''.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // Get all employees for current organization
  List<UserModel> getEmployeesForCurrentOrg() {
    if (_authService.user == null || !_authService.isAdmin) {
      return [];
    }

    return _authService.getUsersByOrg(_authService.user!.orgId);
  }

  // Create new employee
  Future<bool> createEmployee() async {
    if (_authService.user == null || !_authService.isAdmin) {
      errorMessage.value = 'You do not have permission to perform this action';
      return false;
    }

    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      errorMessage.value = 'All fields are required';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      // Generate a unique ID for the employee
      final empId = 'EMP${DateTime.now().millisecondsSinceEpoch}';

      // Create employee model
      final employee = UserModel(
        id: empId,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        role: 'employee',
        orgId: _authService.user!.orgId,
      );

      // Create employee
      final success = await _authService.createUser(employee);

      if (success) {
        // Clear form
        nameController.clear();
        emailController.clear();
        passwordController.clear();

        successMessage.value = 'Employee created successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to create employee';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
