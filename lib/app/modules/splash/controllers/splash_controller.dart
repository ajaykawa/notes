import 'package:get/get.dart';
import '../../../data/services/firebase_service.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  late final FirebaseService _firebaseService;

  @override
  void onInit() {
    super.onInit();
    print('🚀 SplashController initialized');

    // Get FirebaseService instance
    _firebaseService = Get.find<FirebaseService>();

    // Start navigation after initialization
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    print('⏳ Starting navigation timer...');

    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 2));

    // Check authentication status
    final isLoggedIn = _firebaseService.isLoggedIn;
    final userId = _firebaseService.currentUserId;

    print('🔐 Auth Status: isLoggedIn=$isLoggedIn, userId=$userId');

    if (isLoggedIn && userId != null) {
      print('✅ User is logged in, navigating to HOME');
      Get.offAllNamed(AppRoutes.HOME);
    } else {
      print('❌ User not logged in, navigating to LOGIN');
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }
}
