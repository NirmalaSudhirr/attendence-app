import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthService authService = Get.find<AuthService>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileHeader(authService),
          const SizedBox(height: 24.0),
          const Text(
            'User Information',
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16.0),
          _buildUserInfo(authService),
          const SizedBox(height: 24.0),
          const Text(
            'App Information',
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16.0),
          _buildAppInfo(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(AuthService authService) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 16.0),
            Text(
              authService.user?.name ?? '',
              style: const TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              _formatRole(authService.user?.role ?? ''),
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(AuthService authService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow(
              icon: Icons.email,
              title: 'Email',
              value: authService.user?.email ?? '',
            ),
            _buildInfoRow(
              icon: Icons.badge,
              title: 'User ID',
              value: authService.user?.id ?? '',
            ),
            _buildInfoRow(
              icon: Icons.business,
              title: 'Organization ID',
              value: authService.user?.orgId ?? '',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue),
                SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'App Version',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text('1.0.0'),
              ],
            ),
            SizedBox(height: 8.0),
            Row(
              children: [
                Icon(Icons.code, color: Colors.blue),
                SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Framework',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text('Flutter with GetX'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }

  String _formatRole(String role) {
    switch (role) {
      case 'super_user':
        return 'Super User';
      case 'admin':
        return 'Admin';
      case 'employee':
        return 'Employee';
      default:
        return role;
    }
  }
}
