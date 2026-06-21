import 'package:dio/dio.dart';
import 'package:resort_app/core/network/api_exception.dart';

class ApiInterceptor extends Interceptor {
  String? token;

  // dùng để inject token từ ngoài (login xong set vào)
  void setToken(String? newToken) {
    token = newToken;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // attach token nếu có
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final resp = err.response;
    String message = "Unknown error occurred";

    try {
      if (resp?.data is Map && resp?.data != null) {
        final m = resp?.data["message"];
        if (m != null && m is String && m.isNotEmpty) {
          message = m;
        }
      }
    } catch (_) {}

    message = resp?.statusMessage ?? err.message ?? message;

    throw ApiException(message: message, statusCode: resp?.statusCode);
  }
}
