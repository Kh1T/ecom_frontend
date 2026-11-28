import 'package:get/get.dart';

import '../../../data/services/storage_service.dart';
import '../controllers/authentication_controller.dart';

class AuthenticationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StorageService>(() => StorageService());
    Get.lazyPut<AuthenticationController>(() => AuthenticationController());
  }
}
