import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/organization_model.dart';
import '../services/organization_service.dart';
import '../services/auth_service.dart';

class OrganizationController extends GetxController {
  final OrganizationService _organizationService =
      Get.find<OrganizationService>();
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final nameController = TextEditingController();
  final addressController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  // Success message
  final RxString successMessage = ''.obs;

  // Get all organizations
  List<OrganizationModel> get organizations =>
      _organizationService.getAllOrganizations();

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    super.onClose();
  }

  // Create new organization
  Future<bool> createOrganization() async {
    if (nameController.text.isEmpty || addressController.text.isEmpty) {
      errorMessage.value = 'All fields are required';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      // Generate a unique ID for the organization
      final orgId = 'ORG${DateTime.now().millisecondsSinceEpoch}';

      // Create organization model
      final organization = OrganizationModel(
        id: orgId,
        name: nameController.text.trim(),
        address: addressController.text.trim(),
        createdBy: _authService.user!.id,
      );

      // Create organization
      final success = await _organizationService.createOrganization(
        organization,
      );

      if (success) {
        // Clear form
        nameController.clear();
        addressController.clear();

        successMessage.value = 'Organization created successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to create organization';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update organization
  Future<bool> updateOrganization(OrganizationModel organization) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _organizationService.updateOrganization(
        organization,
      );

      if (success) {
        successMessage.value = 'Organization updated successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to update organization';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete organization
  Future<bool> deleteOrganization(String id) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _organizationService.deleteOrganization(id);

      if (success) {
        successMessage.value = 'Organization deleted successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to delete organization';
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
