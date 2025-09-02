import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var ;
    return Scaffold(
      backgroundColor: Get.theme.primaryColor,
      body: Obx(() => AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: controller.isLoading.value
                ? [
                    Get.theme.primaryColor,
                    Get.theme.primaryColor.withOpacity(0.8),
                  ]
                : [
                    Get.theme.colorScheme.primary,
                    Get.theme.colorScheme.secondary,
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              
              // شعار التطبيق
              Hero(
                tag: 'app_logo',
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 60,
                    color: Color(0xFF1976D2),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // اسم التطبيق
              Text(
                'app_name'.tr,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Cairo',
                ),
              ),
              
              const SizedBox(height: 10),
              
              // شعار التطبيق
              Text(
                'نظام إدارة شامل للمعلمين',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(flex: 2),
              
              // مؤشر التحميل
              if (controller.isLoading.value) ...[
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Lottie.asset(
                    'assets/animations/loading.json',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 3,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  controller.loadingMessage.value,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
              
              const Spacer(),
              
              // مؤشر التقدم
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                child: LinearProgressIndicator(
                  value: controller.progress.value,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 4,
                ),
              ),
              
              const SizedBox(height: 10),
              
              // نص التقدم
              Text(
                '${(controller.progress.value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7),
                  fontFamily: 'Cairo',
                ),
              ),
              
              const SizedBox(height: 40),
              
              // معلومات الإصدار
              Text(
                'الإصدار 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.6),
                  fontFamily: 'Cairo',
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      )),
    );
  }
}