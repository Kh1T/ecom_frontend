import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';

class AccountDetailsView extends StatefulWidget {
  final UserModel user;

  const AccountDetailsView({super.key, required this.user});

  @override
  State<AccountDetailsView> createState() => _AccountDetailsViewState();
}

class _AccountDetailsViewState extends State<AccountDetailsView> {
  late final TextEditingController usernameController;
  late final TextEditingController mobileController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController(text: widget.user.fullName);
    mobileController = TextEditingController();
    emailController = TextEditingController(text: widget.user.email);
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
          onPressed: Get.back,
        ),
        title: const Text(
          'Account Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 86, 32, 28),
          child: Column(
            children: [
              _buildField(usernameController, 'Username'),
              const SizedBox(height: 18),
              _buildField(
                mobileController,
                'Mobile Number',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 18),
              _buildField(
                emailController,
                'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              _buildField(passwordController, 'Password', obscureText: true),
              const SizedBox(height: 96),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () {
                    if (isEditing) {
                      Get.snackbar(
                        'Account Details',
                        'Account editing is not connected yet.',
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 8,
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                      );
                    }
                    setState(() => isEditing = !isEditing);
                  },
                  child: Text(isEditing ? 'Save' : 'Edit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String hint, {
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    return SizedBox(
      height: 74,
      child: TextField(
        controller: controller,
        enabled: isEditing,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 17, color: Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 17),
          contentPadding: const EdgeInsets.symmetric(horizontal: 30),
          enabledBorder: _border(Colors.black),
          disabledBorder: _border(const Color(0xFFC4C4C4)),
          focusedBorder: _border(Colors.black),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(26),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }
}
