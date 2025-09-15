import 'package:get/get.dart';
import '../models/organization_model.dart';

class OrganizationService extends GetxService {
  // Observable list of organizations
  final RxList<OrganizationModel> organizations = <OrganizationModel>[].obs;

  // Mock organization data
  final List<OrganizationModel> _mockOrganizations = [
    OrganizationModel(
      id: 'ORG001',
      name: 'Example Company',
      address: '123 Main St, City',
      createdBy: 'SU001',
    ),
  ];

  // Initialize service
  Future<OrganizationService> init() async {
    // Load mock data
    organizations.assignAll(_mockOrganizations);
    return this;
  }

  // Get all organizations
  List<OrganizationModel> getAllOrganizations() {
    return organizations;
  }

  // Get organization by ID
  OrganizationModel? getOrganizationById(String id) {
    try {
      return organizations.firstWhere((org) => org.id == id);
    } catch (e) {
      return null;
    }
  }

  // Create new organization (for super user)
  Future<bool> createOrganization(OrganizationModel organization) async {
    try {
      // Check if organization ID is already in use
      final exists = organizations.any((org) => org.id == organization.id);

      if (exists) {
        return false;
      }

      // Add organization to list
      organizations.add(organization);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Update organization
  Future<bool> updateOrganization(OrganizationModel organization) async {
    try {
      final index = organizations.indexWhere(
        (org) => org.id == organization.id,
      );

      if (index == -1) {
        return false;
      }

      organizations[index] = organization;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete organization
  Future<bool> deleteOrganization(String id) async {
    try {
      organizations.removeWhere((org) => org.id == id);
      return true;
    } catch (e) {
      return false;
    }
  }
}
