import 'dart:convert';

/// Hàm private hỗ trợ loại bỏ các thẻ HTML và chuyển đổi các ký tự đặc biệt thành Plain Text
String _plainTextFromHtml(dynamic value) {
  if (value == null) return '';

  return value
      .toString()
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&mdash;', '-')
      .replaceAll('&ndash;', '-')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n\s+'), '\n')
      .trim();
}

class ServiceDto {
  final int id;
  final String name;
  final String status;
  final double price;
  final String description;

  ServiceDto({
    required this.id,
    required this.name,
    required this.status,
    required this.price,
    required this.description,
  });

  /// Factory chuyển đổi từ Map JSON đơn lẻ sang ServiceDto
  factory ServiceDto.fromJson(Map<String, dynamic> json) {
    // Xử lý an toàn cho trường price: Đề phòng backend trả về dạng String "60.00" hoặc số thực/số nguyên
    double parsedPrice = 0.0;
    if (json['price'] != null) {
      parsedPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }

    return ServiceDto(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? 'inactive',
      price: parsedPrice,
      description: _plainTextFromHtml(json['description']),
    );
  }

  /// Hàm hỗ trợ chuyển ngược DTO thành Map để gửi lên API nếu cần
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'price': price.toStringAsFixed(
        2,
      ), // Giữ định dạng chuỗi 2 chữ số thập phân giống backend
      'description': description,
    };
  }

  /// Hàm tĩnh (Static Method) xử lý bóc tách cấu trúc mảng lồng đặc biệt từ API của bạn
  /// Nhận vào toàn bộ `response.data` (hoặc chuỗi JSON thô) và trả về danh sách ServiceDto
  static List<ServiceDto> fromJsonList(dynamic apiResponse) {
    try {
      Map<String, dynamic> responseMap;

      // Nếu dữ liệu truyền vào đang là chuỗi String chưa decode
      if (apiResponse is String) {
        responseMap = jsonDecode(apiResponse) as Map<String, dynamic>;
      } else if (apiResponse is Map<String, dynamic>) {
        responseMap = apiResponse;
      } else {
        return [];
      }

      // Kiểm tra trạng thái thành công và sự tồn tại của mảng lồng 'data'
      if (responseMap['isSuccess'] == true && responseMap['data'] != null) {
        final List<dynamic> dataPayload = responseMap['data'] as List<dynamic>;

        if (dataPayload.isNotEmpty && dataPayload[0] is List) {
          final List<dynamic> servicesRaw = dataPayload[0] as List<dynamic>;

          return servicesRaw
              .map((item) => ServiceDto.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      print('Lỗi khi parse danh sách ServiceDto: $e');
    }
    return [];
  }
}
