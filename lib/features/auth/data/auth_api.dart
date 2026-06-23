import '../../../core/network/api_client.dart';
import 'auth_dto.dart';

class AuthApi {
  Future<LoginResponseDto> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/sign-in',
        data: {'email': email, 'password': password},
      );
      return LoginResponseDto.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    final response = await ApiClient.dio.post('/auth/sign-out');
  }
}
