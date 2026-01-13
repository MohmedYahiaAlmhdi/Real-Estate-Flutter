import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../auth/controllers/auth_controller.dart';

class SplashController extends GetxController {
  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    _decideRoute();
  }

  void _decideRoute() async {
    await Future.delayed(const Duration(seconds: 3));

    final token = _box.read('token');
    final userData = _box.read('user_data');
    bool seenOnboarding = _box.read('seenOnboarding') ?? false;

    if (token != null && userData != null) {

      final authCtrl = Get.find<AuthController>();
      authCtrl.fetchUserFromStorage();

      String role = userData['role'] ?? 'user';
      String status = userData['status'] ?? 'pending';

      if (role == 'admin') {
        Get.offAllNamed('/AdminDashboard');
      } else {
        if (status == 'approved') {
          Get.offAllNamed('/MainLayout');
        } else if (status == 'rejected') {
          Get.offAllNamed('/AuthScreen');
          Get.snackbar(
            "تم رفض الطلب",
            "نعتذر، لقد تم رفض طلب انضمامك من قبل الإدارة.",
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.offAllNamed('/AuthScreen');
          Get.snackbar(
            "حسابك قيد المراجعة",
            "يرجى انتظار موافقة الإدارة، سيتم إخطارك فور تفعيل الحساب.",
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 5),
          );
        }
      }
    } else {
      if (seenOnboarding) {
        Get.offAllNamed('/AuthScreen');
      } else {
        Get.offAllNamed('/OnboardingScreen');
      }
    }
  }
}
