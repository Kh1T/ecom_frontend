import 'package:dio/dio.dart';

import '../services/storage_service.dart';

/// Offline-safe API facade retained for compatibility with the app structure.
///
/// Every method returns an empty local response and deliberately performs no
/// Dio request. Feature providers use their own local mock data instead.
class ApiProvider {
  final StorageService _storage;

  ApiProvider(this._storage);

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _offlineResponse<T>(path);
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _offlineResponse<T>(path);
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _offlineResponse<T>(path);
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _offlineResponse<T>(path);
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _offlineResponse<T>(path);
  }

  Future<Response<T>> _offlineResponse<T>(String path) async => Response<T>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    extra: {'offline': true, 'session': _storage.token ?? ''},
  );
}
