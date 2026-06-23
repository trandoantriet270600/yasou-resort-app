import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_api.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthRepository {
  final AuthApi _api = AuthApi();

  Future<void> login({required String email, required String password}) async {
    final result = await _api.login(email: email, password: password);
    await TokenStorage.saveTokens(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    );

    // Set token in ApiClient for subsequent requests
    ApiClient.setToken(result.accessToken);
  }

  Future<void> initializeToken() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      return;
    }
    if (JwtDecoder.isExpired(token)) {
      await TokenStorage.clear();
      return;
    }

    ApiClient.setToken(token);
  }

  Future<void> logout() async {
    try {
      await _api.signOut();
    } catch (_) {
      // ignore network errors during sign-out
    }

    await TokenStorage.clear();
    ApiClient.clearToken();
  }
}
