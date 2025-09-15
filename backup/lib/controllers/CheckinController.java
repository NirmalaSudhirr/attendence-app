import 'package:get/get.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import 'auth_controller.dart';

class CheckinController extends GetxController {
  final RxBool isCheckedIn = false.obs;
  final authController = Get.find<AuthController>();
  final Rx<LocationModel?> location = Rx<LocationModel?>(null);

  Future<void> performCheckin() async {
    final loc = await LocationService().getAllowedLocation(authController.currentUser.value!.organizationId);
    location.value = loc;
    bool success = await LocationService().validateLocation(loc);
    isCheckedIn.value = success;
  }
}
