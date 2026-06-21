import '../../../core/network/api_client.dart';
import 'profile_dto.dart';

class ProfileApi {
  Future<UserProfileDto> getProfile() async {
    final response = await ApiClient.dio.get('/user/get-profile');

    return UserProfileDto.fromJson(response.data['data']);
  }
}
