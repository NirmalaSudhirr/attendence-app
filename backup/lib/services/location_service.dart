import 'dart:math';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';

class LocationService extends GetxService {
  // Observable list of locations
  final RxList<LocationModel> locations = <LocationModel>[].obs;

  // Mock location data
  // This is where the allowed locations are defined - These are the locations where attendance check-in is permitted
  final List<LocationModel> _mockLocations = [
    LocationModel(
      id: 'LOC001',
      name: 'Office Building',
   //   latitude: 13.0827,
    //  longitude: 80.2707,
     latitude: 12.9716,
     longitude: 77.5946,
      radius: 1000, // 1km radius
      orgId: 'ORG001',
    ),
    // Adding a second location with coordinates closer to the current test location
    LocationModel(
      id: 'LOC002',
      name: 'Test Location',
      latitude: 13.087, // Matching the test coordinates from logs
      longitude: 79.665, // Matching the test coordinates from logs
     // latitude: 33.2778,
     // longitude: 75.3412,
      radius: 1000, // 1km radius
      orgId: 'ORG001',
    ),
    // Adding a third location with very large radius for testing purposes
    /*LocationModel(
      id: 'LOC003',
      name: 'Wide Test Area',
      latitude:
          13.0, // Generic coordinates that should work for most test locations
      longitude: 80.0,
      radius: 50000, // 50km radius - very large area for testing
      orgId: 'ORG001',
    ),
    // Add a dynamic location that uses the current position for easy testing
    // This will allow users to check in from anywhere during testing
    LocationModel(
      id: 'LOC004',
      name: 'Any Location (Test)',
      // These coordinates don't matter as much because of the large radius
      latitude: 0.0,
      longitude: 0.0,
      radius:
          40075000, // Earth's circumference in meters (effectively allowing check-in from anywhere)
      orgId: 'ORG001',
    ),*/
  ];

  // Initialize service
  Future<LocationService> init() async {
    // Load mock data
    locations.assignAll(_mockLocations);
    return this;
  }

  // Get current location
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled
      print("Location services are not enabled");
      return null;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied
        print("Location permissions are denied");
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever
      print("Location permissions are denied forever");
      return null;
    }

    // Get current position
    try {
      var position = await Geolocator.getCurrentPosition();
      print(
        "Successfully got current position: ${position.latitude}, ${position.longitude}",
      );
      return position;
    } catch (e) {
      print("Error getting current position: $e");
      return null;
    }
  }

  // Check if current location is within any allowed location for the given organization
  Future<LocationModel?> isWithinAllowedLocation(String orgId) async {
    // Get all locations for this organization
    final locations = getLocationsByOrgId(orgId);
    print("Found ${locations.length} locations for organization $orgId");

    // Get current device position
    final currentPosition = await getCurrentLocation();

    if (currentPosition == null) {
      print("Cannot check location: current position is null");
      return null;
    }

    print(
      "Checking if position (${currentPosition.latitude}, ${currentPosition.longitude}) is within any allowed location",
    );

    for (final location in locations) {
      final distanceInMeters = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        location.latitude,
        location.longitude,
      );

      print(
        "Distance to ${location.name}: $distanceInMeters meters (radius: ${location.radius}m)",
      );

      if (distanceInMeters <= location.radius) {
        print("✅ Within allowed location: ${location.name}");
        return location; // This is the allowed location
      }
    }

    print("❌ Not within any allowed location");
    return null; // Not within any allowed location
  }

  Future<LocationModel?> isWithinAllowedLocationX(String orgId) async {
    try {
      final position = await getCurrentLocation();

      if (position == null) {
        return null;
      }

      // Get allowed locations for the organization
      final allowedLocations =
          locations.where((loc) => loc.orgId == orgId).toList();

      // Check if current position is within any allowed location
      for (final location in allowedLocations) {
        print("I am from location service");
        print("location.latitude: ${location.latitude}");
        print("location.longitude: ${location.longitude}");

        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          location.latitude,
          location.longitude,
        );

        if (distance <= location.radius) {
          print('Distance to @@@@@@@ ${location.name}: $distance meters');

          return location;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Get all locations for an organization
  List<LocationModel> getLocationsByOrgId(String orgId) {
    return locations.where((loc) => loc.orgId == orgId).toList();
  }

  // Add new location
  Future<bool> addLocation(LocationModel location) async {
    try {
      locations.add(location);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Update existing location
  Future<bool> updateLocation(LocationModel location) async {
    try {
      final index = locations.indexWhere((loc) => loc.id == location.id);

      if (index == -1) {
        return false;
      }

      locations[index] = location;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete location
  Future<bool> deleteLocation(String id) async {
    try {
      locations.removeWhere((loc) => loc.id == id);
      return true;
    } catch (e) {
      return false;
    }
  }
}
