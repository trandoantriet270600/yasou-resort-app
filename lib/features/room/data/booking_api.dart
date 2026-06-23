import '../../../core/network/api_client.dart';
import 'package:flutter/foundation.dart';

class BookingApi {
  Future<dynamic> createBooking({
    required int roomId,
    required String startDate,
    required String endDate,
    required int capacity,
  }) async {
    final response = await ApiClient.dio.post(
      '/booking',
      data: {
        'roomId': roomId,
        'startDate': startDate,
        'endDate': endDate,
        'capacity': capacity,
      },
    );

    return response.data;
  }

  Future<List<dynamic>> getBookings() async {
    final response = await ApiClient.dio.get(
      '/booking',
      queryParameters: {
        'page': 1,
        'limit': 999, // lấy tất cả (hoặc backend "max")
      },
    );

    return response.data['data'];
  }

  Future<dynamic> cancelBooking({required int bookingId}) async {
    final response = await ApiClient.dio.put(
      '/booking/$bookingId/cancel-room-booking',
    );

    return response.data;
  }

  Future<dynamic> payDeposit({required int bookingId}) async {
    try {
      final response = await ApiClient.dio.post(
        '/payment/pay',
        data: {
          'bookingId': bookingId,
          'paymentStage': 'deposit_payment',
          'bankCode': 'VNBANK',
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  
}
