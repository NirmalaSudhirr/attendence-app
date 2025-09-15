import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_buttons.dart';

class LoginScreen extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();

  LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Obx(() => _buildBody(context)));
  }

  Widget _buildBody(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width > 800;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1976D2), Color(0xFF1565C0), Color(0xFF0D47A1)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 40.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: CustomCard(
                hasShadow: true,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // App Logo
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.fingerprint_rounded,
                        size: 50,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // App Title
                    Text(
                      'Attendance Manager',
                      style: AppTheme.headingLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8.0),

                    // App Subtitle
                    Text(
                      'Sign in to continue',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32.0),

                    // Email Field
                    TextField(
                      controller: authController.emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'Enter your email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16.0),

                    // Password Field
                    TextField(
                      controller: authController.passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _login(),
                    ),
                    const SizedBox(height: 24.0),

                    // Error Message
                    if (authController.errorMessage.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withOpacity(0.1),
                          borderRadius: AppTheme.defaultBorderRadius,
                          border: Border.all(
                            color: AppTheme.errorColor.withOpacity(0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: AppTheme.errorColor,
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Text(
                                authController.errorMessage.value,
                                style: TextStyle(color: AppTheme.errorColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (authController.errorMessage.isNotEmpty)
                      const SizedBox(height: 24.0),

                    // Login Button
                    PrimaryButton(
                      text: 'Sign In',
                      icon: Icons.login,
                      onPressed: _login,
                      isLoading: authController.isLoading.value,
                    ),

                    const SizedBox(height: 32.0),
                    const Divider(),
                    const SizedBox(height: 16.0),

                    // Demo Account Section
                    Text('Demo Accounts', style: AppTheme.headingSmall),
                    const SizedBox(height: 16.0),

                    // Demo Account Cards
                    _buildDemoAccountCard(
                      title: 'Super User',
                      email: 'super@example.com',
                      password: 'super123',
                      color: Colors.purple,
                      icon: Icons.admin_panel_settings,
                    ),
                    const SizedBox(height: 8.0),

                    _buildDemoAccountCard(
                      title: 'Admin',
                      email: 'admin@example.com',
                      password: 'admin123',
                      color: Colors.blue,
                      icon: Icons.manage_accounts,
                    ),
                    const SizedBox(height: 8.0),

                    _buildDemoAccountCard(
                      title: 'Employee',
                      email: 'john@example.com',
                      password: 'john123',
                      color: Colors.green,
                      icon: Icons.person,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoAccountCard({
    required String title,
    required String email,
    required String password,
    required Color color,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        authController.emailController.text = email;
        authController.passwordController.text = password;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: AppTheme.defaultBorderRadius,
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    '$email / $password',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.touch_app, color: color.withOpacity(0.7), size: 16.0),
          ],
        ),
      ),
    );
  }

  void _login() {
    FocusManager.instance.primaryFocus?.unfocus();
    authController.login();
  }
}
