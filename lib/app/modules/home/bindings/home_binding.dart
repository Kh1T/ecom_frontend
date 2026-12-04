import 'package:get/get.dart';

import '../../../data/services/cart_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/user_service.dart';
import '../../../data/services/wishlist_service.dart';
import '../../products/controllers/products_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../categories/controllers/categories_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.lazyPut<StorageService>(() => StorageService());
    }
    if (!Get.isRegistered<UserService>()) {
      Get.lazyPut<UserService>(() => UserService());
    }
    if (!Get.isRegistered<CartService>()) {
      Get.putAsync<CartService>(() => CartService().init());
    }
    if (!Get.isRegistered<WishlistService>()) {
      Get.putAsync<WishlistService>(() => WishlistService().init());
    }
    if (!Get.isRegistered<ProductsController>()) {
      Get.lazyPut<ProductsController>(() => ProductsController());
    }
    if (!Get.isRegistered<CartController>()) {
      Get.put<CartController>(CartController(), permanent: true);
    }
    if (!Get.isRegistered<CategoriesController>()) {
      Get.put<CategoriesController>(CategoriesController(), permanent: true);
    }
    if (!Get.isRegistered<WishlistController>()) {
      Get.put<WishlistController>(WishlistController(), permanent: true);
    }
    // Home owns the persistent tab shell and its search FocusNode. Keep it
    // alive across route resets (for example, after sign-in or checkout).
    if (!Get.isRegistered<HomeController>()) {
      Get.put<HomeController>(HomeController(), permanent: true);
    }
  }
}
