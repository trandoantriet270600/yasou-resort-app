import 'package:flutter/material.dart';

import '../data/room_api.dart';
import '../data/room_dto.dart';
import 'room_booking.dart';

class RoomDetailPage extends StatefulWidget {
  final RoomDto room;

  const RoomDetailPage({super.key, required this.room});

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  final RoomApi _api = RoomApi();
  int _imageIndex = 0;

  List<String> get _imageUrls {
    return widget.room.media.map((media) => _api.mediaUrl(media.path)).toList();
  }

  void _bookRoom() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RoomBooking(imageUrls: _imageUrls, room: widget.room),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final imageUrls = _imageUrls;

    return Scaffold(
      appBar: AppBar(title: Text('Room ${room.roomNumber}')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildGallery(imageUrls)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                              room.type.name,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Room ${room.roomNumber}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                      _StatusChip(status: room.status),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _InfoPill(
                        icon: Icons.people,
                        label: '${room.maxPeople} guests',
                      ),
                      const SizedBox(width: 10),
                      _InfoPill(icon: Icons.king_bed, label: room.type.name),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    room.description.isEmpty
                        ? 'No description available for this room.'
                        : room.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _PricePanel(room: room),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _bookRoom,
            child: const Text('Book this room'),
          ),
        ),
      ),
    );
  }

  Widget _buildGallery(List<String> imageUrls) {
    if (imageUrls.isEmpty) {
      return Container(
        height: 280,
        color: Colors.grey[200],
        child: const Center(child: Icon(Icons.image, size: 64)),
      );
    }

    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: imageUrls.length,
            onPageChanged: (index) => setState(() => _imageIndex = index),
            itemBuilder: (context, index) {
              return Image.network(
                imageUrls[index],
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 64),
                  ),
                ),
              );
            },
          ),
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(imageUrls.length, (index) {
                final selected = _imageIndex == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: selected ? 18 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.white70,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.blue),
          const SizedBox(width: 6),
          Text(label),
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
    final normalized = status.trim().isEmpty ? 'Unknown' : status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        normalized,
        style: const TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PricePanel extends StatelessWidget {
  final RoomDto room;

  const _PricePanel({required this.room});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.payments, color: Colors.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Price per night'),
                  const SizedBox(height: 4),
                  Text(
                    '\$${room.price}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
