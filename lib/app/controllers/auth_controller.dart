import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/core/app_colors.dart';
import 'package:hr_helper/app/routes/app_routes.dart';
import 'package:hr_helper/app/services/firebase_service.dart';
import 'package:hr_helper/app/services/storage_service.dart';

class AuthController extends GetxController {
  final GlobalKey<FormState> formkey = GlobalKey<FormState>();
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController callController;
  late TextEditingController nameController;
  late TextEditingController liscenceController;

  RxString selectedRole = "employee".obs;
  RxBool isLogin = true.obs;
  RxBool isLoadingEmail = false.obs;
  RxBool isLoadingGoogle = false.obs;
  RxBool rememberMe = true.obs;

  final FirebaseAuthService authService = Get.find();
  final StorageService storage = Get.find();

  @override
  void onInit() {
    emailController = TextEditingController();
    passwordController = TextEditingController();
    callController = TextEditingController();
    nameController = TextEditingController();
    liscenceController = TextEditingController();
    _loadRememberMe();
    super.onInit();
  }

  void _loadRememberMe() {
    rememberMe.value = storage.getRememberMe;
    final savedEmail = storage.getSavedEmail;
    if (savedEmail != null && savedEmail.isNotEmpty) {
      emailController.text = savedEmail;
    }
  }

  void clearForm() {
    emailController.clear();
    passwordController.clear();
    callController.clear();
    nameController.clear();
    liscenceController.clear();
  }

  Future<void> login() async {
    isLoadingEmail.value = true;
    try {
      final result = await authService
          .loginuser(
            emailController.text.trim(),
            passwordController.text.trim(),
          );

      if (result != null) {
        if (rememberMe.value) {
          await storage.setRememberMe(true);
          await storage.setSavedEmail(emailController.text.trim());
        } else {
          await storage.setRememberMe(false);
          await storage.clearSavedEmail();
        }
        Get.offAllNamed(AppRoutes.main_shell);
      }
    } catch (e) {
      final msg = _authErrorMessage(e);
      Get.snackbar('Login failed', msg, snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isLoadingEmail.value = false;
    }
  }

  static String _authErrorMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found for this email.';
        case 'wrong-password':
          return 'Wrong password. Try again.';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        case 'too-many-requests':
          return 'Too many attempts. Try again later.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'missing-client-identifier':
          return 'App verification failed (reCAPTCHA/Play Integrity). Try on a physical device or emulator with Google Play.';
        case 'captcha-check-failed':
          return 'Security check failed. Try on a physical device.';
        default:
          return e.message ?? e.code;
      }
    }
    final s = e.toString();
    if (s.contains('user-not-found')) return 'No account found for this email.';
    if (s.contains('wrong-password')) return 'Wrong password. Try again.';
    if (s.contains('invalid-email')) return 'Invalid email address.';
    if (s.contains('invalid-credential')) return 'Invalid email or password.';
    if (s.contains('network')) return 'Network error. Check your connection.';
    if (s.contains('too-many-requests')) return 'Too many attempts. Try again later.';
    if (s.contains('email-already-in-use')) return 'This email is already registered.';
    if (s.contains('weak-password')) return 'Password is too weak. Use at least 6 characters.';
    return s.length > 80 ? '${s.substring(0, 80)}...' : s;
  }

  Future<void> register(String role) async {
    isLoadingEmail.value = true;
    try {
      await authService
          .register(
            emailController.text.trim(),
            passwordController.text.trim(),
            role,
            nameController.text.trim(),
            callController.text.trim(),
          )
         ;
      Get.offAllNamed(AppRoutes.main_shell);
    }
     catch (e) {
      final msg = _authErrorMessage(e);
      Get.snackbar('Registration failed', msg, snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isLoadingEmail.value = false;
    }
  }

  Future<void> forgotPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar("Error", "Enter your email first", backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }
    isLoadingEmail.value = true;
    debugPrint('AuthController: forgotPassword() started');
    try {
      final ok = await authService.sendPasswordResetEmail(email);
      debugPrint('AuthController: forgotPassword result=$ok');
      if (ok) {
        Get.snackbar("Done", "Password reset link sent to $email", backgroundColor: AppColors.success, colorText: Colors.white);
      } else {
        Get.snackbar("Error", "Failed to send reset email. Check the email address.", backgroundColor: AppColors.error, colorText: Colors.white);
      }
    } catch (e, st) {
      debugPrint('AuthController: forgotPassword catch - error=$e stackTrace=$st');
      Get.snackbar("Error", _authErrorMessage(e), snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isLoadingEmail.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    isLoadingGoogle.value = true;
    debugPrint('AuthController: loginWithGoogle() started');
    try {
      final user = await authService.signInWithGoogle();
      debugPrint('AuthController: loginWithGoogle result=${user != null}');
      if (user != null) {
        await storage.setUserId(user.uid);
        await storage.setFirstTimeUser(false);
        if (rememberMe.value && user.email != null) {
          await storage.setRememberMe(true);
          await storage.setSavedEmail(user.email);
        }
        Get.offAllNamed(AppRoutes.main_shell);
      } else {
        Get.snackbar("Error", "Google sign-in failed or was cancelled.", snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.error, colorText: Colors.white);
      }
    } catch (e, st) {
      debugPrint('AuthController: loginWithGoogle catch - error=$e type=${e.runtimeType}');
      debugPrint('AuthController: stackTrace=$st');
      final msg = _authErrorMessage(e);
      Get.snackbar("Google sign-in failed", msg, snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.error, colorText: Colors.white);
    } finally {
      isLoadingGoogle.value = false;
      debugPrint('AuthController: loginWithGoogle() finished');
    }
  }

  Future<void> signOut() async {
    await authService.signOut();
    await storage.clearAuth();
    clearForm();
    Get.offAllNamed(AppRoutes.auth_screen);
  }
}