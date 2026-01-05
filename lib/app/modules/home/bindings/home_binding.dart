import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/firebase_service.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure services are available
    if (!Get.isRegistered<FirebaseService>()) {
      Get.put(FirebaseService(), permanent: true);
    }

    if (!Get.isRegistered<NoteRepository>()) {
      Get.put(NoteRepository(), permanent: true);
    }

    if (!Get.isRegistered<AuthRepository>()) {
      Get.put(AuthRepository(), permanent: true);
    }

    // Create home controller
    Get.lazyPut(() => HomeController());
  }
}
