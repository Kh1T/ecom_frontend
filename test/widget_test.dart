import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecom_frontend/app/dependency_injection.dart';
import 'package:ecom_frontend/app/modules/home/views/home_view.dart';
import 'package:ecom_frontend/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:ecom_frontend/app/routes/app_pages.dart';
import 'package:ecom_frontend/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    await DependencyInjection.init();
  });

  tearDown(Get.reset);

  testWidgets('App renders initial route', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(initialLocale: Locale('en', 'US')));
    await tester.pumpAndSettle();

    // Verify that the initial home view is shown even when unauthenticated.
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('Wishlist controller survives leaving the wishlist route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialLocale: Locale('en', 'US')));
    await tester.pumpAndSettle();

    Get.toNamed(Routes.wishlist);
    await tester.pumpAndSettle();
    expect(Get.isRegistered<WishlistController>(), isTrue);

    Get.find<WishlistController>().browseProducts();
    await tester.pumpAndSettle();
    expect(Get.isRegistered<WishlistController>(), isTrue);
    expect(find.byType(HomeView), findsOneWidget);
  });
}
