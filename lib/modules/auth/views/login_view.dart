// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../app/routes/app_routes.dart';

// class LoginView extends StatelessWidget {
//   const LoginView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.school, size: 80, color: Colors.blue),
//               const SizedBox(height: 20),
//               const TextField(
//                 decoration: InputDecoration(
//                   labelText: "رقم الجوال",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const TextField(
//                 obscureText: true,
//                 decoration: InputDecoration(
//                   labelText: "كلمة المرور",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () => Get.offNamed(Routes.dashboard),
//                 child: const Text("تسجيل الدخول"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
