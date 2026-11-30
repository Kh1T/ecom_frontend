import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecom_frontend/app/dependency_injection.dart';
import 'package:ecom_frontend/app/modules/home/views/home_view.dart';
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
}
