import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseService _firebaseService = FirebaseService();

  // Sign Up with Email & Password
  Future<UserModel?> signUpWithEmail(String email, String password) async {
    try {
      print('Attempting signup with: $email');

      await _firebaseService.auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Get current user
      await Future.delayed(const Duration(milliseconds: 500));
      final currentUser = _firebaseService.auth.currentUser;

      if (currentUser != null) {
        print('Signup successful: ${currentUser.uid}');

        final user = UserModel(
          id: currentUser.uid,
          email: currentUser.email ?? email,
          createdAt: DateTime.now(),
        );

        // Save to Firestore (non-blocking)
        try {
          await _firebaseService.firestore
              .collection('users')
              .doc(user.id)
              .set(user.toJson());
          print('User saved to Firestore');
        } catch (e) {
          print('Firestore save error (non-critical): $e');
        }

        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      _handleAuthError(e);
      return null;
    } catch (e) {
      print('Unexpected signup error: $e');
      Get.snackbar('Error', 'Signup failed');
      return null;
    }
  }

  // Login with Email & Password
  Future<UserModel?> loginWithEmail(String email, String password) async {
    try {
      print('Attempting login with: $email');

      // Sign in
      await _firebaseService.auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Wait for auth state to update
      await Future.delayed(const Duration(milliseconds: 500));

      // Get current user
      final currentUser = _firebaseService.auth.currentUser;

      print('Current user after login: ${currentUser?.uid}');

      if (currentUser != null) {
        print('Login successful - creating user model');

        final user = UserModel(
          id: currentUser.uid,
          email: currentUser.email ?? email,
          createdAt: DateTime.now(),
        );

        // Try to save/update in Firestore (non-blocking)
        try {
          await _firebaseService.firestore
              .collection('users')
              .doc(user.id)
              .set(user.toJson(), );
        } catch (e) {
          print('Firestore error (non-critical): $e');
        }

        return user;
      }

      print('Current user is null after login');
      return null;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      _handleAuthError(e);
      return null;
    } catch (e) {
      print('Unexpected login error: $e');
      Get.snackbar('Error', 'Login failed');
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _firebaseService.auth.signOut();
      print('User logged out successfully');
    } catch (e) {
      print('Logout error: $e');
    }
  }

  // Get Current User
  User? getCurrentUser() {
    return _firebaseService.currentUser;
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _firebaseService.isLoggedIn;
  }

  // Handle Firebase Auth Errors
  void _handleAuthError(FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'email-already-in-use':
        message = 'This email is already registered';
        break;
      case 'invalid-email':
        message = 'Invalid email address';
        break;
      case 'weak-password':
        message = 'Password is too weak (min 6 characters)';
        break;
      case 'user-not-found':
        message = 'No user found with this email';
        break;
      case 'wrong-password':
        message = 'Incorrect password';
        break;
      case 'invalid-credential':
        message = 'Invalid email or password';
        break;
      case 'user-disabled':
        message = 'This account has been disabled';
        break;
      case 'too-many-requests':
        message = 'Too many attempts. Try again later';
        break;
      default:
        message = e.message ?? 'Authentication failed';
    }

    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.1),
      colorText: Colors.red,
      duration: const Duration(seconds: 3),
    );
  }
}
