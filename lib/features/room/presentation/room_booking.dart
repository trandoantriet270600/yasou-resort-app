import 'package:flutter/material.dart';
import '../data/room_dto.dart';
import 'package:table_calendar/table_calendar.dart';
import "../data/booking_api.dart";

class RoomBooking extends StatefulWidget {
  final List<String> imageUrls;
  final RoomDto room;

  const RoomBooking({super.key, required this.imageUrls, required this.room});

  @override
  State<RoomBooking> createState() => _RoomBookingState();
}

class _RoomBookingState extends State<RoomBooking> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  int guests = 1;

  DateTime? checkIn;
  DateTime? checkOut;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (checkIn == null || checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select check-in & check-out")),
      );
      return;
    }

    if (checkOut!.isBefore(checkIn!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Check-out must be after check-in")),
      );
      return;
    }

    try {
      final res = await BookingApi().createBooking(
        roomId: widget.room.id,
        startDate: checkIn!.toIso8601String(),
        endDate: checkOut!.toIso8601String(),
        capacity: guests,
      );

      // 🟢 lấy data từ response
      final data = res['data'];

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Booking success! ID: ${data['id']}")),
      );

      print("Response: $res");
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
    }
  }

  Future<void> _pickDate(bool isCheckIn) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          checkIn = picked;
        } else {
          checkOut = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Select date";
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Room Booking')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🖼 IMAGE
                Image.network(widget.imageUrls.first),

                const SizedBox(height: 16),

                // 🏨 ROOM INFO
                Text(
                  "Room ${widget.room.roomNumber}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // 👥 GUESTS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Guests", style: TextStyle(fontSize: 16)),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (guests > 1) {
                              setState(() => guests--);
                            }
                          },
                          icon: const Icon(Icons.remove),
                        ),
                        Text("$guests", style: const TextStyle(fontSize: 18)),
                        IconButton(
                          onPressed: () {
                            if (guests < widget.room.maxPeople) {
                              setState(() => guests++);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Maximum ${widget.room.maxPeople} guests allowed",
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 📅 CHECK-IN
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Check-in: ${_formatDate(checkIn)}"),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(true),
                ),

                // 📅 CHECK-OUT
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Check-out: ${_formatDate(checkOut)}"),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(false),
                ),

                const SizedBox(height: 24),

                TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: DateTime.now(),
                ),

                // 🔘 BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Text("Confirm Booking"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
