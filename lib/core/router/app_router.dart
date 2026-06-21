import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../layout/main_layout.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/room/presentation/room.dart';
import '../../features/room/data/room_dto.dart';
import '../../features/room/presentation/room_detail_page.dart';
import '../../features/contract/presentation/contract_page.dart';
import '../../features/myself/presentation/profile_page.dart';
import '../../features/auth/presentation/login_page.dart';

import 'route_paths.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,

  routes: [
    GoRoute(
      name: RoutePaths.contractName,
      path: RoutePaths.contract,
      builder: (context, state) => const ContractPage(),
    ),

    ShellRoute(
      builder: (context, state, child) {
        return MainLayout(child: child);
      },

      routes: [
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => const HomePage(),
        ),

        GoRoute(
          path: RoutePaths.login,
          builder: (context, state) => const LoginPage(),
        ),

        GoRoute(
          path: RoutePaths.rooms,
          builder: (context, state) => const RoomPage(),
        ),

        GoRoute(
          name: RoutePaths.roomDetailName,
          path: RoutePaths.roomDetail,
          builder: (context, state) {
            final room = state.extra;

            if (room is RoomDto) {
              return RoomDetailPage(room: room);
            }

            return const Scaffold(
              body: Center(child: Text('Room details are unavailable')),
            );
          },
        ),

        GoRoute(
          path: RoutePaths.service,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text("Service"))),
        ),

        GoRoute(
          path: RoutePaths.combo,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text("Combo"))),
        ),

        GoRoute(
          path: RoutePaths.voucher,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text("Voucher"))),
        ),

        GoRoute(
          path: RoutePaths.profile,
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    ),
  ],
);
