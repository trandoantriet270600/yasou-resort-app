import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:signature/signature.dart';
import 'package:url_launcher/url_launcher.dart';
import 'appendix_dialog_widget.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../data/contract_api.dart';
import '../data/contract_dto.dart';
import '../../room/data/booking_api.dart';

const List<String> _contractStatuses = [
  'pending',
  'confirmed',
  'rejected',
  'cancelled',
];

class ContractPage extends StatefulWidget {
  const ContractPage({super.key});

  @override
  State<ContractPage> createState() => _ContractPageState();
}

class _ContractPageState extends State<ContractPage> {
  final ContractApi _api = ContractApi();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  bool _isSigningContract = false;
  late Future<ContractsPageDto> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchMyContracts();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _api.fetchMyContracts();
    });

    await _future;
  }

  Future<void> _showSignDialog(ContractDto contract) async {
    _signatureController.clear();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ký hợp đồng', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              Container(
                height: 280,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: Signature(
                  controller: _signatureController,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      _signatureController.clear();
                    },
                    child: const Text('Xóa'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _isSigningContract
                        ? null
                        : () => _handleSaveSignature(sheetContext, contract.id),
                    child: _isSigningContract
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Lưu'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSaveSignature(
    BuildContext sheetContext,
    int bookingId,
  ) async {
    if (_signatureController.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng ký vào hợp đồng')));
      return;
    }

    setState(() {
      _isSigningContract = true;
    });

    try {
      final Uint8List? pngBytes = await _signatureController.toPngBytes();
      if (pngBytes == null) {
        throw Exception('Không lấy được ảnh chữ ký.');
      }

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          pngBytes,
          filename: 'signature.png',
          contentType: MediaType('image', 'png'),
        ),
      });

      final uploadResponse = await ApiClient.dio.post(
        '/upload',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      final signaturePath =
          uploadResponse.data['path'].replaceAll('\\', '/') as String?;
      debugPrint('Uploaded signature path: $signaturePath');
      if (signaturePath == null || signaturePath.isEmpty) {
        throw Exception('Upload chữ ký thất bại.');
      }

      await ApiClient.dio.put(
        '/booking/$bookingId/sign-contract',
        data: {'signatureUrl': signaturePath},
      );

      if (!mounted) return;
      Navigator.of(sheetContext).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ký hợp đồng thành công')));
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi ký hợp đồng: ${error.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSigningContract = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _contractStatuses.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Contracts'),
          bottom: TabBar(
            isScrollable: true,
            tabs: _contractStatuses
                .map((status) => Tab(text: _statusLabel(status)))
                .toList(),
          ),
        ),
        body: FutureBuilder<ContractsPageDto>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ContractError(
                message: snapshot.error.toString(),
                onRetry: _refresh,
              );
            }

            final contracts = snapshot.data?.items ?? [];

            return TabBarView(
              children: _contractStatuses.map((status) {
                return _ContractsStatusTab(
                  contracts: contracts,
                  status: status,
                  onRefresh: _refresh,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

class _ContractsStatusTab extends StatelessWidget {
  final List<ContractDto> contracts;
  final String status;
  final Future<void> Function() onRefresh;

  const _ContractsStatusTab({
    required this.contracts,
    required this.status,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final filteredContracts = contracts
        .where((contract) => _normalizeStatus(contract.status) == status)
        .toList();

    if (filteredContracts.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 120),
            _EmptyContracts(status: status),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: filteredContracts.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _ContractSummary(
              visibleCount: filteredContracts.length,
              status: status,
            );
          }

          return _ContractCard(contract: filteredContracts[index - 1]);
        },
      ),
    );
  }
}

class _ContractSummary extends StatelessWidget {
  final int visibleCount;
  final String status;

  const _ContractSummary({required this.visibleCount, required this.status});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.description, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your contracts',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$visibleCount ${_statusLabel(status).toLowerCase()} booking${visibleCount == 1 ? '' : 's'}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractCard extends StatelessWidget {
  final ContractDto contract;

  const _ContractCard({required this.contract});

  bool get _isContractEnded {
    try {
      final endDate = DateTime.parse(contract.checkOutDate);
      final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);
      final todayOnly = DateTime.now();
      final today = DateTime(todayOnly.year, todayOnly.month, todayOnly.day);
      return endDateOnly.isBefore(today);
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = contract.roomNumber.isEmpty
        ? 'Booking #${contract.id}'
        : 'Room ${contract.roomNumber}';
    final subtitle = contract.roomType.isEmpty
        ? 'Room booking'
        : contract.roomType;

    return Card(
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle),
                    ],
                  ),
                ),
                _StatusChip(status: contract.status),
              ],
            ),
            // Contract Ended Message
            if (_isContractEnded &&
                _normalizeStatus(contract.status) == 'confirmed')
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'Contract ended. Hope to see you in the future',
                    style: TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            _InfoRow(
              icon: Icons.confirmation_number,
              label: 'Contract',
              value: contract.code.isEmpty
                  ? '#${contract.id}'
                  : '${contract.code} (#${contract.id})',
            ),
            _InfoRow(
              icon: Icons.calendar_today,
              label: 'Stay',
              value: _dateRange(contract.checkInDate, contract.checkOutDate),
            ),
            _InfoRow(
              icon: Icons.payments,
              label: 'Total',
              value: _money(contract.totalAmount),
            ),
            if (contract.paymentStatus.isNotEmpty)
              _InfoRow(
                icon: Icons.credit_card,
                label: 'Payment',
                value: contract.paymentStatus,
              ),
            if (contract.customerName.isNotEmpty)
              _InfoRow(
                icon: Icons.person,
                label: 'Guest',
                value: contract.customerName,
              ),
            if (contract.guests > 0)
              _InfoRow(
                icon: Icons.group,
                label: 'Guests',
                value: contract.guests.toString(),
              ),
            if (contract.createdAt.isNotEmpty)
              _InfoRow(
                icon: Icons.schedule,
                label: 'Created',
                value: _date(contract.createdAt),
              ),
            const SizedBox(height: 14),
            _ContractActions(contract: contract),
          ],
        ),
      ),
    );
  }
}

//widget action
class _ContractActions extends StatelessWidget {
  final ContractDto contract;

  const _ContractActions({required this.contract});

  @override
  Widget build(BuildContext context) {
    final isPending = _normalizeStatus(contract.status) == 'pending';

    final isConfirmed = _normalizeStatus(contract.status) == 'confirmed';

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // View Contract
        if ((contract.contract?.contractUrl ?? '').isNotEmpty)
          OutlinedButton.icon(
            onPressed: () async {
              final url =
                  '${ApiConfig.baseImageUrl}/${contract.contract!.contractUrl}';

              await launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              );
            },
            icon: const Icon(Icons.description),
            label: const Text('Contract'),
          ),

        // Sign Contract
        if (isPending && (contract.contract?.contractUrl ?? '').isNotEmpty)
          ElevatedButton.icon(
            onPressed: () {
              final pageState = context
                  .findAncestorStateOfType<_ContractPageState>();
              if (pageState != null) {
                pageState._showSignDialog(contract);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cannot open sign dialog')),
                );
              }
            },
            icon: const Icon(Icons.draw),
            label: const Text('Sign'),
          ),

        // Deposit Payment
        if (isPending && (contract.contract?.contractUrl ?? '').isNotEmpty)
          ElevatedButton.icon(
            onPressed: () async {
              try {
                final res = await BookingApi().payDeposit(
                  bookingId: contract.id,
                );
                final paymentUrl = res['data']; // giống web response.data.data
                debugPrint('PAYMENT URL: $paymentUrl');
                if (paymentUrl != null) {
                  await launchUrl(
                    Uri.parse(paymentUrl),
                    mode: LaunchMode.externalApplication,
                  );
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Redirecting to payment page...'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Payment error: $e')));
              }
            },
            icon: const Icon(Icons.payments),
            label: const Text('Deposit'),
          ),
        // Receipt
        if (isConfirmed) _ReceiptButton(bookingId: contract.id),

        // Invoice
        if (isConfirmed) _InvoiceButton(bookingId: contract.id),

        // Appendix
        if (isConfirmed)
          ElevatedButton.icon(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) =>
                    AppendixDialog(bookingServices: contract.bookingServices),
              );
            },
            icon: const Icon(Icons.article),
            label: const Text('Appendix'),
          ),

        // Cancel Booking
        if (isPending)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final scaffold = ScaffoldMessenger.of(context);
              final state = context
                  .findAncestorStateOfType<_ContractPageState>();

              try {
                await BookingApi().cancelBooking(bookingId: contract.id);
                scaffold.showSnackBar(
                  const SnackBar(
                    content: Text('Booking cancelled successfully'),
                  ),
                );
                await state?._refresh();
              } catch (e) {
                scaffold.showSnackBar(
                  SnackBar(content: Text('Cancel failed: ${e.toString()}')),
                );
              }
            },
            icon: const Icon(Icons.cancel),
            label: const Text('Cancel'),
          ),
      ],
    );
  }
}

//nút hiển thị contract, invoice, receipt. Khi nhấn sẽ mở url tương ứng trong trình duyệt
class _ContractButton extends StatefulWidget {
  final String? url;

  const _ContractButton({required this.url});

  @override
  State<_ContractButton> createState() => _ContractButtonState();
}

class _ContractButtonState extends State<_ContractButton> {
  Future<void> _openContract() async {
    final url = widget.url;

    if (url == null || url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No contract URL available')),
      );
      return;
    }

    try {
      final fullUrl = '${ApiConfig.baseImageUrl}/${url.replaceAll('\\', '/')}';
      final uri = Uri.parse(fullUrl);
      debugPrint('Opening contract URL: $uri');

      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open contract')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('không tìm thấy đường dẫn hợp đồng')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _openContract,
      icon: const Icon(Icons.description),
      label: const Text('Contract'),
    );
  }
}

class _InvoiceButton extends StatefulWidget {
  final int bookingId;

  const _InvoiceButton({required this.bookingId});

  @override
  State<_InvoiceButton> createState() => _InvoiceButtonState();
}

class _InvoiceButtonState extends State<_InvoiceButton> {
  final ContractApi _api = ContractApi();
  bool _loading = false;

  Future<void> _openInvoice() async {
    setState(() {
      _loading = true;
    });

    try {
      final urls = await _api.fetchInvoiceUrls(bookingId: widget.bookingId);

      if (!mounted) return;

      if (urls.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No invoice found for this booking')),
        );
        return;
      }

      final uri = Uri.parse(urls.first);

      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!mounted) return;

      if (!opened) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not open invoice')));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _loading ? null : _openInvoice,
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.receipt),
      label: const Text('Invoice'),
    );
  }
}

class _ReceiptButton extends StatefulWidget {
  final int bookingId;

  const _ReceiptButton({required this.bookingId});

  @override
  State<_ReceiptButton> createState() => _ReceiptButtonState();
}

class _ReceiptButtonState extends State<_ReceiptButton> {
  final ContractApi _api = ContractApi();
  bool _loading = false;

  Future<void> _openReceipt() async {
    setState(() {
      _loading = true;
    });

    try {
      final urls = await _api.fetchReceiptUrls(bookingId: widget.bookingId);
      if (!mounted) return;

      if (urls.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No receipt found for this booking')),
        );
        return;
      }

      final uri = Uri.parse(urls.first);
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;

      if (!opened) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not open receipt')));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _loading ? null : _openReceipt,
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.receipt_long),
      label: const Text('Receipt'),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[700]),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? 'N/A' : value)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().isEmpty ? 'Unknown' : status.trim();
    final color = switch (normalized.toLowerCase()) {
      'active' || 'confirmed' || 'paid' || 'success' => Colors.green,
      'pending' || 'processing' => Colors.orange,
      'rejected' || 'cancelled' || 'canceled' || 'failed' => Colors.red,
      _ => Colors.blueGrey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        normalized,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _EmptyContracts extends StatelessWidget {
  final String status;

  const _EmptyContracts({required this.status});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.description_outlined, size: 56, color: Colors.grey[500]),
            const SizedBox(height: 12),
            Text(
              'No ${_statusLabel(status).toLowerCase()} contracts',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Your ${_statusLabel(status).toLowerCase()} booking contracts will appear here.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractError extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ContractError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              'Could not load contracts',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

String _dateRange(String start, String end) {
  final startText = _date(start);
  final endText = _date(end);

  if (startText.isEmpty && endText.isEmpty) return '';
  if (startText.isEmpty) return endText;
  if (endText.isEmpty) return startText;
  return '$startText - $endText';
}

String _date(String value) {
  if (value.trim().isEmpty) return '';

  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;

  final local = parsed.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

String _money(String value) {
  if (value.trim().isEmpty) return '';
  final number = double.tryParse(value);
  if (number == null) return value;

  return '\$${number.toStringAsFixed(2)}';
}

String _normalizeStatus(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized == 'canceled') return 'cancelled';
  return normalized;
}

String _statusLabel(String status) {
  final normalized = _normalizeStatus(status);
  if (normalized.isEmpty) return 'Unknown';
  return normalized[0].toUpperCase() + normalized.substring(1);
}
