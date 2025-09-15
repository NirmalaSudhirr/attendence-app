import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/organization_controller.dart';
import '../../../models/organization_model.dart';

class OrganizationManagementTab extends StatefulWidget {
  const OrganizationManagementTab({Key? key}) : super(key: key);

  @override
  State<OrganizationManagementTab> createState() =>
      _OrganizationManagementTabState();
}

class _OrganizationManagementTabState extends State<OrganizationManagementTab> {
  final OrganizationController organizationController =
      Get.find<OrganizationController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Obx(() => _buildContent()),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Organization Form
          _buildAddOrganizationForm(),
          const SizedBox(height: 24.0),

          // Organizations List
          const Text(
            'Organizations',
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          _buildOrganizationsList(),
        ],
      ),
    );
  }

  Widget _buildAddOrganizationForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Organization',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: organizationController.nameController,
              decoration: const InputDecoration(
                labelText: 'Organization Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: organizationController.addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16.0),
            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton.icon(
                onPressed:
                    organizationController.isLoading.value
                        ? null
                        : () => organizationController.createOrganization(),
                icon: const Icon(Icons.add_business),
                label: const Text('Add Organization'),
              ),
            ),
            const SizedBox(height: 16.0),
            // Error message
            if (organizationController.errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.red.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        organizationController.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            // Success message
            if (organizationController.successMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.green.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        organizationController.successMessage.value,
                        style: const TextStyle(color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrganizationsList() {
    final organizations = organizationController.organizations;

    if (organizations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No organizations added yet'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: organizations.length,
      itemBuilder: (context, index) {
        final organization = organizations[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            title: Text(organization.name),
            subtitle: Text(organization.address),
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.business, color: Colors.white),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditDialog(organization),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDeleteOrganization(organization),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(OrganizationModel organization) {
    final nameController = TextEditingController(text: organization.name);
    final addressController = TextEditingController(text: organization.address);

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Organization'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Organization Name'),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: 'Address'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final updatedOrganization = OrganizationModel(
                id: organization.id,
                name: nameController.text,
                address: addressController.text,
                createdBy: organization.createdBy,
              );

              final success = await organizationController.updateOrganization(
                updatedOrganization,
              );

              if (success) {
                Get.back();
                Get.snackbar(
                  'Success',
                  'Organization updated successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } else {
                Get.back();
                Get.snackbar(
                  'Error',
                  organizationController.errorMessage.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteOrganization(OrganizationModel organization) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Organization'),
        content: Text(
          'Are you sure you want to delete ${organization.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              final success = await organizationController.deleteOrganization(
                organization.id,
              );

              if (success) {
                Get.snackbar(
                  'Success',
                  'Organization deleted successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } else {
                Get.snackbar(
                  'Error',
                  organizationController.errorMessage.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
