// import 'package:flutter/material.dart';
// import '../../features/home/presentation/home_page.dart';
// import '../../features/room/presentation/room.dart';

// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});

//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }

// class _MainScreenState extends State<MainScreen> {
//   int currentIndex = 0;

//   final List<Widget> pages = [
//     HomePage(),
//     RoomPage(),
//     const Center(child: Text('Service')),
//     const Center(child: Text('Combo')),
//     const Center(child: Text('Voucher')),
//     const Center(child: Text('Profile')),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: pages[currentIndex],

//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: currentIndex,
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: Colors.blue,
//         unselectedItemColor: Colors.grey,

//         onTap: (index) {
//           setState(() {
//             currentIndex = index;
//           });
//         },

//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),

//           BottomNavigationBarItem(icon: Icon(Icons.hotel), label: 'Rooms'),

//           BottomNavigationBarItem(
//             icon: Icon(Icons.room_service),
//             label: 'Service',
//           ),

//           BottomNavigationBarItem(
//             icon: Icon(Icons.card_giftcard),
//             label: 'Combo',
//           ),

//           BottomNavigationBarItem(icon: Icon(Icons.discount), label: 'Voucher'),

//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/route_paths.dart';

class MainLayout extends StatefulWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int currentIndex = 0;

  void onTap(int index) {
    setState(() => currentIndex = index);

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
        context.go(RoutePaths.combo);
        break;
      case 4:
        context.go(RoutePaths.voucher);
        break;
      case 5:
        context.go(RoutePaths.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.hotel), label: 'Rooms'),
          BottomNavigationBarItem(
            icon: Icon(Icons.room_service),
            label: 'Service',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard),
            label: 'Combo',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.discount), label: 'Voucher'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}
