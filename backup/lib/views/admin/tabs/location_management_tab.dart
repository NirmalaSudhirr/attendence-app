import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/location_controller.dart';
import '../../../models/location_model.dart';

class LocationManagementTab extends StatefulWidget {
  const LocationManagementTab({Key? key}) : super(key: key);

  @override
  State<LocationManagementTab> createState() => _LocationManagementTabState();
}

class _LocationManagementTabState extends State<LocationManagementTab> {
  final LocationController locationController = Get.find<LocationController>();

  @override
  void initState() {
    super.initState();
    // Get current location when tab is opened
    locationController.getCurrentLocation();
  }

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
          // Add Location Form
          _buildAddLocationForm(),
          const SizedBox(height: 24.0),

          // Current Location Display
          if (locationController.currentPosition.value != null)
            _buildCurrentLocationDisplay(),
          const SizedBox(height: 24.0),

          // Locations List
          const Text(
            'Managed Locations',
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          _buildLocationsList(),
        ],
      ),
    );
  }

  Widget _buildAddLocationForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Location',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: locationController.nameController,
              decoration: const InputDecoration(
                labelText: 'Location Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: locationController.latitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    controller: locationController.longitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: locationController.radiusController,
              decoration: const InputDecoration(
                labelText: 'Radius (in meters)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        locationController.currentPosition.value == null
                            ? null
                            : () =>
                                locationController.fillWithCurrentLocation(),
                    icon: const Icon(Icons.my_location),
                    label: const Text('Use Current Location'),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        locationController.isLoading.value
                            ? null
                            : () => locationController.createLocation(),
                    icon: const Icon(Icons.add_location),
                    label: const Text('Add Location'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            // Error message
            if (locationController.errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.red.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        locationController.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            // Success message
            if (locationController.successMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.green.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        locationController.successMessage.value,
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

  Widget _buildCurrentLocationDisplay() {
    final position = locationController.currentPosition.value!;

    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Location',
              style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.blue),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Latitude: ${position.latitude.toStringAsFixed(6)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.blue),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Longitude: ${position.longitude.toStringAsFixed(6)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => locationController.getCurrentLocation(),
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Location'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationsList() {
    final locations = locationController.getLocationsForCurrentOrg();

    if (locations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No locations added yet'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: locations.length,
      itemBuilder: (context, index) {
        final location = locations[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            title: Text(location.name),
            subtitle: Text(
              'Lat: ${location.latitude.toStringAsFixed(6)}, '
              'Long: ${location.longitude.toStringAsFixed(6)}, '
              'Radius: ${location.radius.toInt()}m',
            ),
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.location_on, color: Colors.white),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDeleteLocation(location),
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteLocation(LocationModel location) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Location'),
        content: Text(
          'Are you sure you want to delete ${location.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              final success = await locationController.deleteLocation(
                location.id,
              );

              if (success) {
                Get.snackbar(
                  'Success',
                  'Location deleted successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } else {
                Get.snackbar(
                  'Error',
                  locationController.errorMessage.value,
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
