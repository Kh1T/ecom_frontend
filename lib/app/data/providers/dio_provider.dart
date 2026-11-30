import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';

/// Legacy Dio configuration retained for project compatibility.
///
/// The offline demo's API facade never delegates to this instance, so no Dio
/// request is made by the application.
class DioProvider {
  DioProvider._();

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {'Content-Type': 'application/json'},
          ),
        )
        ..interceptors.addAll([
          if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true),
        ]);

  static Dio get dio => _dio;
}
