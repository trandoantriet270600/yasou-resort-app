import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import 'service_dto.dart'; // Đảm bảo đường dẫn này đúng với cấu trúc thư mục của bạn

class ServiceApi {
  /// Lấy danh sách dịch vụ phân trang (Mặc định limit là 20 theo yêu cầu của bạn)
  Future<ServicesPageDto> fetchServices({int page = 1, int limit = 20}) async {
    final response = await ApiClient.dio.get(
      '/service',
      queryParameters: {'page': page, 'limit': limit},
    );

    // API trả về cấu trúc dữ liệu: [ [services], total ]
    final data = response.data['data'];

    final List itemsJson = (data is List && data.isNotEmpty)
        ? data[0] as List
        : [];

    final total = (data is List && data.length > 1)
        ? data[1] as int
        : itemsJson.length;

    // Sử dụng hàm ServiceDto.fromJson để parse từng phần tử
    final items = itemsJson
        .map((e) => ServiceDto.fromJson(e as Map<String, dynamic>))
        .toList();

    return ServicesPageDto(items: items, total: total);
  }

  /// Hàm xử lý chuẩn hóa URL hình ảnh (nếu các dịch vụ có đi kèm hình ảnh từ backend)
  String mediaUrl(String path) {
    final base = ApiConfig.baseImageUrl.replaceAll(RegExp(r'/$'), '');
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('/')) {
      return '$base$normalized';
    }
    return '$base/$normalized';
  }

  Future<void> submitServices({
    required int bookingId,
    required List<Map<String, dynamic>> services,
  }) async {
    await ApiClient.dio.post(
      '/booking/service',
      data: {"bookingId": bookingId, "services": services},
    );
  }
}

/// DTO bọc kết quả phân trang dành riêng cho Service (Tương tự như RoomsPageDto)
class ServicesPageDto {
  final List<ServiceDto> items;
  final int total;

  ServicesPageDto({required this.items, required this.total});
}
