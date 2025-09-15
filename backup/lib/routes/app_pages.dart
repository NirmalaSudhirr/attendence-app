import 'package:get/get.dart';
import 'app_routes.dart';
import '../views/login_screen.dart';
import '../views/employee/employee_dashboard.dart';
import '../views/admin/admin_dashboard.dart';
import '../views/superuser/super_user_dashboard.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.login, page: () => LoginScreen()),
    GetPage(
      name: AppRoutes.superUserDashboard,
      page: () => const SuperUserDashboard(),
    ),
    GetPage(name: AppRoutes.adminDashboard, page: () => const AdminDashboard()),
    GetPage(
      name: AppRoutes.employeeDashboard,
      page: () => const EmployeeDashboard(),
    ),
  ];
}
