import 'contract_info_dto.dart';
import '../../services/data/service_dto.dart';

class BookingServiceDto {
  final int id;
  final int bookingId;
  final int serviceId;
  final String price;
  final int quantity;
  final String status;
  final String reasonForRejection;
  final String startDate;
  final String endDate;
  final int isBookedViaCombo;
  final String createdAt;
  final ServiceDto? service;

  BookingServiceDto({
    required this.id,
    required this.bookingId,
    required this.serviceId,
    required this.price,
    required this.quantity,
    required this.status,
    required this.reasonForRejection,
    required this.startDate,
    required this.endDate,
    required this.isBookedViaCombo,
    required this.createdAt,
    required this.service,
  });

  factory BookingServiceDto.fromJson(Map<String, dynamic> json) {
    final serviceJson = json['service'];
    return BookingServiceDto(
      id: _asInt(json['id']),
      bookingId: _asInt(json['bookingId'] ?? json['booking_id']),
      serviceId: _asInt(json['serviceId'] ?? json['service_id']),
      price: _firstText(json, ['price', 'servicePrice']),
      quantity: _asInt(json['quantity']),
      status: _firstText(json, ['status']),
      reasonForRejection: _firstText(json, [
        'reasonForRejection',
        'reason_for_rejection',
        'reason',
      ]),
      startDate: _firstText(json, ['startDate', 'start_date']),
      endDate: _firstText(json, ['endDate', 'end_date']),
      isBookedViaCombo: _asInt(
        json['isBookedViaCombo'] ?? json['is_booked_via_combo'],
      ),
      createdAt: _firstText(json, ['createdAt', 'created_at']),
      service: serviceJson is Map<String, dynamic>
          ? ServiceDto.fromJson(serviceJson)
          : null,
    );
  }
}

class ContractDto {
  final int id;
  final int userId;
  final String code;
  final String status;
  final String paymentStatus;
  final String roomNumber;
  final String roomType;
  final String customerName;
  final String customerEmail;
  final String checkInDate;
  final String checkOutDate;
  final String createdAt;
  final String totalAmount;
  final int guests;
  final ContractInfoDto? contract;
  final List<BookingServiceDto> bookingServices;

  ContractDto({
    required this.id,
    required this.userId,
    required this.code,
    required this.status,
    required this.paymentStatus,
    required this.roomNumber,
    required this.roomType,
    required this.customerName,
    required this.customerEmail,
    required this.checkInDate,
    required this.checkOutDate,
    required this.createdAt,
    required this.totalAmount,
    required this.guests,
    required this.contract,
    required this.bookingServices,
  });

  factory ContractDto.fromJson(Map<String, dynamic> json) {
    final room = _firstMap(json, ['room', 'Room']);
    final roomType = _firstMap(room, ['type', 'roomType']);
    final customer = _firstMap(json, ['user', 'customer', 'guest']);

    return ContractDto(
      id: _asInt(json['id']),
      userId: _asInt(
        json['userId'] ??
            json['user_id'] ??
            json['customerId'] ??
            json['customer_id'] ??
            json['guestId'] ??
            json['guest_id'] ??
            json['accountId'] ??
            json['memberId'] ??
            json['bookedById'] ??
            customer['id'],
      ),
      code: _firstText(json, ['code', 'bookingCode', 'contractCode']),
      status: _firstText(json, ['status', 'bookingStatus']),
      paymentStatus: _firstText(json, ['paymentStatus', 'payment_status']),
      roomNumber: _firstText(room, ['roomNumber', 'number', 'name']),
      roomType: _firstText(roomType, ['name', 'typeName']),
      customerName: _firstText(customer, ['name', 'fullName', 'email']),
      customerEmail: _firstText(customer, ['email']),
      checkInDate: _firstText(json, [
        'checkInDate',
        'checkIn',
        'startDate',
        'arrivalDate',
      ]),
      checkOutDate: _firstText(json, [
        'checkOutDate',
        'checkOut',
        'endDate',
        'departureDate',
      ]),
      createdAt: _firstText(json, ['createdAt', 'bookingDate']),
      totalAmount: _firstText(json, [
        'totalAmount',
        'totalPrice',
        'total',
        'amount',
        'price',
      ]),
      guests: _asInt(
        json['guests'] ?? json['totalGuest'] ?? json['numberOfGuests'],
      ),
      contract: json['contract'] != null
          ? ContractInfoDto.fromJson(json['contract'])
          : null,
      bookingServices: _parseBookingServices(json),
    );
  }
}

List<BookingServiceDto> _parseBookingServices(Map<String, dynamic> json) {
  final raw =
      json['bookingServices'] ?? json['booking_services'] ?? json['services'];
  if (raw is List) {
    return raw
        .whereType<Map<String, dynamic>>()
        .map(BookingServiceDto.fromJson)
        .toList();
  }
  return [];
}

class ContractsPageDto {
  final List<ContractDto> items;
  final int total;

  ContractsPageDto({required this.items, required this.total});
}

Map<String, dynamic> _firstMap(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    final value = source[key];
    if (value is Map<String, dynamic>) {
      return value;
    }
  }

  return const {};
}

String _firstText(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    final value = source[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return _cleanText(value);
    }
  }

  return '';
}

String _cleanText(dynamic value) {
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
      .trim();
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
