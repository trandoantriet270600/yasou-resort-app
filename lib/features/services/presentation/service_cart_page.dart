import 'package:flutter/material.dart';
import '../model/service_cart_items.dart';
import '../data/service_api.dart';

class ServiceCartPage extends StatefulWidget {
  final int bookingId;
  final List<ServiceCartItem> cart;

  const ServiceCartPage({
    super.key,
    required this.bookingId,
    required this.cart,
  });

  @override
  State<ServiceCartPage> createState() => _ServiceCartPageState();
}

class _ServiceCartPageState extends State<ServiceCartPage> {
  final ServiceApi _serviceApi = ServiceApi();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Service Cart")),

      body: Column(
        children: [
          Expanded(
            child: widget.cart.isEmpty
                ? const Center(child: Text("Cart trống"))
                : ListView.builder(
                    itemCount: widget.cart.length,
                    itemBuilder: (context, index) {
                      final item = widget.cart[index];

                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          title: Text(item.name),

                          subtitle: Text(
                            "Qty: ${item.quantity}\n"
                            "${item.startDate.toString().split(' ')[0]} → "
                            "${item.endDate.toString().split(' ')[0]}",
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("\$${item.price}"),

                              const SizedBox(width: 10),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    widget.cart.removeAt(index);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // SUBMIT BUTTON
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final body = {
                    "bookingId": widget.bookingId,
                    "services": widget.cart.map((e) {
                      return {
                        "serviceId": e.serviceId,
                        "quantity": e.quantity,
                        "startDate": e.startDate.toIso8601String().split(
                          'T',
                        )[0],
                        "endDate": e.endDate.toIso8601String().split('T')[0],
                      };
                    }).toList(),
                  };

                  try {
                    await _serviceApi.submitServices(
                      bookingId: widget.bookingId,
                      services: body["services"] as List<Map<String, dynamic>>,
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Đặt dịch vụ thành công")),
                    );

                    setState(() {
                      widget.cart.clear();
                    });

                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
                  }

                  debugPrint(body.toString());

                  // TODO: call API
                },
                child: const Text("Submit All Services"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
