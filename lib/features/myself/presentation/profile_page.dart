// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// import '../../../core/network/api_exception.dart';
// import '../../auth/data/auth_repository.dart';
// import '../../../core/router/route_paths.dart';
// import '../../../core/storage/token_storage.dart';
// import '../data/profile_api.dart';
// import '../data/profile_dto.dart';
// import 'guest_profile_page.dart';
// import 'package:jwt_decoder/jwt_decoder.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   final ProfileApi _api = ProfileApi();

//   Future<UserProfileDto>? _future;
//   bool isGuest = false;

//   @override
//   void initState() {
//     super.initState();
//     _checkAuthAndLoad();
//   }

//   Future<void> _checkAuthAndLoad() async {
//     final token = await TokenStorage.getToken();
//     if (token == null) {
//       setState(() {
//         isGuest = true;
//         _future = null;
//       });
//       return;
//     }

//     setState(() {
//       _future = _api.getProfile();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: isGuest
//           ? const GuestProfilePage()
//           : FutureBuilder<UserProfileDto>(
//               future: _future,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 if (snapshot.hasError) {
//                   final error = snapshot.error;
//                   if (error is ApiException && error.statusCode == 401) {
//                     WidgetsBinding.instance.addPostFrameCallback((_) async {
//                       await AuthRepository().logout();
//                       if (!mounted) return;
//                       setState(() {
//                         isGuest = true;
//                         _future = null;
//                       });
//                     });
//                     return const GuestProfilePage();
//                   }

//                   return Center(child: Text(snapshot.error.toString()));
//                 }

//                 if (!snapshot.hasData || snapshot.data == null) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final user = snapshot.data!;

//                 return CustomScrollView(
//                   slivers: [
//                     SliverAppBar(
//                       expandedHeight: 280,
//                       pinned: true,
//                       flexibleSpace: FlexibleSpaceBar(
//                         background: Container(
//                           decoration: const BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [Color(0xff2563EB), Color(0xff60A5FA)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                           ),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const SizedBox(height: 40),

//                               CircleAvatar(
//                                 radius: 50,
//                                 backgroundImage: user.avatar != null
//                                     ? NetworkImage(user.avatar!)
//                                     : null,
//                                 child: user.avatar == null
//                                     ? const Icon(Icons.person, size: 50)
//                                     : null,
//                               ),

//                               const SizedBox(height: 12),

//                               Text(
//                                 user.name,
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 22,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),

//                               const SizedBox(height: 8),

//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 6,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white24,
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Text(
//                                   user.tierName,
//                                   style: const TextStyle(color: Colors.white),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),

//                     SliverToBoxAdapter(
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           children: [
//                             _buildInfoCard(
//                               title: "Personal Information",
//                               children: [
//                                 _infoTile(Icons.email, "Email", user.email),
//                                 _infoTile(Icons.phone, "Phone", user.phone),
//                                 _infoTile(Icons.person, "Gender", user.gender),
//                                 _infoTile(
//                                   Icons.cake,
//                                   "Date of Birth",
//                                   user.dob,
//                                 ),
//                               ],
//                             ),

//                             const SizedBox(height: 16),

//                             _buildInfoCard(
//                               title: "Membership",
//                               children: [
//                                 _infoTile(
//                                   Icons.workspace_premium,
//                                   "Tier",
//                                   user.tierName,
//                                 ),
//                                 _infoTile(
//                                   Icons.verified_user,
//                                   "Status",
//                                   user.status,
//                                 ),
//                               ],
//                             ),

//                             const SizedBox(height: 16),

//                             Card(
//                               child: Column(
//                                 children: [
//                                   ListTile(
//                                     leading: const Icon(Icons.edit),
//                                     title: const Text("Edit Profile"),
//                                     trailing: const Icon(Icons.chevron_right),
//                                     onTap: () {},
//                                   ),
//                                   const Divider(height: 1),
//                                   ListTile(
//                                     leading: const Icon(Icons.book),
//                                     title: const Text("Contract"),
//                                     trailing: const Icon(Icons.chevron_right),
//                                     onTap: () {
//                                       context.push(RoutePaths.contract);
//                                     },
//                                   ),
//                                   ListTile(
//                                     leading: const Icon(Icons.history),
//                                     title: const Text("Booking History"),
//                                     trailing: const Icon(Icons.chevron_right),
//                                     onTap: () {},
//                                   ),
//                                   const Divider(height: 1),
//                                   ListTile(
//                                     leading: const Icon(
//                                       Icons.logout,
//                                       color: Colors.red,
//                                     ),
//                                     title: const Text(
//                                       "Logout",
//                                       style: TextStyle(color: Colors.red),
//                                     ),
//                                     onTap: () async {
//                                       try {
//                                         await AuthRepository().logout();

//                                         if (!mounted) return;

//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           const SnackBar(
//                                             content: Text('Logged out'),
//                                           ),
//                                         );

//                                         context.go(RoutePaths.login);
//                                       } catch (e) {
//                                         if (!mounted) return;
//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           SnackBar(content: Text(e.toString())),
//                                         );
//                                       }
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//     );
//   }

//   Widget _buildInfoCard({
//     required String title,
//     required List<Widget> children,
//   }) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Align(
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 title,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoTile(IconData icon, String title, String value) {
//     return ListTile(
//       contentPadding: EdgeInsets.zero,
//       leading: Icon(icon),
//       title: Text(title),
//       subtitle: Text(value),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_repository.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/storage/token_storage.dart';
import '../data/profile_api.dart';
import '../data/profile_dto.dart';
import 'guest_profile_page.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileApi _api = ProfileApi();

  Future<UserProfileDto>? _future;
  bool isGuest = false;

  // Định nghĩa bảng màu chủ đạo của Resort
  static const Color _primaryColor = Color(0xFF0D584D);
  static const Color _secondaryColor = Color(0xFF30DEC4);
  static const Color _backgroundColor = Color(0xFFF4F7F6);

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoad();
  }

  Future<void> _checkAuthAndLoad() async {
    final token = await TokenStorage.getToken();
    if (token == null) {
      setState(() {
        isGuest = true;
        _future = null;
      });
      return;
    }

    setState(() {
      _future = _api.getProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: isGuest
          ? const GuestProfilePage()
          : FutureBuilder<UserProfileDto>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_primaryColor),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  final error = snapshot.error;
                  if (error is ApiException && error.statusCode == 401) {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      await AuthRepository().logout();
                      if (!mounted) return;
                      setState(() {
                        isGuest = true;
                        _future = null;
                      });
                    });
                    return const GuestProfilePage();
                  }

                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_primaryColor),
                    ),
                  );
                }

                final user = snapshot.data!;

                return CustomScrollView(
                  slivers: [
                    // AppBar hiệu ứng kéo giãn đổi màu thương hiệu Resort
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      elevation: 0,
                      backgroundColor: _primaryColor,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_primaryColor, Color(0xFF137365)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 50),
                              // Avatar viền trắng nổi bật
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  // border: Border.solid(
                                  //   color: Colors.white,
                                  //   width: 3,
                                  // ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 46,
                                  backgroundColor: Colors.white24,
                                  backgroundImage: user.avatar != null
                                      ? NetworkImage(user.avatar!)
                                      : null,
                                  child: user.avatar == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 46,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                user.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Badge cấp bậc thành viên (Sử dụng màu secondary tạo điểm nhấn)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _secondaryColor.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _secondaryColor.withOpacity(0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  user.tierName.toUpperCase(),
                                  style: const TextStyle(
                                    color: _secondaryColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                        child: Column(
                          children: [
                            // 1. Thẻ thông tin cá nhân
                            _buildInfoCard(
                              title: "Personal Information",
                              icon: Icons.person_outline_rounded,
                              children: [
                                _infoTile(
                                  Icons.email_outlined,
                                  "Email",
                                  user.email,
                                ),
                                _infoTile(
                                  Icons.phone_android_outlined,
                                  "Phone",
                                  user.phone,
                                ),
                                _infoTile(
                                  Icons.wc_outlined,
                                  "Gender",
                                  user.gender,
                                ),
                                _infoTile(
                                  Icons.cake_outlined,
                                  "Date of Birth",
                                  user.dob,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // 2. Thẻ tư cách thành viên
                            _buildInfoCard(
                              title: "Membership Status",
                              icon: Icons.card_membership_rounded,
                              children: [
                                _infoTile(
                                  Icons.workspace_premium_outlined,
                                  "Current Tier",
                                  user.tierName,
                                ),
                                _infoTile(
                                  Icons.verified_user_outlined,
                                  "Account Status",
                                  user.status,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // 3. Khối Menu chức năng
                            Card(
                              color: Colors.white,
                              elevation: 1,
                              shadowColor: _primaryColor.withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  _actionTile(
                                    Icons.edit_outlined,
                                    "Edit Profile",
                                    () {},
                                  ),
                                  const Divider(height: 1, indent: 54),
                                  _actionTile(
                                    Icons.receipt_long_outlined,
                                    "My Contracts",
                                    () {
                                      context.push(RoutePaths.contract);
                                    },
                                  ),
                                  const Divider(height: 1, indent: 54),
                                  _actionTile(
                                    Icons.history_rounded,
                                    "Booking History",
                                    () {},
                                  ),
                                  const Divider(height: 1, indent: 54),
                                  // Nút đăng xuất phối chữ đỏ sang trọng
                                  _actionTile(
                                    Icons.logout_rounded,
                                    "Logout",
                                    () async {
                                      try {
                                        await AuthRepository().logout();
                                        if (!mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Logged out successfully',
                                            ),
                                          ),
                                        );
                                        context.go(RoutePaths.login);
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(e.toString())),
                                        );
                                      }
                                    },
                                    textColor: Colors.redAccent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  // Widget bọc danh sách chi tiết thông tin
  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      shadowColor: _primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: _primaryColor, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _primaryColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(height: 1),
            ),
            ...children,
          ],
        ),
      ),
    );
  }

  // Dòng hiển thị thông tin tĩnh gọn gàng hơn
  Widget _infoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: _primaryColor.withOpacity(0.6)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dòng tương tác click chọn của các Menu chức năng
  Widget _actionTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color textColor = Colors.black87,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(
        icon,
        color: textColor == Colors.redAccent ? Colors.redAccent : _primaryColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: Colors.grey[400],
        size: 22,
      ),
      onTap: onTap,
    );
  }
}
