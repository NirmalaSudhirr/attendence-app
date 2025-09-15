import 'package:flutter/material.dart';
import '../widgets/dashboard_layout.dart';
import 'tabs/organization_management_tab.dart';
import '../employee/tabs/settings_tab.dart';

class SuperUserDashboard extends StatelessWidget {
  const SuperUserDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define tabs
    final tabs = [
      const Tab(icon: Icon(Icons.business), text: 'Organization Management'),
      const Tab(icon: Icon(Icons.settings), text: 'Settings'),
    ];

    // Define tab views
    final tabViews = [const OrganizationManagementTab(), const SettingsTab()];

    // Define bottom navigation items (for mobile layout)
    final bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.business),
        label: 'Organizations',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.settings),
        label: 'Settings',
      ),
    ];

    return DashboardLayout(
      title: 'Super User Dashboard',
      tabs: tabs,
      tabViews: tabViews,
      bottomNavItems: bottomNavItems,
    );
  }
}
