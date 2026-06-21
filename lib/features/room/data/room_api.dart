import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import 'room_dto.dart';

class RoomApi {
  Future<RoomsPageDto> fetchRooms({int page = 1, int limit = 4}) async {
    final response = await ApiClient.dio.get(
      '/room',
      queryParameters: {'page': page, 'limit': limit},
    );

    // API returns data: [ [rooms], total ]
    final data = response.data['data'];
    final List itemsJson = (data is List && data.isNotEmpty)
        ? data[0] as List
        : [];
    final total = (data is List && data.length > 1)
        ? data[1] as int
        : itemsJson.length;

    final items = itemsJson
        .map((e) => RoomDto.fromJson(e as Map<String, dynamic>))
        .toList();

    return RoomsPageDto(items: items.cast<RoomDto>(), total: total);
  }

  String mediaUrl(String path) {
    // Build media full url using configured baseImageUrl.
    final base = ApiConfig.baseImageUrl.replaceAll(RegExp(r'/$'), '');
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('/')) {
      return '$base$normalized';
    }
    return '$base/$normalized';
  }
}
