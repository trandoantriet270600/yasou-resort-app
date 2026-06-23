import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../data/room_api.dart';
import '../data/room_dto.dart';

class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  final Color primaryColor = const Color(0xFF0D584D);
  final RoomApi _api = RoomApi();

  int _page = 1;
  final int _limit = 4;
  int _total = 0;
  bool _loading = false;
  List<RoomDto> _rooms = [];

  @override
  void initState() {
    super.initState();
    _fetchPage();
  }

  Future<void> _fetchPage() async {
    setState(() => _loading = true);
    try {
      final res = await _api.fetchRooms(page: _page, limit: _limit);
      setState(() {
        _rooms = res.items;
        _total = res.total;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  int get totalPages => (_total / _limit).ceil();

  void _goTo(int page) {
    if (page < 1 || page > totalPages) return;
    setState(() => _page = page);
    _fetchPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rooms'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: _loading && _rooms.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 3 / 4,
                          ),
                      itemCount: _rooms.length,
                      itemBuilder: (context, index) {
                        final r = _rooms[index];
                        final imageUrl = r.media.isNotEmpty
                            ? _api.mediaUrl(r.media.first.path)
                            : null;

                        return InkWell(
                          onTap: () => context.pushNamed(
                            RoutePaths.roomDetailName,
                            pathParameters: {'id': r.id.toString()},
                            extra: r,
                          ),
                          child: Card(
                            clipBehavior: Clip.hardEdge,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: imageUrl != null
                                      ? Image.network(
                                          imageUrl,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(Icons.image),
                                        )
                                      : Container(
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: Icon(Icons.image),
                                          ),
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.roomNumber,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0D584D),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(r.type.name),
                                      const SizedBox(height: 6),
                                      Text(
                                        '\$${r.price}',
                                        style: const TextStyle(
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
                      },
                    ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _page > 1 && !_loading
                      ? () => _goTo(_page - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                  color: primaryColor,
                  disabledColor: Colors.grey,
                ),
                Text(
                  'Page $_page of $totalPages',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _page < totalPages && !_loading
                      ? () => _goTo(_page + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  color: primaryColor,
                  disabledColor: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
