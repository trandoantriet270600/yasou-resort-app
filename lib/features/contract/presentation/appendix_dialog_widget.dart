// import 'package:flutter/material.dart';

// import '../data/contract_dto.dart';

// // A small reusable widget to display booking services inside a dialog.
// // It's placed in its own file for clarity but kept simple.
// class AppendixDialog extends StatelessWidget {
//   final List<BookingServiceDto>? bookingServices;

//   const AppendixDialog({super.key, this.bookingServices});

//   @override
//   Widget build(BuildContext context) {
//     final services = bookingServices ?? [];

//     return AlertDialog(
//       title: const Text('Appendix'),
//       content: SizedBox(
//         width: double.maxFinite,
//         child: services.isEmpty
//             ? const Text('No services for this booking.')
//             : ListView.separated(
//                 shrinkWrap: true,
//                 itemCount: services.length,
//                 separatorBuilder: (context, index) => const Divider(),
//                 itemBuilder: (context, index) {
//                   final s = services[index];
//                   final serviceName = s.service?.name ?? 'Unknown service';
//                   final normalized = s.status.trim();
//                   final reason = s.reasonForRejection
//                       .replaceAll(RegExp(r'<[^>]*>'), '')
//                       .trim();

//                   return ListTile(
//                     title: Text(serviceName),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 6),
//                         Text(
//                           'Status: ${normalized.isEmpty ? 'Unknown' : normalized}',
//                         ),
//                         if (normalized.toLowerCase() == 'rejected' &&
//                             reason.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 6.0),
//                             child: Text(
//                               'Reason: $reason',
//                               style: const TextStyle(color: Colors.red),
//                             ),
//                           ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: const Text('Close'),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

import '../data/contract_dto.dart';

// Hộp thoại hiển thị danh sách dịch vụ đính kèm cao cấp cho Yasuo Resort
class AppendixDialog extends StatelessWidget {
  final List<BookingServiceDto>? bookingServices;

  const AppendixDialog({super.key, this.bookingServices});

  // Bảng màu thương hiệu Resort định danh nội bộ
  static const Color _primaryColor = Color(0xFF0D584D);
  static const Color _secondaryColor = Color(0xFF30DEC4);

  @override
  Widget build(BuildContext context) {
    final services = bookingServices ?? [];

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.layers_outlined,
              color: _primaryColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Service Appendix',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _primaryColor,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: services.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.room_service_outlined,
                      size: 48,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No auxiliary services for this booking.',
                      style: TextStyle(color: Colors.grey[500], fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : Container(
                margin: const EdgeInsets.only(top: 8),
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.of(context).size.height *
                      0.5, // Giới hạn chiều cao tránh tràn màn hình
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: services.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final s = services[index];
                    final serviceName = s.service?.name ?? 'Unknown service';
                    final normalized = s.status.trim();
                    final reason = s.reasonForRejection
                        .replaceAll(RegExp(r'<[^>]*>'), '')
                        .trim();

                    // Lấy cấu hình màu sắc tương ứng theo trạng thái dịch vụ
                    final statusConfig = _getStatusConfig(normalized);

                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.04),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tên dịch vụ
                              Expanded(
                                child: Text(
                                  serviceName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Badge Trạng thái đồng bộ sắc màu riêng biệt
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusConfig['bgColor'] as Color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  normalized.isEmpty
                                      ? 'UNKNOWN'
                                      : normalized.toUpperCase(),
                                  style: TextStyle(
                                    color: statusConfig['textColor'] as Color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Lý do từ chối (Chỉ hiển thị khi trạng thái là rejected)
                          if (normalized.toLowerCase() == 'rejected' &&
                              reason.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Divider(
                                height: 1,
                                color: Color(0xFFEAEAEA),
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Reason: $reason',
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: _primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Close',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }

  // Hàm helper phân bổ màu sắc chuyên biệt cho từng loại trạng thái dịch vụ
  Map<String, Color> _getStatusConfig(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
      case 'active':
        return {
          'bgColor': const Color(0xFFE6F7F4), // Xanh mint nhạt thanh lịch
          'textColor': _primaryColor,
        };
      case 'rejected':
      case 'cancelled':
        return {
          'bgColor': const Color(0xFFFEE2E2), // Đỏ hồng nhạt chỉ báo lỗi
          'textColor': Colors.redAccent,
        };
      case 'pending':
      case 'waiting':
        return {
          'bgColor': const Color(0xFFFEF3C7), // Vàng hổ phách nhạt chờ duyệt
          'textColor': const Color(0xFFD97706),
        };
      default:
        return {'bgColor': const Color(0xFFF3F4F6), 'textColor': Colors.grey};
    }
  }
}
