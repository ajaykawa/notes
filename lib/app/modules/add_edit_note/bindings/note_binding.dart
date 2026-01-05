import 'package:get/get.dart';
import '../controllers/note_controller.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/services/firebase_service.dart';

class NoteBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure services are available
    if (!Get.isRegistered<FirebaseService>()) {
      Get.put(FirebaseService(), permanent: true);
    }

    if (!Get.isRegistered<NoteRepository>()) {
      Get.put(NoteRepository(), permanent: true);
    }

    // Create note controller
    Get.lazyPut(() => NoteController());
  }
}
