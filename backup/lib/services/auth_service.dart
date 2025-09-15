import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService extends GetxService {
  // Mock users data for demonstration
  final List<UserModel> _mockUsers = [
    // Super user
    UserModel(
      id: 'SU001',
      name: 'Super Admin',
      email: 'super@example.com',
      password: 'super123',
      role: 'super_user',
      orgId: '',
    ),
    // Admin user for Org1
    UserModel(
      id: 'A001',
      name: 'Admin User',
      email: 'admin@example.com',
      password: 'admin123',
      role: 'admin',
      orgId: 'ORG001',
    ),
    // Employee for Org1
    UserModel(
      id: 'E001',
      name: 'John Employee',
      email: 'john@example.com',
      password: 'john123',
      role: 'employee',
      orgId: 'ORG001',
    ),
  ];

  // Observable current user
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Get currently logged in user
  UserModel? get user => currentUser.value;

  // Check if user is logged in
  bool get isLoggedIn => currentUser.value != null;

  // Check user role
  bool get isSuperUser => currentUser.value?.role == 'super_user';
  bool get isAdmin => currentUser.value?.role == 'admin';
  bool get isEmployee => currentUser.value?.role == 'employee';

  // Initialize the service
  Future<AuthService> init() async {
    // Check if user is already logged in from previous session
    await _loadUserFromStorage();
    return this;
  }

  // Login with email and password
  Future<bool> login(String email, String password) async {
    try {
      // Find user with matching email and password
      final user = _mockUsers.firstWhere(
        (u) => u.email == email && u.password == password,
      );

      // Set current user
      currentUser.value = user;

      // Save user to local storage
      await _saveUserToStorage(user);

      return true;
    } catch (e) {
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    currentUser.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // Create a new user (for admin and super user)
  Future<bool> createUser(UserModel user) async {
    try {
      // In a real app, this would send a request to the server
      _mockUsers.add(user);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get all users from the specified organization
  List<UserModel> getUsersByOrg(String orgId) {
    return _mockUsers.where((user) => user.orgId == orgId).toList();
  }

  // Get all users (for super user)
  List<UserModel> getAllUsers() {
    return _mockUsers;
  }

  // Save user data to local storage
  Future<void> _saveUserToStorage(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  // Load user data from local storage
  Future<void> _loadUserFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');

    if (userData != null) {
      final Map<String, dynamic> userMap = jsonDecode(userData);
      currentUser.value = UserModel.fromJson(userMap);
    }
  }
}
