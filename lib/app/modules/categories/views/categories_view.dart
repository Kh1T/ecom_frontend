import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_theme.dart';
import '../../home/controllers/home_controller.dart';
import '../../products/controllers/products_controller.dart';
import '../../products/views/product_details_view.dart';
import '../controllers/categories_controller.dart';

class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  static const _background = Color(0xFFF7F7F7);
  static const _divider = Color(0xFFE1E1E1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final selected = controller.selectedCategory.value;
          return Column(
            children: [
              _buildHeader(selected),
              Expanded(
                child: selected == null
                    ? _buildCategoryList()
                    : _buildProductGrid(selected),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader(String? selectedCategory) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 16),
          GestureDetector(
            onTap: selectedCategory == null
                ? _goBackToHome
                : controller.clearSelectedCategory,
            child: const Icon(Icons.arrow_back, size: 24, color: Colors.black),
          ),
          Expanded(
            child: Center(
              child: Text(
                selectedCategory ?? 'Categories',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  void _goBackToHome() {
    if (Get.key.currentState?.canPop() == true) {
      Get.back();
    } else if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().onBottomNavTapped(0);
    }
  }

  Widget _buildCategoryList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, index) => _CategoryRow(
        item: _items[index],
        onTap: () => controller.selectCategory(_items[index].filter),
      ),
    );
  }

  Widget _buildProductGrid(String category) {
    final products = controller.productsFor(category);
    if (products.isEmpty) {
      return const Center(child: Text('No products in this category'));
    }
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.62,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) => _buildProductCard(products[index]),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Get.to(() => ProductDetailsView(product: product)),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: _buildImage(product),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            product.price % 1 == 0
                ? '\$${product.price.toInt()}'
                : '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton.icon(
              onPressed: () => _addToCart(product),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.shopping_bag_outlined, size: 16),
              label: const Text(
                'ADD',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(Product product) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().addToCart(product);
    }
  }

  Widget _buildImage(Product product) {
    final url = product.firstImageUrl;
    if (url == null || url.isEmpty) return _placeholder();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return Image.asset(
      url,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() =>
      const Icon(Icons.phone_android, size: 56, color: Colors.black26);

  static const _items = <_CategoryItem>[
    _CategoryItem(
      label: 'Phones',
      filter: 'Phones',
      imagePath: 'assets/images/phone_4b.png',
    ),
    _CategoryItem(
      label: 'Accessories',
      filter: 'Accessories',
      icon: Icons.power,
    ),
    _CategoryItem(
      label: 'Head Phone',
      filter: 'Audios',
      imagePath: 'assets/images/cmf_headphone_pro.png',
    ),
    _CategoryItem(
      label: 'Watches',
      filter: 'Accessories',
      imagePath: 'assets/images/cmf_watch_3_pro.png',
    ),
    _CategoryItem(
      label: 'More Products',
      filter: 'All',
      imagePath: 'assets/images/phone_3a_lite.png',
    ),
  ];
}

class _CategoryItem {
  const _CategoryItem({
    required this.label,
    required this.filter,
    this.imagePath,
    this.icon,
  });

  final String label;
  final String filter;
  final String? imagePath;
  final IconData? icon;
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.item, required this.onTap});

  final _CategoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CategoriesView._background,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 134,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: CategoriesView._divider)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 24),
              SizedBox(
                width: 92,
                height: 110,
                child: item.imagePath != null
                    ? Image.asset(item.imagePath!, fit: BoxFit.contain)
                    : Icon(item.icon, size: 64, color: Colors.black),
              ),
              const SizedBox(width: 23),
              Expanded(
                child: Text(
                  item.label,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
