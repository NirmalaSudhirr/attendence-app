import 'package:get/get.dart';
import '../models/attendence_model.dart';
import '../services/attendance_service.dart';
import 'auth_controller.dart';

class AttendanceController extends GetxController {
  final RxList<AttendanceModel> records = <AttendanceModel>[].obs;
  final authController = Get.find<AuthController>();

  void fetchUserAttendance() async {
    final data = await AttendanceService().getAttendance(authController.currentUser.value!.id);
    records.assignAll(data);
  }

  Future<void> applyAttendance(String type, String reason, DateTime date) async {
    await AttendanceService().applyAttendance(
      userId: authController.currentUser.value!.id,
      type: type,
      reason: reason,
      date: date,
    );
    fetchUserAttendance();
  }
}
