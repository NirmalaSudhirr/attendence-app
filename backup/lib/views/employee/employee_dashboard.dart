import 'package:flutter/material.dart';
import '../widgets/dashboard_layout.dart';
import 'tabs/check_in_tab.dart';
import 'tabs/attendance_tab.dart';
import 'tabs/settings_tab.dart';

class EmployeeDashboard extends StatelessWidget {
  const EmployeeDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define tabs
    final tabs = [
      const Tab(icon: Icon(Icons.pin_drop), text: 'Check In'),
      const Tab(icon: Icon(Icons.calendar_today), text: 'Attendance'),
      const Tab(icon: Icon(Icons.settings), text: 'Settings'),
    ];

    // Define tab views
    final tabViews = [
      const CheckInTab(),
      const AttendanceTab(),
      const SettingsTab(),
    ];

    // Define bottom navigation items (for mobile layout)
    final bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.pin_drop),
        label: 'Check In',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.calendar_today),
        label: 'Attendance',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.settings),
        label: 'Settings',
      ),
    ];

    return DashboardLayout(
      title: 'Employee Dashboard',
      tabs: tabs,
      tabViews: tabViews,
      bottomNavItems: bottomNavItems,
    );
  }
}
