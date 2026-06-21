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

class RoomMediaDto {
  final int id;
  final String path;

  RoomMediaDto({required this.id, required this.path});

  factory RoomMediaDto.fromJson(Map<String, dynamic> json) {
    return RoomMediaDto(id: json['id'], path: json['path']);
  }
}

class RoomTypeDto {
  final int id;
  final String name;
  final String minPrice;
  final String maxPrice;
  final String description;

  RoomTypeDto({
    required this.id,
    required this.name,
    required this.minPrice,
    required this.maxPrice,
    required this.description,
  });

  factory RoomTypeDto.fromJson(Map<String, dynamic> json) {
    return RoomTypeDto(
      id: json['id'],
      name: json['name'],
      minPrice: json['minPrice'],
      maxPrice: json['maxPrice'],
      description: _plainTextFromHtml(json['description']),
    );
  }
}

class RoomDto {
  final int id;
  final String roomNumber;
  final int maxPeople;
  final int typeId;
  final String description;
  final String status;
  final String price;
  final List<RoomMediaDto> media;
  final RoomTypeDto type;

  RoomDto({
    required this.id,
    required this.roomNumber,
    required this.maxPeople,
    required this.typeId,
    required this.description,
    required this.status,
    required this.price,
    required this.media,
    required this.type,
  });

  factory RoomDto.fromJson(Map<String, dynamic> json) {
    final mediaJson = (json['media'] as List?) ?? [];
    return RoomDto(
      id: json['id'],
      roomNumber: json['roomNumber'],
      maxPeople: json['maxPeople'],
      typeId: json['typeId'],
      description: _plainTextFromHtml(json['description']),
      status: json['status'] ?? '',
      price: json['price'] ?? '',
      media: mediaJson
          .map((e) => RoomMediaDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      type: RoomTypeDto.fromJson(json['type'] as Map<String, dynamic>),
    );
  }
}

class RoomsPageDto {
  final List<RoomDto> items;
  final int total;

  RoomsPageDto({required this.items, required this.total});
}
