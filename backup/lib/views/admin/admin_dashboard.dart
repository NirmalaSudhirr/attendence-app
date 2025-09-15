import 'package:flutter/material.dart';
import '../widgets/dashboard_layout.dart';
import '../employee/tabs/check_in_tab.dart';
import '../employee/tabs/attendance_tab.dart';
import '../employee/tabs/settings_tab.dart';
import 'tabs/employee_management_tab.dart';
import 'tabs/location_management_tab.dart';
import '../../theme/app_theme.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define tabs
    final tabs = [
      const Tab(icon: Icon(Icons.dashboard_rounded), text: 'Dashboard'),
      const Tab(icon: Icon(Icons.pin_drop_rounded), text: 'Check In'),
      const Tab(icon: Icon(Icons.calendar_today_rounded), text: 'Attendance'),
      const Tab(
        icon: Icon(Icons.people_alt_rounded),
        text: 'Employee Management',
      ),
      const Tab(
        icon: Icon(Icons.location_on_rounded),
        text: 'Location Management',
      ),
      const Tab(icon: Icon(Icons.settings_rounded), text: 'Settings'),
    ];

    // Define tab views
    final tabViews = [
      _buildDashboardTab(context),
      const CheckInTab(),
      const AttendanceTab(),
      const EmployeeManagementTab(),
      const LocationManagementTab(),
      const SettingsTab(),
    ];

    // Define bottom navigation items (for mobile layout)
    final bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_rounded),
        label: 'Dashboard',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.pin_drop_rounded),
        label: 'Check In',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.calendar_today_rounded),
        label: 'Attendance',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.people_alt_rounded),
        label: 'Employees',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.location_on_rounded),
        label: 'Locations',
      ),
    ];

    return DashboardLayout(
      title: 'Admin Dashboard',
      tabs: tabs,
      tabViews: tabViews,
      bottomNavItems: bottomNavItems,
    );
  }

  Widget _buildDashboardTab(BuildContext context) {
    // Use a basic ListView to avoid complex nesting issues
    return ListView(
      padding: AppTheme.getResponsivePadding(context),
      children: [
        Text('Admin Dashboard', style: AppTheme.headingLarge),
        const SizedBox(height: 8),
        Text(
          'Welcome to your admin dashboard',
          style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 24),

        // Basic stats overview
        Text('Overview', style: AppTheme.headingMedium),
        const SizedBox(height: 16),

        // Stats cards
        _buildStatsGrid(context),
        const SizedBox(height: 24),

        // Recent Activity
        Text('Recent Activity', style: AppTheme.headingMedium),
        const SizedBox(height: 16),
        _buildSimpleActivityList(),
        const SizedBox(height: 24),

        // Pending Requests
        Text('Pending Requests', style: AppTheme.headingMedium),
        const SizedBox(height: 16),
        _buildSimpleRequestsList(),

        // Bottom padding
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final isTablet = AppTheme.isTablet(context);

    if (isMobile) {
      // Single column layout for mobile
      return Column(
        children: [
          _buildSimpleStatCard(
            'Total Employees',
            '32',
            Icons.people_alt_rounded,
            AppTheme.primaryColor,
          ),
          const SizedBox(height: 16),
          _buildSimpleStatCard(
            'Present Today',
            '28',
            Icons.check_circle_outline_rounded,
            AppTheme.successColor,
          ),
          const SizedBox(height: 16),
          _buildSimpleStatCard(
            'Pending Requests',
            '5',
            Icons.pending_actions_rounded,
            AppTheme.warningColor,
          ),
          const SizedBox(height: 16),
          _buildSimpleStatCard(
            'Locations',
            '3',
            Icons.location_on_rounded,
            Colors.purple,
          ),
        ],
      );
    } else if (isTablet) {
      // Two column layout for tablet
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSimpleStatCard(
                  'Total Employees',
                  '32',
                  Icons.people_alt_rounded,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSimpleStatCard(
                  'Present Today',
                  '28',
                  Icons.check_circle_outline_rounded,
                  AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSimpleStatCard(
                  'Pending Requests',
                  '5',
                  Icons.pending_actions_rounded,
                  AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSimpleStatCard(
                  'Locations',
                  '3',
                  Icons.location_on_rounded,
                  Colors.purple,
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      // Four column layout for desktop
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _buildSimpleStatCard(
              'Total Employees',
              '32',
              Icons.people_alt_rounded,
              AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSimpleStatCard(
              'Present Today',
              '28',
              Icons.check_circle_outline_rounded,
              AppTheme.successColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSimpleStatCard(
              'Pending Requests',
              '5',
              Icons.pending_actions_rounded,
              AppTheme.warningColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSimpleStatCard(
              'Locations',
              '3',
              Icons.location_on_rounded,
              Colors.purple,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildSimpleStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: AppTheme.defaultBorderRadius),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(value, style: AppTheme.headingMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleActivityList() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: AppTheme.defaultBorderRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Activity 1
          _buildSimpleActivityItem(
            'John Doe',
            'Checked in at Office Building',
            '9:30 AM',
            Icons.login,
            AppTheme.successColor,
          ),
          const Divider(height: 1),

          // Activity 2
          _buildSimpleActivityItem(
            'John Doe',
            'Checked out',
            '10:40 AM',
            Icons.logout,
            Colors.blue,
          ),
          const Divider(height: 1),

          // Activity 3
          _buildSimpleActivityItem(
            'John Doe',
            'Checked in at Office Building',
            '11:50 AM',
            Icons.login,
            AppTheme.successColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleActivityItem(
    String name,
    String action,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(action, style: AppTheme.bodySmall),
              ],
            ),
          ),
          Text(
            time,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleRequestsList() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: AppTheme.defaultBorderRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Request 1
          _buildSimpleRequestItem('Jane Smith', 'Leave', 'May 20, 2023'),
          const Divider(height: 1),

          // Request 2
          _buildSimpleRequestItem(
            'Mike Johnson',
            'Work from Home',
            'May 21, 2023',
          ),
          const Divider(height: 1),

          // Request 3
          _buildSimpleRequestItem('Sarah Williams', 'Half Day', 'May 22, 2023'),
        ],
      ),
    );
  }

  Widget _buildSimpleRequestItem(String name, String type, String date) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: AppTheme.warningColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Requested for $date',
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: BorderSide(color: AppTheme.errorColor),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                    ),
                    child: const Text('Approve'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
