import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/user_service.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_theme.dart';
import '../../dashboard/controllers/language_controller.dart';
import '../../home/controllers/home_controller.dart';
import 'account_details_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static const _muted = Color(0xFFA1A1A1);
  static const _line = Color(0xFFE1E1E1);
  static const _iconLine = Color(0xFFE0E0E0);

  UserService? get _userService =>
      Get.isRegistered<UserService>() ? Get.find<UserService>() : null;

  @override
  Widget build(BuildContext context) {
    final userService = _userService;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(() {
          final user = userService?.currentUser.value;
          final isLoggedIn = userService?.isLoggedIn == true && user != null;
          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(32, 22, 32, 24),
                  children: [
                    const _SectionTitle('General'),
                    const SizedBox(height: 20),
                    _AccountTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Account Details',
                      subtitle: isLoggedIn
                          ? user.email
                          : 'Sign in to manage your account',
                      onTap: isLoggedIn
                          ? () => Get.to(() => AccountDetailsView(user: user))
                          : () => Get.toNamed(Routes.authentication),
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.credit_card_outlined,
                      title: 'Payment Method',
                      subtitle: 'Add your credit or debit card',
                      onTap: () => _comingSoon('Payment Method'),
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.location_on_outlined,
                      title: 'Delivery Addresses',
                      subtitle: 'Edit or add new address',
                      onTap: () => _comingSoon('Delivery Addresses'),
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.shield_outlined,
                      title: 'Security & Password',
                      subtitle: 'Edit your password',
                      onTap: () => _comingSoon('Security & Password'),
                    ),
                    const SizedBox(height: 26),
                    const _SectionTitle('Setting'),
                    const SizedBox(height: 18),
                    if (isLoggedIn && user.isAdmin) ...[
                      _AccountTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'Store Management',
                        subtitle: 'Add and manage products',
                        onTap: () => Get.toNamed(Routes.admin),
                      ),
                      _divider(),
                    ],
                    _AccountTile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Manage your notifications',
                      onTap: () => _comingSoon('Notifications'),
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      subtitle: 'English / ខ្មែរ',
                      onTap: _showLanguagePicker,
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.info_outline_rounded,
                      title: 'Privacy & Policy',
                      onTap: () => _comingSoon('Privacy & Policy'),
                    ),
                    _divider(),
                    _AccountTile(
                      icon: Icons.phone_outlined,
                      title: 'Contact Us',
                      onTap: () => _comingSoon('Contact Us'),
                    ),
                    const SizedBox(height: 34),
                    if (isLoggedIn)
                      Center(
                        child: TextButton(
                          onPressed: () {
                            userService?.clear();
                            Get.offAllNamed(Routes.home);
                          },
                          child: const Text(
                            'Log Out',
                            style: TextStyle(
                              color: Color(0xFFED1C24),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: TextButton(
                          onPressed: () => Get.toNamed(Routes.authentication),
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 82,
      child: Row(
        children: [
          const SizedBox(width: 32),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.arrow_back, size: 32, color: Colors.black),
            onPressed: _goBack,
          ),
          const Expanded(
            child: Center(
              child: Text(
                'My Account',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ),
          ),
          const SizedBox(width: 64),
        ],
      ),
    );
  }

  void _goBack() {
    if (Get.key.currentState?.canPop() == true) {
      Get.back();
    } else if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().onBottomNavTapped(0);
    }
  }

  Widget _divider() => const Divider(height: 1, thickness: 1, color: _line);

  void _showLanguagePicker() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Language',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              ListTile(
                title: const Text('English'),
                onTap: () => _changeLanguage('en_US'),
              ),
              ListTile(
                title: const Text('ខ្មែរ'),
                onTap: () => _changeLanguage('km_KH'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _changeLanguage(String language) {
    if (Get.isRegistered<LanguageController>()) {
      Get.find<LanguageController>().changeLanguage(language);
    } else {
      Get.updateLocale(
        Locale(language.split('_').first, language.split('_').last),
      );
    }
    Get.back();
  }

  void _comingSoon(String feature) {
    Get.snackbar(
      feature,
      'This feature is coming soon.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: subtitle == null ? 68 : 78,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ProfileView._iconLine, width: 2),
              ),
              child: Icon(icon, color: const Color(0xFF555555), size: 25),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ProfileView._muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black, size: 24),
          ],
        ),
      ),
    );
  }
}
