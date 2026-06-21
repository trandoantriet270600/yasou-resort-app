import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../myself/data/profile_api.dart';
import 'contract_dto.dart';

class ContractApi {
  final ProfileApi _profileApi = ProfileApi();

  Future<ContractsPageDto> fetchMyContracts({
    int page = 1,
    int limit = 50,
  }) async {
    final profile = await _profileApi.getProfile();
    final contractsPage = await fetchContracts(page: page, limit: limit);
    final profileEmail = profile.email.trim().toLowerCase();
    final items = contractsPage.items.where((contract) {
      if (contract.userId == profile.id) {
        return true;
      }

      final contractEmail = contract.customerEmail.trim().toLowerCase();
      return contractEmail.isNotEmpty && contractEmail == profileEmail;
    }).toList();

    return ContractsPageDto(items: items, total: items.length);
  }

  Future<ContractsPageDto> fetchContracts({
    int page = 1,
    int limit = 50,
  }) async {
    final response = await ApiClient.dio.get(
      '/booking',
      queryParameters: {'page': page, 'limit': limit},
    );

    final data = response.data['data'];
    final itemsJson = _extractItems(data);
    final total = _extractTotal(data, itemsJson.length);

    final items = itemsJson
        .whereType<Map<String, dynamic>>()
        .map(ContractDto.fromJson)
        .toList();

    return ContractsPageDto(items: items, total: total);
  }

  Future<List<String>> fetchReceiptUrls({required int bookingId}) async {
    final response = await ApiClient.dio.get(
      '/payment/receipts',
      queryParameters: {'bookingId': bookingId},
    );

    final data = response.data['data'];
    if (data is! List) {
      return [];
    }

    return data
        .whereType<String>()
        .map(_normalizeReceiptUrl)
        .where((url) => url.isNotEmpty)
        .toList();
  }

  String _normalizeReceiptUrl(String rawUrl) {
    var url = rawUrl.trim().replaceAll('\\', '/');
    if (url.isEmpty) {
      return '';
    }

    url = url.replaceFirst(RegExp(r'^\.+/'), '');
    url = url.replaceFirstMapped(
      RegExp(r'^(https?):/([^/])', caseSensitive: false),
      (match) => '${match.group(1)}://${match.group(2)}',
    );

    final base = ApiConfig.baseImageUrl.replaceAll(RegExp(r'/$'), '');
    url = url.replaceFirst(
      RegExp(
        r'^http://(localhost|127\.0\.0\.1):8080/api/v1',
        caseSensitive: false,
      ),
      base,
    );

    if (url.startsWith('/')) {
      return '$base$url';
    }

    if (!url.startsWith(RegExp(r'https?://', caseSensitive: false))) {
      return '$base/$url';
    }

    return url;
  }

  List _extractItems(dynamic data) {
    if (data is List && data.isNotEmpty && data.first is List) {
      return data.first as List;
    }

    if (data is List) {
      return data;
    }

    if (data is Map<String, dynamic>) {
      for (final key in ['items', 'rows', 'bookings', 'data', 'results']) {
        final value = data[key];
        if (value is List) {
          return value;
        }
      }
    }

    return [];
  }

  int _extractTotal(dynamic data, int fallback) {
    if (data is List && data.length > 1) {
      final total = data[1];
      if (total is int) return total;
      if (total is num) return total.toInt();
      return int.tryParse(total?.toString() ?? '') ?? fallback;
    }

    if (data is Map<String, dynamic>) {
      for (final key in ['total', 'count', 'totalItems']) {
        final value = data[key];
        if (value is int) return value;
        if (value is num) return value.toInt();
        final parsed = int.tryParse(value?.toString() ?? '');
        if (parsed != null) return parsed;
      }
    }

    return fallback;
  }
}
