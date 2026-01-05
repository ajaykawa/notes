import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // Form Keys
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  // Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Observable variables
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  // Login
  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      final user = await _authRepository.loginWithEmail(
        emailController.text,
        passwordController.text,
      );

      isLoading.value = false;

      if (user != null) {
        print('Login successful, navigating to HOME');
        // Clear text fields
        emailController.clear();
        passwordController.clear();

        // Navigate to home
        Get.offAllNamed(AppRoutes.HOME);

        // Show success message
        Get.snackbar(
          'Welcome Back!',
          'Login successful',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
          duration: const Duration(seconds: 2),
        );
      } else {
        print('Login failed - user is null');
      }
    } catch (e) {
      isLoading.value = false;
      print('Login error: $e');
      Get.snackbar(
        'Error',
        'Login failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  // Sign Up
  Future<void> signUp() async {
    if (!signupFormKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      final user = await _authRepository.signUpWithEmail(
        emailController.text,
        passwordController.text,
      );

      isLoading.value = false;

      if (user != null) {
        print('Signup successful, navigating to HOME');
        // Clear text fields
        emailController.clear();
        passwordController.clear();
        confirmPasswordController.clear();

        // Navigate to home
        Get.offAllNamed(AppRoutes.HOME);

        // Show success message
        Get.snackbar(
          'Welcome!',
          'Account created successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
          duration: const Duration(seconds: 2),
        );
      } else {
        print('Signup failed - user is null');
      }
    } catch (e) {
      isLoading.value = false;
      print('Signup error: $e');
      Get.snackbar(
        'Error',
        'Signup failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  // Logout
  Future<void> logout() async {
    await _authRepository.logout();
    Get.offAllNamed(AppRoutes.LOGIN);
    Get.snackbar(
      'Goodbye!',
      'Logged out successfully',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // Navigate to Signup
  void goToSignup() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    Get.toNamed(AppRoutes.SIGNUP);
  }

  // Navigate to Login
  void goToLogin() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    Get.back();
  }
}
