import 'package:dio/dio.dart';
import 'api_config.dart';
import 'api_interceptor.dart';

class ApiClient {
  static final ApiInterceptor _interceptor = ApiInterceptor();

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConfig.connectTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConfig.receiveTimeout),
      headers: {"Content-Type": "application/json"},
    ),
  )..interceptors.add(_interceptor);

  // expose interceptor để set token từ login
  static void setToken(String token) {
    _interceptor.setToken(token);
  }

  static void clearToken() {
    _interceptor.setToken(null);
  }
}
