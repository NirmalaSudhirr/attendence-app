import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/attendance_model.dart';
import '../models/employee_request_model.dart';
import '../services/attendance_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';

class AttendanceController extends GetxController {
  final AttendanceService _attendanceService = Get.find<AttendanceService>();
  final AuthService _authService = Get.find<AuthService>();
  final LocationService _locationService = Get.find<LocationService>();

  // Form controllers for leave/permission request
  final typeController = TextEditingController();
  final reasonController = TextEditingController();
  final Rx<DateTime> dateController = DateTime.now().obs;

  // Loading state
  final RxBool isLoading = false.obs;
  final RxBool isCheckingIn = false.obs;
  final RxBool isCheckingOut = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  // Success message
  final RxString successMessage = ''.obs;

  // Has active check-in
  final RxBool hasActiveCheckIn = false.obs;

  // Today's attendance
  final Rx<AttendanceModel?> todayAttendance = Rx<AttendanceModel?>(null);

  @override
  void onInit() {
    super.onInit();
    checkActiveCheckIn();
  }

  @override
  void onClose() {
    typeController.dispose();
    reasonController.dispose();
    super.onClose();
  }

  // Check if user has active check-in
  Future<void> checkActiveCheckIn() async {
    if (_authService.user != null) {
      hasActiveCheckIn.value = _attendanceService.hasActiveCheckIn(
        _authService.user!.id,
      );

      todayAttendance.value = _attendanceService.getUserTodayAttendance(
        _authService.user!.id,
      );
    }
  }

  // Perform check-in
  Future<bool> checkIn() async {
    if (_authService.user == null) {
      errorMessage.value = 'You must be logged in to check in';
      return false;
    }

    isCheckingIn.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      print("AttendanceController: Attempting to check in");

      // Get current location
      final position = await _locationService.getCurrentLocation();

      if (position == null) {
        errorMessage.value = 'Failed to get current location';
        print("AttendanceController: Check-in failed - could not get location");
        return false;
      }

      print(
        "AttendanceController: Got position (${position.latitude}, ${position.longitude})",
      );

      // Check if within allowed location
      final allowedLocation = await _locationService.isWithinAllowedLocation(
        _authService.user!.orgId,
      );

      if (allowedLocation == null) {
        errorMessage.value = 'You are not within the permitted area';
        print(
          "AttendanceController: Check-in failed - not within permitted area",
        );
        return false;
      }

      print(
        "AttendanceController: Within allowed location: ${allowedLocation.name}",
      );

      // Perform check in
      final success = await _attendanceService.checkIn(
        _authService.user!.id,
        _authService.user!.orgId,
        position.latitude,
        position.longitude,
        allowedLocation.id,
      );

      if (success) {
        successMessage.value = 'Check-in successful';
        print("AttendanceController: Check-in successful");
        await checkActiveCheckIn();
        return true;
      } else {
        errorMessage.value = 'Failed to check in';
        print("AttendanceController: Check-in failed - service returned false");
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      print("AttendanceController: Check-in error: $e");
      return false;
    } finally {
      isCheckingIn.value = false;
    }
  }

  // Perform check-out
  Future<bool> checkOut() async {
    if (_authService.user == null) {
      errorMessage.value = 'You must be logged in to check out';
      return false;
    }

    isCheckingOut.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      // Get current location
      final position = await _locationService.getCurrentLocation();

      if (position == null) {
        errorMessage.value = 'Failed to get current location';
        return false;
      }

      // Perform check out
      final success = await _attendanceService.checkOut(
        _authService.user!.id,
        position.latitude,
        position.longitude,
      );

      if (success) {
        successMessage.value = 'Check-out successful';
        await checkActiveCheckIn();
        return true;
      } else {
        errorMessage.value = 'Failed to check out';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isCheckingOut.value = false;
    }
  }

  // Get attendance records for current user
  List<AttendanceModel> getUserAttendance() {
    if (_authService.user == null) {
      return [];
    }

    return _attendanceService.getUserAttendance(_authService.user!.id);
  }

  // Apply for leave or permission
  Future<bool> applyRequest() async {
    if (_authService.user == null) {
      errorMessage.value = 'You must be logged in to apply';
      return false;
    }

    if (typeController.text.isEmpty || reasonController.text.isEmpty) {
      errorMessage.value = 'All fields are required';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _attendanceService.applyRequest(
        userId: _authService.user!.id,
        employeeName: _authService.user!.name,
        orgId: _authService.user!.orgId,
        type: typeController.text,
        reason: reasonController.text,
        date: dateController.value,
      );

      if (success) {
        // Clear form
        typeController.clear();
        reasonController.clear();
        dateController.value = DateTime.now();

        successMessage.value = 'Request submitted successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to submit request';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Get user requests
  List<EmployeeRequestModel> getUserRequests() {
    if (_authService.user == null) {
      return [];
    }

    return _attendanceService.getUserRequests(_authService.user!.name);
  }

  // Get all requests for organization (admin only)
  List<EmployeeRequestModel> getOrgRequests() {
    if (_authService.user == null || !_authService.isAdmin) {
      return [];
    }

    return _attendanceService.getOrgRequests(_authService.user!.orgId);
  }

  // Update request status (admin only)
  Future<bool> updateRequestStatus(String requestId, String status) async {
    if (_authService.user == null || !_authService.isAdmin) {
      errorMessage.value = 'You do not have permission to perform this action';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final success = await _attendanceService.updateRequestStatus(
        requestId,
        status,
      );

      if (success) {
        successMessage.value = 'Request updated successfully';
        return true;
      } else {
        errorMessage.value = 'Failed to update request';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
