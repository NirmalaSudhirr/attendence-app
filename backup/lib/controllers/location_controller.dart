import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/auth_service.dart';

class LocationController extends GetxController {
  final LocationService _locationService = Get.find<LocationService>();
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final nameController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final radiusController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  // Success message
  final RxString successMessage = ''.obs;

  // Current position
  final Rx<Position?> currentPosition = Rx<Position?>(null);

  // Is within allowed location
  final RxBool isWithinAllowedLocation = false.obs;

  // Current location (if within allowed)
  final Rx<LocationModel?> currentAllowedLocation = Rx<LocationModel?>(null);

  @override
  void onClose() {
    nameController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    radiusController.dispose();
    super.onClose();
  }

  // Get all locations for the current organization
  List<LocationModel> getLocationsForCurrentOrg() {
    final orgId = _authService.user?.orgId ?? '';
    return _locationService.getLocationsByOrgId(orgId);
  }

  // Get current location and check if it's within allowed boundaries
  Future<void> getCurrentLocation() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final position = await _locationService.getCurrentLocation();

      if (position != null) {
        currentPosition.value = position;
        print(
          "LocationController: Got current position: ${position.latitude}, ${position.longitude}",
        );

        // Check if within allowed location
        if (_authService.user != null) {
          print(
            "LocationController: Checking if within allowed location for org: ${_authService.user!.orgId}",
          );

          // This is where we check if the current location is within any of the allowed locations
          final location = await _locationService.isWithinAllowedLocation(
            _authService.user!.orgId,
          );

          // Update the state based on whether we're within an allowed location
          isWithinAllowedLocation.value = location != null;
          currentAllowedLocation.value = location;

          print(
            "LocationController: Within allowed location: ${isWithinAllowedLocation.value}",
          );
          print(
            "LocationController: Allowed location: ${location?.name ?? 'None'}",
          );
        }
      } else {
        errorMessage.value = 'Failed to get current location';
        print("LocationController: Failed to get current location");
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      print("LocationController: Error getting location: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Create new location
  Future<bool> createLocation() async {
    if (nameController.text.isEmpty ||
        latitudeController.text.isEmpty ||
        longitudeController.text.isEmpty ||
        radiusController.text.isEmpty) {
      errorMessage.value = 'All fields are required';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      // Parse values
      final double latitude = double.parse(latitudeController.text);
      final double longitude = double.parse(longitudeController.text);
      final double radius = double.parse(radiusController.text);

      // Generate a unique ID for the location
      final locationId = 'LOC${DateTime.now().millisecondsSinceEpoch}';

      // Create location model
      final location = LocationModel(
        id: locationId,
        name: nameController.text.trim(),
        latitude: latitude,
        longitude: longitude,
        radius: radius,
        orgId: _authService.user!.orgId,
      );

      // Create location
      final success = await _locationService.addLocation(location);

      if (success) {
        // Clear form
        nameController.clear();
        latitudeController.clear();
        longitudeController.clear();
        radiusController.clear();

        successMessage.value = 'Location created successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to create location';
        return false;
      }
    } catch (e) {
      if (e is FormatException) {
        errorMessage.value = 'Please enter valid numeric values';
      } else {
        errorMessage.value = 'An error occurred. Please try again.';
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Fill form with current location
  void fillWithCurrentLocation() {
    if (currentPosition.value != null) {
      latitudeController.text = currentPosition.value!.latitude.toString();
      longitudeController.text = currentPosition.value!.longitude.toString();

      // Default radius of 100 meters
      if (radiusController.text.isEmpty) {
        radiusController.text = '100';
      }
    }
  }

  // Update location
  Future<bool> updateLocation(LocationModel location) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _locationService.updateLocation(location);

      if (success) {
        successMessage.value = 'Location updated successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to update location';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete location
  Future<bool> deleteLocation(String id) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _locationService.deleteLocation(id);

      if (success) {
        successMessage.value = 'Location deleted successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to delete location';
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
