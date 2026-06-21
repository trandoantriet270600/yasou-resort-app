import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/contract_api.dart';
import '../data/contract_dto.dart';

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
            Align(
              alignment: Alignment.centerRight,
              child: _ReceiptButton(bookingId: contract.id),
            ),
          ],
        ),
      ),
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
