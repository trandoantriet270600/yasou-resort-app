import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/route_paths.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  // Hàm phụ trợ để tìm index dựa trên URL hiện tại của ứng dụng
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;

    if (location.startsWith(RoutePaths.rooms)) return 1;
    if (location.startsWith(RoutePaths.service)) return 2;
    if (location.startsWith(RoutePaths.profile)) return 3;
    return 0; // Mặc định là trang Home (RoutePaths.home)
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RoutePaths.home);
        break;
      case 1:
        context.go(RoutePaths.rooms);
        break;
      case 2:
        context.go(RoutePaths.service);
        break;
      case 3:
        context.go(RoutePaths.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lấy index tự động dựa vào URL thực tế của GoRouter
    final int currentIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child, // Các trang con (như ServicePage) sẽ được render vào đây
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onTap(context, index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.hotel), label: 'Rooms'),
          BottomNavigationBarItem(
            icon: Icon(Icons.room_service),
            label: 'Service',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.card_giftcard),
          //   label: 'Combo',
          // ),
          // BottomNavigationBarItem(icon: Icon(Icons.discount), label: 'Voucher'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}
