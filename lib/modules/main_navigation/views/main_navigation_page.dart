import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_navigation_controller.dart';
import '../../dashboard/views/dashboard_page.dart';
import '../../classes/views/classes_page.dart';
import '../../attendance/views/attendance_page.dart';
import '../../assignments/views/assignments_page.dart';
import '../../messaging/views/messaging_page.dart';
import '../../behavior/views/behavior_page.dart';
import '../../grades/views/grades_page.dart';
import '../../excuses/views/excuses_page.dart';
import '../../schedule/views/schedule_page.dart';
import '../../exams/views/exams_page.dart';

class MainNavigationPage extends StatelessWidget {
  const MainNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainNavigationController());
    final colorScheme = Theme.of(context).colorScheme;

    // قائمة الصفحات الرئيسية
    final List<Widget> pages = [
      const DashboardPage(),
      const ClassesPage(),
      const MessagingPage(),
    ];

    return Scaffold(
      body: Obx(() => IndexedStack(
        index: controller.currentIndex.value,
        children: pages,
      )),
      bottomNavigationBar: Obx(() => Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: colorScheme.surface,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: Icon(
                Icons.dashboard,
                color: colorScheme.primary,
              ),
              label: 'dashboard'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.class_outlined),
              activeIcon: Icon(
                Icons.class_,
                color: colorScheme.primary,
              ),
              label: 'classes'.tr,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.chat_outlined),
              activeIcon: Icon(
                Icons.chat,
                color: colorScheme.primary,
              ),
              label: 'messaging'.tr,
            ),
          ],
        ),
      )),
      drawer: _buildDrawer(context, controller),
    );
  }

  Widget _buildDrawer(BuildContext context, MainNavigationController controller) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Drawer(
      child: Column(
        children: [
          // رأس الدرج
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.8),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: colorScheme.onPrimary.withOpacity(0.2),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'welcome_back'.tr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimary.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      'teacher_name'.tr.isEmpty ? 'الأستاذ/ة محمد' : 'teacher_name'.tr, // سيتم تحديثها لاحقاً من بيانات المستخدم
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // قائمة الخيارات
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.grade,
                  title: 'grades'.tr,
                  onTap: () {
                    Get.back();
                    Get.to(() => const GradesPage());
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.psychology,
                  title: 'behavior'.tr,
                  onTap: () {
                    Get.back();
                    Get.to(() => const BehaviorPage());
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.event_note,
                  title: 'excuses'.tr,
                  onTap: () {
                    Get.back();
                    Get.to(() => const ExcusesPage());
                  },
                ),
                // _buildDrawerItem(
                //   context,
                //   icon: Icons.schedule,
                //   title: 'schedule'.tr,
                //   onTap: () {
                //     Get.back();
                //     Get.to(() => const SchedulePage());
                //   },
                // ),
                // _buildDrawerItem(
                //   context,
                //   icon: Icons.quiz,
                //   title: 'exams'.tr,
                //   onTap: () {
                //     Get.back();
                //     Get.to(() => const ExamsPage());
                //   },
                // ),
                const Divider(),
                
                // تبديل اللغة
                Obx(() => _buildDrawerItem(
                  context,
                  icon: Icons.language,
                  title: 'language'.tr,
                  subtitle: controller.currentLanguageName,
                  onTap: () {
                    controller.toggleLanguage();
                  },
                )),
                
                _buildDrawerItem(
                  context,
                  icon: Icons.settings,
                  title: 'settings'.tr,
                  onTap: () {
                    Get.back();
                    // TODO: إضافة صفحة الإعدادات
                  },
                ),
                
                const Divider(),
                
                _buildDrawerItem(
                  context,
                  icon: Icons.logout,
                  title: 'logout'.tr,
                  textColor: Colors.red,
                  onTap: () {
                    Get.back();
                    _showLogoutDialog(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: Icon(
        icon,
        color: textColor ?? colorScheme.onSurface.withOpacity(0.7),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: textColor ?? colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            )
          : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('logout'.tr),
        content: Text('logout_confirmation'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              // TODO: تنفيذ تسجيل الخروج
              Get.offAllNamed('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('logout'.tr),
          ),
        ],
      ),
    );
  }
}