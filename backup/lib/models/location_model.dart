// models/location_model.dart
class LocationModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radius; // Radius in meters
  final String orgId; // Organization ID this location belongs to

  LocationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.orgId,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'],
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
      orgId: json['orgId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'orgId': orgId,
    };
  }
}
