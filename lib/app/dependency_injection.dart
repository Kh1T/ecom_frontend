import 'package:get/get.dart';

import 'data/services/location_service.dart';
import 'data/services/cart_service.dart';
import 'data/services/storage_service.dart';
import 'data/services/user_service.dart';
import 'data/services/wishlist_service.dart';

class DependencyInjection {
  static Future<void> init() async {
    final storage = await StorageService.init();
    Get.put<StorageService>(storage, permanent: true);
    final wishlist = await WishlistService().init();
    Get.put<WishlistService>(wishlist, permanent: true);
    final cart = await CartService().init();
    Get.put<CartService>(cart, permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<UserService>(UserService(), permanent: true);
  }
}
