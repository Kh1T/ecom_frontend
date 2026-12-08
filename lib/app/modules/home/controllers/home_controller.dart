import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/cart_service.dart';
import '../../../data/services/wishlist_service.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../products/controllers/products_controller.dart';

class HomeController extends GetxController {
  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();
  final isSearchActive = false.obs;
  final searchQuery = ''.obs;
  final selectedSort = 'default'.obs;
  final bottomNavIndex = 0.obs;
  final localSelectedCategory = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    searchFocusNode.addListener(() {
      isSearchActive.value = searchFocusNode.hasFocus;
    });
  }

  // Sample products matching design
  static final List<Product> defaultSampleProducts = [
    Product(
      id: 1,
      name: 'Phone ( 4a )',
      description: 'High performance smartphone with transparent back design.',
      category: 'Phones',
      price: 299.0,
      stockQuantity: 100,
      sku: 'PHONE-4A',
      imageUrls: ['assets/images/phone_4a.png'],
    ),
    Product(
      id: 2,
      name: 'Phone ( 4b )',
      description: 'Flagship smartphone with advanced camera setup.',
      category: 'Phones',
      price: 499.0,
      stockQuantity: 50,
      sku: 'PHONE-4B',
      imageUrls: ['assets/images/phone_4b.png'],
    ),
    Product(
      id: 5,
      name: 'CMF Watch 3 Pro',
      description: 'Smartwatch with AMOLED display, GPS, and health tracking.',
      category: 'Accessories',
      price: 99.0,
      stockQuantity: 60,
      sku: 'CMF-WATCH-3PRO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
    Product(
      id: 6,
      name: 'CMF Headphone Pro',
      description: 'Active noise cancelling wireless over-ear headphones.',
      category: 'Audios',
      price: 79.0,
      stockQuantity: 45,
      sku: 'CMF-HEADPHONE-PRO',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
    Product(
      id: 3,
      name: 'Phone ( 4a ) Pro',
      description: 'Pro tier smartphone with peak performance.',
      category: 'Phones',
      price: 519.0,
      stockQuantity: 30,
      sku: 'PHONE-4APRO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
    Product(
      id: 4,
      name: 'Phone ( 3a ) Lite',
      description: 'Lightweight smartphone with essential features.',
      category: 'Phones',
      price: 199.0,
      stockQuantity: 80,
      sku: 'PHONE-3ALITE',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
    // Additional local catalog items make the Home grid scrollable in demo mode.
    Product(
      id: 7,
      name: 'Phone ( 4a ) Demo',
      description: 'Additional demo listing using the Phone ( 4a ) photo.',
      category: 'Phones',
      price: 329.0,
      stockQuantity: 40,
      sku: 'PHONE-4A-DEMO',
      imageUrls: ['assets/images/phone_4a.png'],
    ),
    Product(
      id: 8,
      name: 'Phone ( 4b ) Demo',
      description: 'Additional demo listing using the Phone ( 4b ) photo.',
      category: 'Phones',
      price: 529.0,
      stockQuantity: 35,
      sku: 'PHONE-4B-DEMO',
      imageUrls: ['assets/images/phone_4b.png'],
    ),
    Product(
      id: 9,
      name: 'Watch Demo',
      description: 'Additional demo wearable listing.',
      category: 'Accessories',
      price: 119.0,
      stockQuantity: 25,
      sku: 'WATCH-DEMO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
    Product(
      id: 10,
      name: 'Headphone Demo',
      description: 'Additional demo audio listing.',
      category: 'Audios',
      price: 89.0,
      stockQuantity: 25,
      sku: 'HEADPHONE-DEMO',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
    Product(
      id: 11,
      name: 'Phone ( 3a ) Plus',
      description: 'Additional demo listing using the Phone ( 3a ) photo.',
      category: 'Phones',
      price: 239.0,
      stockQuantity: 45,
      sku: 'PHONE-3A-PLUS',
      imageUrls: ['assets/images/phone_3a_lite.png'],
    ),
    Product(
      id: 12,
      name: 'Phone ( 4a ) Pro Demo',
      description: 'Additional demo listing using the Pro phone photo.',
      category: 'Phones',
      price: 549.0,
      stockQuantity: 20,
      sku: 'PHONE-4APRO-DEMO',
      imageUrls: ['assets/images/phone_4a_pro.png'],
    ),
  ];

  ProductsController? get _productsController =>
      Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : null;

  List<String> get categories {
    final set = <String>{'All', 'Accessories', 'Phones', 'Audios'};
    final pc = _productsController;
    if (pc != null && pc.products.isNotEmpty) {
      for (final p in pc.products) {
        if (p.category.isNotEmpty) {
          set.add(p.category);
        }
      }
    }
    return set.toList();
  }

  String get selectedCategory => localSelectedCategory.value;

  List<Product> get allProducts {
    final pc = _productsController;
    if (pc != null && pc.products.isNotEmpty) {
      return pc.products;
    }
    return defaultSampleProducts;
  }

  List<Product> get filteredProducts {
    var list = allProducts;
    if (selectedCategory != 'All') {
      list = list
          .where(
            (p) => p.category.toLowerCase() == selectedCategory.toLowerCase(),
          )
          .toList();
    }
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where(
            (p) =>
                p.name.toLowerCase().contains(query) ||
                (p.description ?? '').toLowerCase().contains(query),
          )
          .toList();
    }
    if (selectedSort.value == 'price_asc') {
      list = List.from(list)..sort((a, b) => a.price.compareTo(b.price));
    } else if (selectedSort.value == 'price_desc') {
      list = List.from(list)..sort((a, b) => b.price.compareTo(a.price));
    } else if (selectedSort.value == 'name_asc') {
      list = List.from(list)..sort((a, b) => a.name.compareTo(b.name));
    }
    return list;
  }

  void enterSearch() {
    if (!searchFocusNode.hasFocus) {
      searchFocusNode.requestFocus();
    }
  }

  void dismissSearch() {
    searchFocusNode.unfocus();
    isSearchActive.value = false;
  }

  void exitSearch() {
    dismissSearch();
    searchController.clear();
    searchQuery.value = '';
  }

  void setSort(String sort) {
    selectedSort.value = sort;
  }

  void selectCategory(String category) {
    localSelectedCategory.value = category;
    _productsController?.filterByCategory(category);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    dismissSearch();
  }

  WishlistService? get _wishlist =>
      Get.isRegistered<WishlistService>() ? Get.find<WishlistService>() : null;

  bool isFavorite(int productId) => _wishlist?.isFavorite(productId) ?? false;

  void toggleFavorite(int productId) {
    _wishlist?.toggle(productId);
  }

  Future<void> addToCart(Product product) async {
    final cartService = Get.isRegistered<CartService>()
        ? Get.find<CartService>()
        : null;
    if (Get.isRegistered<CartController>()) {
      await Get.find<CartController>().addProduct(product);
    } else if (cartService != null) {
      await cartService.addItem(product);
    }

    Get.snackbar(
      'ADDED_TO_CART'.tr,
      'PRODUCT_ADDED'.trParams({'name': product.name}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void onBottomNavTapped(int index) {
    bottomNavIndex.value = index;
  }

  @override
  void onClose() {
    searchFocusNode.unfocus();
    searchFocusNode.dispose();
    searchController.dispose();
    super.onClose();
  }
}
