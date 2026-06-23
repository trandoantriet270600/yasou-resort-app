import 'package:dio/dio.dart';
import 'package:resort_app/core/network/api_exception.dart';
import 'package:flutter/foundation.dart';

class ApiInterceptor extends Interceptor {
  String? token;

  // dùng để inject token từ ngoài (login xong set vào)
  void setToken(String? newToken) {
    token = newToken;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }

    handler.next(options);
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
      if (resp?.data is Map<String, dynamic>) {
        final data = resp!.data as Map<String, dynamic>;

        if (data['error']?['message'] != null) {
          message = data['error']['message'];
        } else if (data['message'] != null) {
          message = data['message'];
        }
      }
    } catch (_) {}

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ApiException(message: message, statusCode: resp?.statusCode),
      ),
    );
  }
}
