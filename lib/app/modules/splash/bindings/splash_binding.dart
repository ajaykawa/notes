import 'package:get/get.dart';
import '../controllers/splash_controller.dart';
import '../../../data/services/firebase_service.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // FirebaseService should already exist from main.dart
    // But ensure it's available
    if (!Get.isRegistered<FirebaseService>()) {
      Get.put(FirebaseService(), permanent: true);
    }

    // Use Get.put to immediately create controller
    Get.put(SplashController());
  }
}
