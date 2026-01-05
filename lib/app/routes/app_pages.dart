import 'package:get/get.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/add_edit_note/bindings/note_binding.dart';
import '../modules/add_edit_note/views/add_edit_note_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.SIGNUP,
      page: () => const SignupView(),
      binding: AuthBinding(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.ADD_NOTE,
      page: () => const AddEditNoteView(),
      binding: NoteBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.EDIT_NOTE,
      page: () => const AddEditNoteView(isEdit: true),
      binding: NoteBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
