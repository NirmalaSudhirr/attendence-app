import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/attendance_controller.dart';
import '../../../controllers/location_controller.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_buttons.dart';
import '../../../widgets/responsive_builder.dart';

class CheckInTab extends StatefulWidget {
  const CheckInTab({Key? key}) : super(key: key);

  @override
  State<CheckInTab> createState() => _CheckInTabState();
}

class _CheckInTabState extends State<CheckInTab> {
  final AttendanceController attendanceController =
      Get.find<AttendanceController>();
  final LocationController locationController = Get.find<LocationController>();

  @override
  void initState() {
    super.initState();
    // Refresh active check-in status when tab is opened
    attendanceController.checkActiveCheckIn();

    // Get current location
    locationController.getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppTheme.getResponsivePadding(context),
      child: Obx(() => _buildContent()),
    );
  }

  Widget _buildContent() {
    // Check if loading
    if (locationController.isLoading.value ||
        attendanceController.isCheckingIn.value ||
        attendanceController.isCheckingOut.value) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 24.0),
            Text('Getting your location...', style: AppTheme.headingSmall),
            const SizedBox(height: 8.0),
            Text(
              'Please wait while we verify your position',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ResponsiveBuilder(
      mobile: _buildMobileLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0), // for spacing

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Location status
          _buildLocationStatus(),
          const SizedBox(height: 24.0),
      
          // Check-in/out button
          _buildCheckInOutButton(),
          const SizedBox(height: 24.0),
      
          // Status messages
          _buildStatusMessages(),
          const SizedBox(height: 32.0),
      
          // Refresh location button
          _buildRefreshButton(),
      
          // Today's activity (if checked in)
          if (attendanceController.hasActiveCheckIn.value) _buildTodayActivity(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column - Location status and buttons
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLocationStatus(),
              const SizedBox(height: 24.0),
              _buildCheckInOutButton(),
              const SizedBox(height: 24.0),
              _buildStatusMessages(),
              const SizedBox(height: 32.0),
              _buildRefreshButton(),
            ],
          ),
        ),

        const SizedBox(width: 24.0),

        // Right column - Today's activity
        Expanded(
          flex: 2,
          child:
              attendanceController.hasActiveCheckIn.value
                  ? _buildTodayActivity()
                  : _buildNoActivityCard(),
        ),
      ],
    );
  }

  Widget _buildLocationStatus() {
    final currentPosition = locationController.currentPosition.value;
    final allowedLocation = locationController.currentAllowedLocation.value;

    // Debug information
    print(
      'Current Location: ${currentPosition?.latitude}, ${currentPosition?.longitude}',
    );
    print(
      'Allowed Location: ${allowedLocation?.name}, (${allowedLocation?.latitude}, ${allowedLocation?.longitude})',
    );

    if (currentPosition == null) {
      return StatusCard(
        icon: Icons.location_off,
        title: 'Location not available',
        message: 'Please enable location services to check in',
        color: AppTheme.warningColor,
      );
    }

    final bool isWithinAllowedLocation =
        locationController.isWithinAllowedLocation.value;
    final Color statusColor =
        isWithinAllowedLocation ? AppTheme.successColor : AppTheme.errorColor;
    final String title =
        isWithinAllowedLocation
            ? 'Within permitted area'
            : 'Outside permitted area';
    final String message =
        isWithinAllowedLocation
            ? allowedLocation?.name ?? 'Allowed Location'
            : 'You must be within the designated area to check in';

    return CustomCard(
      backgroundColor: statusColor.withOpacity(0.05),
      border: Border.all(color: statusColor.withOpacity(0.5), width: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isWithinAllowedLocation ? Icons.check_circle : Icons.cancel,
                  color: statusColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.headingSmall.copyWith(color: statusColor),
                    ),
                    Text(
                      message,
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  title: 'Your Location',
                  value:
                      '${currentPosition.latitude.toStringAsFixed(6)}, ${currentPosition.longitude.toStringAsFixed(6)}',
                  icon: Icons.my_location,
                ),
              ),
              if (isWithinAllowedLocation && allowedLocation != null)
                Expanded(
                  child: _buildInfoItem(
                    title: 'Distance',
                    value: 'Within ${allowedLocation.radius}m radius',
                    icon: Icons.social_distance,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckInOutButton() {
    final bool canCheckIn =
        locationController.isWithinAllowedLocation.value &&
        !attendanceController.hasActiveCheckIn.value;

    final bool canCheckOut = attendanceController.hasActiveCheckIn.value;

    if (canCheckIn) {
      return PrimaryButton(
        text: 'Check In',
        icon: Icons.login,
        onPressed: () => attendanceController.checkIn(),
        isLoading: attendanceController.isCheckingIn.value,
      );
    } else if (canCheckOut) {
      return PrimaryButton(
        text: 'Check Out',
        icon: Icons.logout,
        onPressed: () => attendanceController.checkOut(),
        isLoading: attendanceController.isCheckingOut.value,
        backgroundColor: Colors.blue,
      );
    } else {
      return PrimaryButton(
        text: 'Check In',
        icon: Icons.login,
        onPressed: null,
      );
    }
  }

  Widget _buildStatusMessages() {
    if (attendanceController.errorMessage.isNotEmpty) {
      return StatusCard(
        title: 'Error',
        message: attendanceController.errorMessage.value,
        icon: Icons.error_outline,
        color: AppTheme.errorColor,
      );
    }

    if (attendanceController.successMessage.isNotEmpty) {
      return StatusCard(
        title: 'Success',
        message: attendanceController.successMessage.value,
        icon: Icons.check_circle_outline,
        color: AppTheme.successColor,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildRefreshButton() {
    return SecondaryButton(
      text: 'Refresh Location',
      icon: Icons.refresh,
      onPressed:
          locationController.isLoading.value
              ? null
              : () => locationController.getCurrentLocation(),
      isLoading: locationController.isLoading.value,
    );
  }

  Widget _buildTodayActivity() {
    final attendance = attendanceController.todayAttendance.value;

    if (attendance == null) {
      return const SizedBox.shrink();
    }

    final checkInTime =
        attendance.checkInTime != null
            ? TimeOfDay.fromDateTime(attendance.checkInTime!).format(context)
            : '--:--';

    final checkOutTime =
        attendance.checkOutTime != null
            ? TimeOfDay.fromDateTime(attendance.checkOutTime!).format(context)
            : '--:--';

    String duration = '--:--';
    if (attendance.checkInTime != null) {
      final now = DateTime.now();
      final end = attendance.checkOutTime ?? now;
      final diff = end.difference(attendance.checkInTime!);
      final hours = diff.inHours;
      final minutes = diff.inMinutes.remainder(60);
      duration = '$hours:${minutes.toString().padLeft(2, '0')}';
    }

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's Activity", style: AppTheme.headingSmall),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          _buildActivityItem(
            title: 'Check In Time',
            value: checkInTime,
            icon: Icons.login,
            color: AppTheme.successColor,
          ),
          const SizedBox(height: 16),

          _buildActivityItem(
            title: 'Check Out Time',
            value: checkOutTime,
            icon: Icons.logout,
            color:
                attendance.checkOutTime != null
                    ? AppTheme.successColor
                    : AppTheme.textSecondary,
          ),
          const SizedBox(height: 16),

          _buildActivityItem(
            title: 'Duration',
            value: duration,
            icon: Icons.timer,
            color: AppTheme.primaryColor,
          ),

          if (attendance.locationName != null) ...[
            const SizedBox(height: 16),
            _buildActivityItem(
              title: 'Location',
              value: attendance.locationName!,
              icon: Icons.location_on,
              color: AppTheme.primaryColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoActivityCard() {
    return CustomCard(
      backgroundColor: Colors.grey.shade100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 48, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(
            'No Activity Today',
            style: AppTheme.headingSmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check in to start tracking your work hours',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                value,
                style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
