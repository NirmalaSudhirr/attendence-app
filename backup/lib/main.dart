import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'services/auth_service.dart';
import 'services/organization_service.dart';
import 'services/location_service.dart';
import 'services/attendance_service.dart';
import 'controllers/auth_controller.dart';
import 'controllers/organization_controller.dart';
import 'controllers/location_controller.dart';
import 'controllers/attendance_controller.dart';
import 'controllers/employee_controller.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await initServices();

  // Initialize controllers
  initControllers();

  runApp(const MyApp());
}

Future<void> initServices() async {
  // Initialize AuthService
  await Get.putAsync(() => AuthService().init());

  // Initialize OrganizationService
  await Get.putAsync(() => OrganizationService().init());

  // Initialize LocationService
  await Get.putAsync(() => LocationService().init());

  // Initialize AttendanceService
  await Get.putAsync(() => AttendanceService().init());
}

void initControllers() {
  // Initialize controllers
  Get.put(AuthController());
  Get.put(OrganizationController());
  Get.put(LocationController());
  Get.put(AttendanceController());
  Get.put(EmployeeController());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Attendance Manager',
      theme: AppTheme.getTheme(),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.dark(
          primary: AppTheme.primaryColor,
          secondary: AppTheme.accentColor,
          error: AppTheme.errorColor,
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: AppTheme.defaultBorderRadius,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: AppTheme.defaultBorderRadius,
            ),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.login,
      getPages: AppPages.pages,
      defaultTransition: Transition.fade,
      debugShowCheckedModeBanner: false,
    );
  }
}
