import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/user_service.dart';
import '../../../routes/app_pages.dart';

/// Authentication state for the offline demo.
///
/// Any non-empty email/password pair creates a local session; no provider or
/// network call is involved. The test credentials remain available for demos.
class AuthenticationController extends GetxController {
  static const String dummyEmail = 'testuser@gmail.com';
  static const String dummyPassword = '123';
  static const String adminEmail = 'admin@ecom.local';
  static const String adminPassword = '123';

  final isLoading = false.obs;
  StorageService get _storage => Get.find<StorageService>();
  String? get token => _storage.token;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final resetEmailController = TextEditingController();
  final isPasswordHidden = true.obs;
  final isSignUp = false.obs;

  void togglePasswordVisibility() => isPasswordHidden.toggle();
  void toggleAuthMode() => isSignUp.toggle();

  void fillDummyUser() {
    emailController.text = dummyEmail;
    passwordController.text = dummyPassword;
    if (isSignUp.value && nameController.text.isEmpty) {
      nameController.text = 'Test User';
    }
  }

  void fillDummyAdmin() {
    emailController.text = adminEmail;
    passwordController.text = adminPassword;
  }

  void signInWithFacebook() =>
      _completeDemoAuth('Facebook Demo', 'facebook@ecom.local');
  void signInWithGoogle() =>
      _completeDemoAuth('Google Demo', 'google@ecom.local');

  void forgotPassword() {
    resetEmailController.text = emailController.text;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Reset Password',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'This offline demo simulates sending reset instructions.',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.snackbar(
                  'Demo reset',
                  'Reset instructions are simulated locally.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> signUp({String? email, String? password, String? name}) =>
      _authenticate(
        email: email ?? emailController.text.trim(),
        password: password ?? passwordController.text,
        name: name ?? nameController.text.trim(),
        successMessage: 'Demo account created',
      );

  Future<void> signIn({String? email, String? password}) => _authenticate(
    email: email ?? emailController.text.trim(),
    password: password ?? passwordController.text,
    successMessage: 'Signed in to the demo',
  );

  Future<void> _authenticate({
    required String email,
    required String password,
    String? name,
    required String successMessage,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return;
    }
    isLoading.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await _completeDemoAuth(
      name?.trim().isNotEmpty == true ? name!.trim() : _nameFromEmail(email),
      email,
      successMessage: successMessage,
    );
    isLoading.value = false;
  }

  Future<void> _completeDemoAuth(
    String displayName,
    String email, {
    String successMessage = 'Signed in to the demo',
  }) async {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    final user = UserModel(
      id: email.hashCode.abs(),
      email: email,
      firstName: parts.first.isEmpty ? 'Demo' : parts.first,
      lastName: parts.length > 1 ? parts.skip(1).join(' ') : 'User',
      role: email.toLowerCase().contains('admin') ? 'ADMIN' : 'CUSTOMER',
    );
    _storage.token = 'offline_demo_${user.id}';
    _storage.user = user;
    if (Get.isRegistered<UserService>()) {
      Get.find<UserService>().currentUser.value = user;
    }
    Get.snackbar('Demo mode', successMessage);
    Get.offAllNamed<dynamic>(Routes.home);
  }

  String _nameFromEmail(String email) {
    final local = email
        .split('@')
        .first
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .trim();
    return local.isEmpty
        ? 'Demo User'
        : local
              .split(' ')
              .map(
                (part) => part.isEmpty
                    ? part
                    : '${part[0].toUpperCase()}${part.substring(1)}',
              )
              .join(' ');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    resetEmailController.dispose();
    super.onClose();
  }
}
