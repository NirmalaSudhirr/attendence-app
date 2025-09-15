// services/mock_api_service.dart
import '../models/user_model.dart';
import '../models/organization_model.dart';

class MockApiService {
  static final List<OrganizationModel> organizations = [
    OrganizationModel(orgId: 'org001', name: 'Alpha Corp'),
    OrganizationModel(orgId: 'org002', name: 'Beta Ltd'),
  ];

  static final List<UserModel> users = [
    UserModel(id: 'super1', name: 'Super Admin', role: 'super', email: 'super@domain.com', orgId: ''),
    UserModel(id: 'admin1', name: 'Admin One', role: 'admin', email: 'admin1@alpha.com', orgId: 'org001'),
    UserModel(id: 'user1', name: 'Employee One', role: 'user', email: 'user1@alpha.com', orgId: 'org001'),
    UserModel(id: 'user2', name: 'Employee Two', role: 'user', email: 'user2@alpha.com', orgId: 'org001'),
    UserModel(id: 'admin2', name: 'Admin Two', role: 'admin', email: 'admin2@beta.com', orgId: 'org002'),
    UserModel(id: 'user3', name: 'Employee Three', role: 'user', email: 'user3@beta.com', orgId: 'org002'),
  ];

  static Future<UserModel?> login(String email) async {
    // Simulate REST delay
    await Future.delayed(const Duration(milliseconds: 500));
    return users.firstWhere((user) => user.email == email, orElse: () => null as UserModel);
  }

  static Future<List<UserModel>> getUsersByOrg(String orgId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return users.where((user) => user.orgId == orgId && user.role == 'user').toList();
  }

  static Future<List<OrganizationModel>> getOrganizations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return organizations;
  }
}
