import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/user_service.dart';
import '../../../data/services/wishlist_service.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/sidebar/sidebar.dart';
import '../../cart/views/cart_view.dart';
import '../../categories/views/categories_view.dart';
import '../../products/controllers/products_controller.dart';
import '../../products/views/product_details_view.dart';
import '../../profile/views/profile_view.dart';
import '../../wishlist/views/wishlist_view.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: Obx(
          () => IndexedStack(
            index: controller.bottomNavIndex.value,
            children: [
              _buildHomeTab(context),
              const CategoriesView(),
              const WishlistView(),
              const CartView(),
              const ProfileView(),
            ],
          ),
        ),
      ),
      // This shell owns the navigation so it stays visible while tab content
      // scrolls and while switching between main sections.
      bottomNavigationBar: Obx(
        () => controller.bottomNavIndex.value == 0
            ? _buildBottomNav(context)
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const Sidebar(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: SafeArea(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                  builder: (context) => IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.menu, color: Colors.black, size: 24),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
                Image.asset(
                  'assets/images/logo.png',
                  width: 64,
                  height: 24,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Text(
                    'APP_NAME'.tr.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 2,
                      color: Colors.black,
                    ),
                  ),
                ),
                Builder(
                  builder: (context) {
                    final userService = Get.isRegistered<UserService>()
                        ? Get.find<UserService>()
                        : null;
                    final isLoggedIn =
                        userService != null &&
                        userService.isLoggedIn &&
                        userService.currentUser.value != null;
                    return GestureDetector(
                      onTap: () => Get.toNamed(Routes.profile),
                      child: isLoggedIn
                          ? ClipOval(
                              child: Image.asset(
                                'assets/images/avatar.png',
                                width: 30,
                                height: 30,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Color(0xFFE5E5E5),
                                      child: Icon(
                                        Icons.person,
                                        size: 18,
                                        color: Colors.black,
                                      ),
                                    ),
                              ),
                            )
                          : const CircleAvatar(
                              radius: 15,
                              backgroundColor: Color(0xFFE5E5E5),
                              child: Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                                color: Colors.black,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildHomeSearch(context),

          // Categories Tabs
          Obx(() {
            final categories = controller.categories;
            final selected = controller.selectedCategory;
            return SizedBox(
              height: 72,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 16, 0, 18),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected =
                      cat.toLowerCase() == selected.toLowerCase();

                  return GestureDetector(
                    onTap: () => controller.selectCategory(cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFA6F1C)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFFA6F1C)
                              : const Color(0xFFD7D7D7),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFFA0A0A0),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),

          const SizedBox(height: 4),

          // Product Grid
          Expanded(
            child: Obx(() {
              final products = _orderedProducts(controller.filteredProducts);
              if (products.isEmpty) {
                return Center(
                  child: Text(
                    'NO_PRODUCTS_FOUND'.tr,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                );
              }

              return GridView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 19,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 228,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return _buildProductCard(context, product);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeSearch(BuildContext context) {
    return Obx(() {
      final isFocused = controller.isSearchActive.value;
      final hasQuery = controller.searchQuery.value.trim().isNotEmpty;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 19, 16, 16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isFocused ? Colors.black : const Color(0xFFBFBFBF),
            ),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Icon(Icons.search, size: 20, color: Colors.black),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller.searchController,
                  focusNode: controller.searchFocusNode,
                  autofocus: false,
                  onTap: controller.enterSearch,
                  onTapOutside: (_) => controller.dismissSearch(),
                  onChanged: controller.onSearchChanged,
                  onSubmitted: (_) => controller.dismissSearch(),
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.text,
                  autocorrect: false,
                  style: const TextStyle(color: Colors.black, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (hasQuery)
                IconButton(
                  tooltip: 'CLEAR_SEARCH'.tr,
                  onPressed: controller.clearSearch,
                  icon: const Icon(Icons.close, size: 18),
                ),
            ],
          ),
        ),
      );
    });
  }

  List<Product> _orderedProducts(List<Product> products) {
    const preferred = <String>[
      'Phone ( 4a )',
      'Phone ( 4b )',
      'Phone ( 4a ) Pro',
      'Phone ( 3a ) Lite',
    ];
    final ordered = <Product>[];
    for (final name in preferred) {
      ordered.addAll(products.where((product) => product.name == name));
    }
    ordered.addAll(
      products.where((product) => !preferred.contains(product.name)),
    );
    return ordered;
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main Product Card
        GestureDetector(
          onTap: () => _showProductDetails(context, product),
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x19201B56),
                  blurRadius: 30,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 28,
                  left: 33,
                  width: 96,
                  height: 96,
                  child: _buildProductImage(
                    product.firstImageUrl,
                    product.name,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 20,
                  child: _buildFavoriteButton(product),
                ),
                Positioned(
                  top: 130,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Text(
                        product.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        product.price % 1 == 0
                            ? '\$${product.price.toInt()}'
                            : '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Colors.black,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Overlapping Black Squircle Bag Button
        Positioned(
          left: 61,
          bottom: 0,
          child: GestureDetector(
            onTap: () => controller.addToCart(product),
            child: Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteButton(Product product) {
    Widget button() {
      final isFavorite = controller.isFavorite(product.id);
      return GestureDetector(
        onTap: () => controller.toggleFavorite(product.id),
        behavior: HitTestBehavior.opaque,
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: Colors.black,
          size: 20,
        ),
      );
    }

    return Get.isRegistered<WishlistService>() ? Obx(button) : button();
  }

  Widget _buildProductImage(String? url, String name) {
    if (url != null && url.isNotEmpty) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              _buildPlaceholderImage(name),
        );
      }
      return Image.asset(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholderImage(name),
      );
    }
    return _buildPlaceholderImage(name);
  }

  Widget _buildPlaceholderImage(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('watch')) {
      return Container(
        width: 80,
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F7F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF88A999),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2824),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF88A999), width: 2.5),
              ),
              child: const Center(
                child: Icon(
                  Icons.access_time_filled,
                  size: 26,
                  color: Colors.white,
                ),
              ),
            ),
            Container(
              width: 14,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF88A999),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      );
    } else if (lower.contains('headphone') || lower.contains('audio')) {
      return Container(
        width: 80,
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F6F9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.headphones, size: 68, color: Color(0xFF8FA7B8)),
        ),
      );
    }
    return const Icon(Icons.phone_android, size: 64, color: Colors.black26);
  }

  Widget _buildBottomNav(BuildContext context) {
    return Obx(() {
      final active = controller.bottomNavIndex.value;
      return Container(
        color: Colors.white,
        height: 109,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 33, 16, 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navItem(0, Icons.home_outlined, active == 0),
              _navItem(1, Icons.grid_view_rounded, active == 1),
              _navItem(2, Icons.favorite_border, active == 2),
              _navItem(3, Icons.shopping_bag_outlined, active == 3),
              _navItem(4, Icons.person_outline, active == 4),
            ],
          ),
        ),
      );
    });
  }

  Widget _navItem(int index, IconData icon, bool isActive) {
    return GestureDetector(
      onTap: () => controller.onBottomNavTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: isActive ? 44 : 24,
        height: isActive ? 44 : 24,
        padding: isActive ? const EdgeInsets.all(10) : EdgeInsets.zero,
        decoration: isActive
            ? BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              )
            : null,
        child: Icon(
          icon,
          color: isActive ? Colors.white : Colors.black,
          size: 24,
        ),
      ),
    );
  }

  void _showProductDetails(BuildContext context, Product product) {
    Get.to(() => ProductDetailsView(product: product));
  }
}
