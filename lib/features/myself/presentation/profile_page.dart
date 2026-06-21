import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_repository.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/storage/token_storage.dart';
import '../data/profile_api.dart';
import '../data/profile_dto.dart';
import 'guest_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileApi _api = ProfileApi();

  Future<UserProfileDto>? _future;
  bool isGuest = false;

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
      body: isGuest
          ? const GuestProfilePage()
          : FutureBuilder<UserProfileDto>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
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

                  return Center(child: Text(snapshot.error.toString()));
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final user = snapshot.data!;

                return CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xff2563EB), Color(0xff60A5FA)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 40),

                              CircleAvatar(
                                radius: 50,
                                backgroundImage: user.avatar != null
                                    ? NetworkImage(user.avatar!)
                                    : null,
                                child: user.avatar == null
                                    ? const Icon(Icons.person, size: 50)
                                    : null,
                              ),

                              const SizedBox(height: 12),

                              Text(
                                user.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.tierName,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildInfoCard(
                              title: "Personal Information",
                              children: [
                                _infoTile(Icons.email, "Email", user.email),
                                _infoTile(Icons.phone, "Phone", user.phone),
                                _infoTile(Icons.person, "Gender", user.gender),
                                _infoTile(
                                  Icons.cake,
                                  "Date of Birth",
                                  user.dob,
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            _buildInfoCard(
                              title: "Membership",
                              children: [
                                _infoTile(
                                  Icons.workspace_premium,
                                  "Tier",
                                  user.tierName,
                                ),
                                _infoTile(
                                  Icons.verified_user,
                                  "Status",
                                  user.status,
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            Card(
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.edit),
                                    title: const Text("Edit Profile"),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () {},
                                  ),
                                  const Divider(height: 1),
                                  ListTile(
                                    leading: const Icon(Icons.book),
                                    title: const Text("Contract"),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () {
                                      context.push(RoutePaths.contract);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.history),
                                    title: const Text("Booking History"),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () {},
                                  ),
                                  const Divider(height: 1),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.logout,
                                      color: Colors.red,
                                    ),
                                    title: const Text(
                                      "Logout",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    onTap: () async {
                                      try {
                                        await AuthRepository().logout();

                                        if (!mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Logged out'),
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

  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
