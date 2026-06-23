// import 'package:flutter/material.dart';
// import '../../services/data/service_api.dart';
// import '../../services/data/service_dto.dart';
// import '../../contract/data/contract_api.dart';
// import '../../contract/data/contract_dto.dart';

// import 'service_cart_page.dart';
// import '../model/service_cart_items.dart';

// class ServicePage extends StatefulWidget {
//   const ServicePage({super.key});

//   @override
//   State<ServicePage> createState() => _ServicePageState();
// }

// class _ServicePageState extends State<ServicePage> {
//   final ServiceApi _serviceApi = ServiceApi();
//   final ContractApi _contractApi = ContractApi();

//   final ScrollController _scrollController = ScrollController();

//   //helper
//   DateTime get _contractStart {
//     if (_selectedContract == null) return DateTime.now();
//     return DateTime.parse(_selectedContract!.checkInDate);
//   }

//   DateTime get _contractEnd {
//     if (_selectedContract == null) return DateTime.now();
//     return DateTime.parse(_selectedContract!.checkOutDate);
//   }

//   // DATA
//   List<ServiceDto> _services = [];
//   List<ContractDto> _contracts = [];
//   ContractDto? _selectedContract;

//   // CART
//   List<ServiceCartItem> _cart = [];

//   // PAGINATION
//   int _page = 1;
//   final int _limit = 20;
//   bool _loading = false;
//   bool _hasMore = true;

//   // UI STATE
//   final Set<int> _expanded = {};
//   final Map<int, int> _qty = {};
//   final Map<int, DateTime> _start = {};
//   final Map<int, DateTime> _end = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadServices();
//     _loadContracts();
//     _scrollController.addListener(_onScroll);
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   // ---------------- CONTRACT ----------------
//   Future<void> _loadContracts() async {
//     try {
//       final result = await _contractApi.fetchMyContracts(page: 1, limit: 15);

//       setState(() {
//         _contracts = result.items.where((c) {
//           final s = c.status.toLowerCase();
//           return s == 'pending' || s == 'confirmed';
//         }).toList();

//         if (_contracts.isNotEmpty) {
//           _selectedContract = _contracts.first;
//         }
//       });
//     } catch (e) {
//       debugPrint("Contract error: $e");
//     }
//   }

//   // ---------------- SERVICES ----------------
//   Future<void> _loadServices() async {
//     if (_loading || !_hasMore) return;

//     setState(() => _loading = true);

//     try {
//       final result = await _serviceApi.fetchServices(
//         page: _page,
//         limit: _limit,
//       );

//       setState(() {
//         _services.addAll(result.items);
//         _page++;

//         if (_services.length >= result.total) {
//           _hasMore = false;
//         }

//         _loading = false;
//       });
//     } catch (e) {
//       setState(() => _loading = false);
//     }
//   }

//   void _onScroll() {
//     if (_scrollController.position.pixels >
//         _scrollController.position.maxScrollExtent - 200) {
//       _loadServices();
//     }
//   }

//   // ---------------- ADD TO CART ----------------
//   void _addToCart(ServiceDto s) {
//     if (_selectedContract == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Vui lòng chọn hợp đồng")));
//       return;
//     }

//     final start = _start[s.id];
//     final end = _end[s.id];

//     if (start == null || end == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Vui lòng chọn ngày")));
//       return;
//     }

//     // if (end.isBefore(start)) {
//     //   ScaffoldMessenger.of(context).showSnackBar(
//     //     const SnackBar(content: Text("End date phải >= start date")),
//     //   );
//     //   return;
//     // }

//     if (start.isBefore(_contractStart) || end.isAfter(_contractEnd)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Ngày phải nằm trong thời gian hợp đồng")),
//       );
//       return;
//     }

//     setState(() {
//       _cart.add(
//         ServiceCartItem(
//           serviceId: s.id,
//           name: s.name,
//           price: s.price,
//           quantity: _qty[s.id] ?? 1,
//           startDate: start,
//           endDate: end,
//         ),
//       );
//     });

//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text("Đã thêm vào giỏ")));
//   }

//   // ---------------- UI ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Service"),
//         backgroundColor: const Color(0xFF0D584D),
//         foregroundColor: Colors.white,

//         // CART BUTTON
//         actions: [
//           Stack(
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.shopping_cart),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ServiceCartPage(
//                         bookingId: _selectedContract?.id ?? 0,
//                         cart: _cart,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//               if (_cart.isNotEmpty)
//                 Positioned(
//                   right: 6,
//                   top: 6,
//                   child: Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: const BoxDecoration(
//                       color: Colors.red,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Text(
//                       "${_cart.length}",
//                       style: const TextStyle(color: Colors.white, fontSize: 10),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ],
//       ),

//       body: Column(
//         children: [
//           // ---------------- CONTRACT DROPDOWN ----------------
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: DropdownButtonFormField<ContractDto>(
//               value: _selectedContract,
//               decoration: InputDecoration(
//                 labelText: "Chọn hợp đồng",
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 prefixIcon: const Icon(Icons.description),
//               ),
//               items: _contracts.map((c) {
//                 return DropdownMenuItem(
//                   value: c,
//                   child: Text("${c.id} - Phòng ${c.roomNumber}"),
//                 );
//               }).toList(),
//               onChanged: (v) {
//                 setState(() => _selectedContract = v);
//               },
//             ),
//           ),

//           // ---------------- LIST ----------------
//           Expanded(
//             child: ListView.builder(
//               controller: _scrollController,
//               itemCount: _services.length + (_hasMore ? 1 : 0),
//               itemBuilder: (context, index) {
//                 if (index == _services.length) {
//                   return const Padding(
//                     padding: EdgeInsets.all(16),
//                     child: Center(child: CircularProgressIndicator()),
//                   );
//                 }

//                 final s = _services[index];
//                 final open = _expanded.contains(s.id);

//                 return Card(
//                   margin: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 6,
//                   ),
//                   child: Column(
//                     children: [
//                       // ---------------- HEADER ----------------
//                       ListTile(
//                         title: Text(s.name),
//                         subtitle: Text(s.description),
//                         trailing: Text(
//                           "\$${s.price}",
//                           style: const TextStyle(color: Colors.red),
//                         ),
//                         onTap: () {
//                           setState(() {
//                             if (open) {
//                               _expanded.remove(s.id);
//                             } else {
//                               _expanded.add(s.id);
//                               _qty[s.id] ??= 1;
//                               _start[s.id] ??= DateTime.now();
//                               _end[s.id] ??= DateTime.now();
//                             }
//                           });
//                         },
//                       ),

//                       // ---------------- ACTION ----------------
//                       if (open)
//                         Padding(
//                           padding: const EdgeInsets.all(12),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // ---------------- QTY ----------------
//                               Row(
//                                 children: [
//                                   const Text("Số lượng"),
//                                   const Spacer(),
//                                   IconButton(
//                                     onPressed: () {
//                                       setState(() {
//                                         if ((_qty[s.id] ?? 1) > 1) {
//                                           _qty[s.id] = (_qty[s.id] ?? 1) - 1;
//                                         }
//                                       });
//                                     },
//                                     icon: const Icon(Icons.remove),
//                                   ),
//                                   Text("${_qty[s.id] ?? 1}"),
//                                   IconButton(
//                                     onPressed: () {
//                                       setState(() {
//                                         _qty[s.id] = (_qty[s.id] ?? 1) + 1;
//                                       });
//                                     },
//                                     icon: const Icon(Icons.add),
//                                   ),
//                                 ],
//                               ),

//                               const SizedBox(height: 10),

//                               // ---------------- START DATE ----------------
//                               Row(
//                                 children: [
//                                   const Text("Start: "),
//                                   const SizedBox(width: 10),
//                                   Text(
//                                     _start[s.id] == null
//                                         ? "Chưa chọn"
//                                         : _start[s.id]!.toString().split(
//                                             ' ',
//                                           )[0],
//                                   ),
//                                   const Spacer(),
//                                   TextButton(
//                                     child: const Text("Chọn"),
//                                     onPressed: () async {
//                                       if (_selectedContract == null) return;

//                                       final picked = await showDatePicker(
//                                         context: context,
//                                         initialDate:
//                                             _start[s.id] ?? _contractStart,
//                                         firstDate: _contractStart,
//                                         lastDate: _contractEnd,
//                                       );

//                                       if (picked != null) {
//                                         setState(() {
//                                           _start[s.id] = picked;
//                                           _end[s.id] ??= picked;
//                                         });
//                                       }
//                                     },
//                                   ),
//                                 ],
//                               ),

//                               // ---------------- END DATE ----------------
//                               Row(
//                                 children: [
//                                   const Text("End: "),
//                                   const SizedBox(width: 10),
//                                   Text(
//                                     _end[s.id] == null
//                                         ? "Chưa chọn"
//                                         : _end[s.id]!.toString().split(' ')[0],
//                                   ),
//                                   const Spacer(),
//                                   TextButton(
//                                     child: const Text("Chọn"),
//                                     onPressed: () async {
//                                       if (_selectedContract == null) return;

//                                       final start =
//                                           _start[s.id] ?? _contractStart;

//                                       final picked = await showDatePicker(
//                                         context: context,
//                                         initialDate: _end[s.id] ?? start,
//                                         firstDate: start,
//                                         lastDate: _contractEnd,
//                                       );

//                                       if (picked != null) {
//                                         setState(() {
//                                           _end[s.id] = picked;
//                                         });
//                                       }
//                                     },
//                                   ),
//                                 ],
//                               ),

//                               const SizedBox(height: 10),

//                               // ---------------- ADD BUTTON ----------------
//                               ElevatedButton.icon(
//                                 onPressed: () => _addToCart(s),
//                                 icon: const Icon(Icons.add_shopping_cart),
//                                 label: const Text("Thêm vào giỏ"),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: const Color(0xFF0D584D),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../services/data/service_api.dart';
import '../../services/data/service_dto.dart';
import '../../contract/data/contract_api.dart';
import '../../contract/data/contract_dto.dart';

import 'service_cart_page.dart';
import '../model/service_cart_items.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final ServiceApi _serviceApi = ServiceApi();
  final ContractApi _contractApi = ContractApi();

  final ScrollController _scrollController = ScrollController();

  // Bảng màu chủ đạo thống nhất cho hệ thống Resort
  static const Color _primaryColor = Color(0xFF0D584D);
  static const Color _backgroundColor = Color(0xFFF4F7F6);

  //helper
  DateTime get _contractStart {
    if (_selectedContract == null) return DateTime.now();
    return DateTime.parse(_selectedContract!.checkInDate);
  }

  DateTime get _contractEnd {
    if (_selectedContract == null) return DateTime.now();
    return DateTime.parse(_selectedContract!.checkOutDate);
  }

  // DATA
  List<ServiceDto> _services = [];
  List<ContractDto> _contracts = [];
  ContractDto? _selectedContract;

  // CART
  List<ServiceCartItem> _cart = [];

  // PAGINATION
  int _page = 1;
  final int _limit = 20;
  bool _loading = false;
  bool _hasMore = true;

  // UI STATE
  final Set<int> _expanded = {};
  final Map<int, int> _qty = {};
  final Map<int, DateTime> _start = {};
  final Map<int, DateTime> _end = {};

  @override
  void initState() {
    super.initState();
    _loadServices();
    _loadContracts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------- CONTRACT ----------------
  Future<void> _loadContracts() async {
    try {
      final result = await _contractApi.fetchMyContracts(page: 1, limit: 15);

      setState(() {
        _contracts = result.items.where((c) {
          final s = c.status.toLowerCase();
          final now = DateTime.now();

          // Pending: luôn hiển thị
          if (s == 'pending') return true;

          // Confirmed: chỉ hiển thị nếu còn hiệu lực (endDate >= today)
          if (s == 'confirmed') {
            try {
              final endDate = DateTime.parse(c.checkOutDate);
              // So sánh chỉ theo ngày (bỏ qua thời gian)
              final endDateOnly = DateTime(
                endDate.year,
                endDate.month,
                endDate.day,
              );
              final todayOnly = DateTime(now.year, now.month, now.day);
              // true nếu endDate >= today
              return !endDateOnly.isBefore(todayOnly);
            } catch (e) {
              return false;
            }
          }

          return false;
        }).toList();

        if (_contracts.isNotEmpty) {
          _selectedContract = _contracts.first;
        }
      });
    } catch (e) {
      debugPrint("Contract error: $e");
    }
  }

  // ---------------- SERVICES ----------------
  Future<void> _loadServices() async {
    if (_loading || !_hasMore) return;

    setState(() => _loading = true);

    try {
      final result = await _serviceApi.fetchServices(
        page: _page,
        limit: _limit,
      );

      setState(() {
        _services.addAll(result.items);
        _page++;

        if (_services.length >= result.total) {
          _hasMore = false;
        }

        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 200) {
      _loadServices();
    }
  }

  // ---------------- ADD TO CART ----------------
  void _addToCart(ServiceDto s) {
    if (_selectedContract == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Vui lòng chọn hợp đồng")));
      return;
    }

    final start = _start[s.id];
    final end = _end[s.id];

    if (start == null || end == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Vui lòng chọn ngày")));
      return;
    }

    if (start.isBefore(_contractStart) || end.isAfter(_contractEnd)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ngày phải nằm trong thời gian hợp đồng")),
      );
      return;
    }

    setState(() {
      _cart.add(
        ServiceCartItem(
          serviceId: s.id,
          name: s.name,
          price: s.price,
          quantity: _qty[s.id] ?? 1,
          startDate: start,
          endDate: end,
        ),
      );
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Đã thêm vào giỏ")));
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Services",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // CART BUTTON
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, size: 26),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceCartPage(
                          bookingId: _selectedContract?.id ?? 0,
                          cart: _cart,
                        ),
                      ),
                    );
                  },
                ),
                if (_cart.isNotEmpty)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors
                            .amber, // Đổi sang màu amber sáng cho nổi bật trên nền xanh sẫm
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "${_cart.length}",
                        style: const TextStyle(
                          color: _primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ---------------- CONTRACT DROPDOWN ----------------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<ContractDto>(
              value: _selectedContract,
              style: const TextStyle(color: Colors.black87, fontSize: 15),
              decoration: InputDecoration(
                labelText: "Chọn hợp đồng của bạn",
                labelStyle: TextStyle(color: _primaryColor.withOpacity(0.8)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _primaryColor.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _primaryColor, width: 2),
                ),
                prefixIcon: const Icon(
                  Icons.description_outlined,
                  color: _primaryColor,
                ),
              ),
              items: _contracts.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(
                    "HĐ #${c.id} - Phòng ${c.roomNumber}",
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
              onChanged: (v) {
                setState(() => _selectedContract = v);
              },
            ),
          ),

          // ---------------- LIST ----------------
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: _services.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _services.length) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _primaryColor,
                        ),
                      ),
                    ),
                  );
                }

                final s = _services[index];
                final open = _expanded.contains(s.id);

                return Card(
                  color: Colors.white,
                  elevation: open ? 4 : 1,
                  shadowColor: _primaryColor.withOpacity(0.1),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: open
                          ? _primaryColor.withOpacity(0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // ---------------- HEADER ----------------
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        title: Text(
                          s.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            s.description,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "\$${s.price}",
                              style: const TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              open
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              color: Colors.grey[500],
                            ),
                          ],
                        ),
                        onTap: () {
                          setState(() {
                            if (open) {
                              _expanded.remove(s.id);
                            } else {
                              _expanded.add(s.id);
                              _qty[s.id] ??= 1;
                              _start[s.id] ??= DateTime.now();
                              _end[s.id] ??= DateTime.now();
                            }
                          });
                        },
                      ),

                      // ---------------- ACTION PANEL ----------------
                      if (open) ...[
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ---------------- QTY ----------------
                              Row(
                                children: [
                                  const Text(
                                    "Số lượng đặt",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: _backgroundColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              if ((_qty[s.id] ?? 1) > 1) {
                                                _qty[s.id] =
                                                    (_qty[s.id] ?? 1) - 1;
                                              }
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.remove_rounded,
                                            size: 20,
                                          ),
                                          color: _primaryColor,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                          ),
                                          child: Text(
                                            "${_qty[s.id] ?? 1}",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _qty[s.id] =
                                                  (_qty[s.id] ?? 1) + 1;
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 20,
                                          ),
                                          color: _primaryColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // ---------------- START DATE ----------------
                              Row(
                                children: [
                                  const Expanded(
                                    flex: 2,
                                    child: Text(
                                      "Ngày bắt đầu",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.calendar_month_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        _start[s.id] == null
                                            ? "Chọn ngày"
                                            : _start[s.id]!.toString().split(
                                                ' ',
                                              )[0],
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _primaryColor,
                                        side: BorderSide(
                                          color: _primaryColor.withOpacity(0.4),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        alignment: Alignment.centerLeft,
                                      ),
                                      onPressed: () async {
                                        if (_selectedContract == null) return;

                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate:
                                              _start[s.id] ?? _contractStart,
                                          firstDate: _contractStart,
                                          lastDate: _contractEnd,
                                          builder: (context, child) => Theme(
                                            data: Theme.of(context).copyWith(
                                              colorScheme:
                                                  const ColorScheme.light(
                                                    primary: _primaryColor,
                                                  ),
                                            ),
                                            child: child!,
                                          ),
                                        );

                                        if (picked != null) {
                                          setState(() {
                                            _start[s.id] = picked;
                                            _end[s.id] ??= picked;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // ---------------- END DATE ----------------
                              Row(
                                children: [
                                  const Expanded(
                                    flex: 2,
                                    child: Text(
                                      "Ngày kết thúc",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.calendar_month_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        _end[s.id] == null
                                            ? "Chọn ngày"
                                            : _end[s.id]!.toString().split(
                                                ' ',
                                              )[0],
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _primaryColor,
                                        side: BorderSide(
                                          color: _primaryColor.withOpacity(0.4),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        alignment: Alignment.centerLeft,
                                      ),
                                      onPressed: () async {
                                        if (_selectedContract == null) return;

                                        final start =
                                            _start[s.id] ?? _contractStart;

                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: _end[s.id] ?? start,
                                          firstDate: start,
                                          lastDate: _contractEnd,
                                          builder: (context, child) => Theme(
                                            data: Theme.of(context).copyWith(
                                              colorScheme:
                                                  const ColorScheme.light(
                                                    primary: _primaryColor,
                                                  ),
                                            ),
                                            child: child!,
                                          ),
                                        );

                                        if (picked != null) {
                                          setState(() {
                                            _end[s.id] = picked;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),

                              // ---------------- ADD BUTTON ----------------
                              SizedBox(
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: () => _addToCart(s),
                                  icon: const Icon(
                                    Icons.add_shopping_cart_rounded,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    "Thêm vào giỏ hàng",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
