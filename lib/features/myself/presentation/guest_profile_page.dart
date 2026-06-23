// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// class GuestProfilePage extends StatelessWidget {
//   const GuestProfilePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(20),
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.blue, Colors.lightBlueAccent],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),

//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.person_outline, size: 100, color: Colors.white),

//             const SizedBox(height: 20),

//             const Text(
//               "Welcome to Resort App",
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),

//             const SizedBox(height: 10),

//             const Text(
//               "Please login or create an account to continue",
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.white70),
//             ),

//             const SizedBox(height: 40),

//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   context.go('/login');
//                 },
//                 child: const Text("Login"),
//               ),
//             ),

//             const SizedBox(height: 10),

//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton(
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: Colors.white,
//                   side: const BorderSide(color: Colors.white),
//                 ),
//                 onPressed: () {
//                   context.go('/register');
//                 },
//                 child: const Text("Register"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class GuestProfilePage extends StatelessWidget {
  const GuestProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Định nghĩa bảng màu chủ đạo thống nhất cho hệ thống Resort
    const Color primaryColor = Color(0xFF0D584D);
    const Color secondaryColor = Color(0xFF30DEC4);
    const Color backgroundColor = Color(0xFFF4F7F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            // Giới hạn chiều rộng để hiển thị chuẩn trên cả Mobile và Tablet/Web
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.symmetric(
              horizontal: 32.0,
              vertical: 48.0,
            ),
            // decoration: BoxDecoration(
            //   color: Colors.white,
            //   borderRadius: BorderRadius.circular(24),
            //   boxShadow: [
            //     BoxShadow(
            //       color: primaryColor.withOpacity(0.06),
            //       blurRadius: 24,
            //       offset: const Offset(0, 8),
            //     ),
            //   ],
            // ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Khối Icon bọc trong vòng tròn Gradient tạo điểm nhấn sang trọng
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          primaryColor.withOpacity(0.1),
                          secondaryColor.withOpacity(0.15),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Icon(
                      Icons.account_circle_outlined,
                      size: 80,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Tiêu đề chào mừng
                const Text(
                  "Welcome to Yasuo Resort",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Phụ đề hướng dẫn chỉ chu
                Text(
                  "Please login or create an account to experience our premium services.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: primaryColor.withOpacity(0.6),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),

                // Nút Đăng nhập (Filled/Elevated Button) màu chủ đạo
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      context.go('/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Nút Đăng ký (Outlined Button) với viền màu chủ đạo mảnh dẻ
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      context.go('/register');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Register",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
