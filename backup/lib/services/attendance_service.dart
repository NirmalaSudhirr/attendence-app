import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/attendance_model.dart';
import '../models/employee_request_model.dart';

class AttendanceService extends GetxService {
  // Observable list of attendance records
  final RxList<AttendanceModel> attendanceRecords = <AttendanceModel>[].obs;

  // Observable list of leave/permission requests
  final RxList<EmployeeRequestModel> requests = <EmployeeRequestModel>[].obs;

  // Initialize service
  Future<AttendanceService> init() async {
    // In a real app, we would load data from API or local storage
    return this;
  }

  // Check in user
  Future<bool> checkIn(
    String userId,
    String orgId,
    double latitude,
    double longitude,
    String locationId,
  ) async {
    try {
      // Check if user already has an active check-in for today
      final today = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(today);

      final hasActiveCheckIn = attendanceRecords.any((record) {
        final recordDate = DateFormat('yyyy-MM-dd').format(record.checkInTime);
        return record.userId == userId &&
            recordDate == formattedDate &&
            record.checkOutTime == null;
      });

      if (hasActiveCheckIn) {
        return false;
      }

      // Create a new attendance record
      final newRecord = AttendanceModel(
        id: 'ATT${attendanceRecords.length + 1}',
        userId: userId,
        orgId: orgId,
        checkInTime: today,
        checkInLatitude: latitude,
        checkInLongitude: longitude,
        locationId: locationId,
      );

      // Add to records
      attendanceRecords.add(newRecord);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check out user
  Future<bool> checkOut(
    String userId,
    double latitude,
    double longitude,
  ) async {
    try {
      // Find active check-in for today
      final today = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(today);

      final index = attendanceRecords.indexWhere((record) {
        final recordDate = DateFormat('yyyy-MM-dd').format(record.checkInTime);
        return record.userId == userId &&
            recordDate == formattedDate &&
            record.checkOutTime == null;
      });

      if (index == -1) {
        return false;
      }

      // Update the record with check-out information
      final record = attendanceRecords[index];
      final updatedRecord = AttendanceModel(
        id: record.id,
        userId: record.userId,
        orgId: record.orgId,
        checkInTime: record.checkInTime,
        checkOutTime: today,
        checkInLatitude: record.checkInLatitude,
        checkInLongitude: record.checkInLongitude,
        checkOutLatitude: latitude,
        checkOutLongitude: longitude,
        locationId: record.locationId,
      );

      // Update record
      attendanceRecords[index] = updatedRecord;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get attendance records for a user
  List<AttendanceModel> getUserAttendance(String userId) {
    return attendanceRecords
        .where((record) => record.userId == userId)
        .toList();
  }

  // Get attendance records for an organization
  List<AttendanceModel> getOrganizationAttendance(String orgId) {
    return attendanceRecords.where((record) => record.orgId == orgId).toList();
  }

  // Get today's attendance for user
  AttendanceModel? getUserTodayAttendance(String userId) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      return attendanceRecords.firstWhere((record) {
        final recordDate = DateFormat('yyyy-MM-dd').format(record.checkInTime);
        return record.userId == userId && recordDate == today;
      });
    } catch (e) {
      return null;
    }
  }

  // Check if user has active check-in
  bool hasActiveCheckIn(String userId) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return attendanceRecords.any((record) {
      final recordDate = DateFormat('yyyy-MM-dd').format(record.checkInTime);
      return record.userId == userId &&
          recordDate == today &&
          record.checkOutTime == null;
    });
  }

  // Apply for leave or permission
  Future<bool> applyRequest({
    required String userId,
    required String employeeName,
    required String orgId,
    required String type,
    required String reason,
    required DateTime date,
  }) async {
    try {
      final requestId = 'REQ${requests.length + 1}';

      final request = EmployeeRequestModel(
        requestId: requestId,
        employeeName: employeeName,
        type: type,
        reason: reason,
        date: date,
        status: 'pending',
      );

      requests.add(request);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get employee requests for an organization
  List<EmployeeRequestModel> getOrgRequests(String orgId) {
    // In a real app, we would filter by organization ID
    return requests;
  }

  // Get requests for a specific user
  List<EmployeeRequestModel> getUserRequests(String employeeName) {
    return requests
        .where((request) => request.employeeName == employeeName)
        .toList();
  }

  // Update request status (approve/reject)
  Future<bool> updateRequestStatus(String requestId, String status) async {
    try {
      final index = requests.indexWhere((req) => req.requestId == requestId);

      if (index == -1) {
        return false;
      }

      final request = requests[index];
      final updatedRequest = EmployeeRequestModel(
        requestId: request.requestId,
        employeeName: request.employeeName,
        type: request.type,
        reason: request.reason,
        date: request.date,
        status: status,
      );

      requests[index] = updatedRequest;
      return true;
    } catch (e) {
      return false;
    }
  }
}
