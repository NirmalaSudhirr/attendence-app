// models/organization_model.dart
class OrganizationModel {
  final String id;
  final String name;
  final String address;
  final String createdBy; // Super user ID who created this organization

  OrganizationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.createdBy,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      createdBy: json['createdBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'address': address, 'createdBy': createdBy};
  }
}
