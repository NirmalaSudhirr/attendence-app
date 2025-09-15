// models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String
  password; // In a real app, this would not be stored in plain text
  final String role; // 'super_user', 'admin', 'employee'
  final String
  orgId; // Organization ID the user belongs to (null for super_user)

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.orgId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      role: json['role'],
      orgId: json['orgId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'orgId': orgId,
    };
  }
}
