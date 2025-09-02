import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/widgets/modern_section_header.dart';
import '../../../shared/widgets/modern_stat_card.dart';
import '../controllers/dashboard_controller.dart';
import '../../main_navigation/controllers/main_navigation_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text('dashboard'.tr),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: عرض الإشعارات
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(context, colorScheme),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رسالة الترحيب
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withOpacity(0.1),
                    colorScheme.secondary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.person,
                      color: colorScheme.onPrimary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'welcome_back'.tr,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        Text(
                          'teacher_name'.tr,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // إحصائيات سريعة
            ModernSectionHeader(
              title: 'quick_stats'.tr,
              subtitle: 'today_overview'.tr,
              icon: Icons.dashboard,
            ),
            const SizedBox(height: 16),
            
            // بطاقات الإحصائيات
            Obx(() => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                ModernStatCard(
                  title: 'total_students'.tr,
                  value: controller.totalStudents.value.toString(),
                  icon: Icons.people,
                  color: colorScheme.primary,
                  subtitle: 'in_all_classes'.tr,
                  onTap: () {
                    // التبديل إلى تبويب الفصول
                    try {
                      final mainController = Get.find<MainNavigationController>();
                      mainController.changeTab(1);
                    } catch (e) {
                      Get.toNamed(Routes.classes);
                    }
                  },
                  isLoading: controller.isLoading.value,
                ),
                ModernStatCard(
                  title: 'attendance_today'.tr,
                  value: '${controller.todayAttendance.value}%',
                  icon: Icons.check_circle,
                  color: Colors.green,
                  subtitle: 'attendance_rate'.tr,
                  onTap: () {
                    // التبديل إلى تبويب الحضور
                    try {
                      final mainController = Get.find<MainNavigationController>();
                      mainController.changeTab(2);
                    } catch (e) {
                      Get.toNamed(Routes.attendance);
                    }
                  },
                  isLoading: controller.isLoading.value,
                ),
                ModernStatCard(
                  title: 'assignments'.tr,
                  value: controller.pendingAssignments.value.toString(),
                  icon: Icons.assignment,
                  color: Colors.orange,
                  subtitle: 'new_assignments'.tr,
                  onTap: () {
                    // التبديل إلى تبويب الواجبات
                    try {
                      final mainController = Get.find<MainNavigationController>();
                      mainController.changeTab(3);
                    } catch (e) {
                      Get.toNamed(Routes.assignments);
                    }
                  },
                  isLoading: controller.isLoading.value,
                ),
                ModernStatCard(
                  title: 'exams'.tr,
                  value: '3',
                  icon: Icons.quiz,
                  color: Colors.purple,
                  subtitle: 'upcoming_exams'.tr,
                  onTap: () {
                    Get.toNamed(Routes.exams);
                  },
                  isLoading: controller.isLoading.value,
                ),
              ],
            )),
            
            const SizedBox(height: 24),
            
            // الفصول
            ModernSectionHeader(
              title: 'classes'.tr,
              subtitle: 'quick_class_access'.tr,
              icon: Icons.class_,
              onMorePressed: () {
                // التبديل إلى تبويب الفصول
                try {
                  final mainController = Get.find<MainNavigationController>();
                  mainController.changeTab(1);
                } catch (e) {
                  Get.toNamed(Routes.classes);
                }
              },
            ),
            const SizedBox(height: 16),
            
            // Obx(() => SizedBox(
            //   height: 120,
            //   child: ListView.builder(
            //     scrollDirection: Axis.horizontal,
            //     itemCount: controller.classes.length,
            //     itemBuilder: (context, index) {
            //       final className = controller.classes[index];
            //       return Container(
            //         width: 200,
            //         margin: const EdgeInsets.only(right: 12),
            //         child: Card(
            //           child: InkWell(
            //             onTap: () => controller.selectClass(className),
            //             borderRadius: BorderRadius.circular(20),
            //             child: Container(
            //               padding: const EdgeInsets.all(16),
            //               decoration: BoxDecoration(
            //                 borderRadius: BorderRadius.circular(20),
            //                 gradient: LinearGradient(
            //                   begin: Alignment.topLeft,
            //                   end: Alignment.bottomRight,
            //                   colors: [
            //                     _getClassColor(index).withOpacity(0.2),
            //                     _getClassColor(index).withOpacity(0.1),
            //                   ],
            //                 ),
            //               ),
            //               child: Column(
            //                 crossAxisAlignment: CrossAxisAlignment.start,
            //                 children: [
            //                   Row(
            //                     children: [
            //                       Container(
            //                         padding: const EdgeInsets.all(8),
            //                         decoration: BoxDecoration(
            //                           color: _getClassColor(index).withOpacity(0.2),
            //                           borderRadius: BorderRadius.circular(10),
            //                         ),
            //                         child: Icon(
            //                           Icons.school,
            //                           color: _getClassColor(index),
            //                           size: 20,
            //                         ),
            //                       ),
            //                       const Spacer(),
            //                       Text(
            //                         '${25 + index * 3}',
            //                         style: Theme.of(context).textTheme.bodySmall?.copyWith(
            //                           color: colorScheme.onSurface.withOpacity(0.6),
            //                         ),
            //                       ),
            //                     ],
            //                   ),
            //                   const Spacer(),
            //                   Text(
            //                     className,
            //                     style: Theme.of(context).textTheme.titleMedium?.copyWith(
            //                       fontWeight: FontWeight.bold,
            //                       color: colorScheme.onSurface,
            //                     ),
            //                   ),
            //                   Text(
            //                     'student'.tr,
            //                     style: Theme.of(context).textTheme.bodySmall?.copyWith(
            //                       color: colorScheme.onSurface.withOpacity(0.6),
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           ),
            //         ),
            //       );
            //     },
            //   ),
            // )),
            
            const SizedBox(height: 24),
            
            // الجدول الدراسي
            ModernSectionHeader(
              title: 'الجدول الدراسي',
              subtitle: 'جدول الحصص الأسبوعي',
              icon: Icons.schedule,
            ),
            const SizedBox(height: 16),
            
            _buildWeeklySchedule(context, colorScheme),
            
            const SizedBox(height: 24),
            
            // إجراءات سريعة
            ModernSectionHeader(
              title: 'quick_actions'.tr,
              subtitle: 'most_used_tools'.tr,
              icon: Icons.speed,
            ),
            const SizedBox(height: 16),
            
            // Row(
            //   children: [
            //     Expanded(
            //       child: ElevatedButton.icon(
            //         onPressed: () => Get.toNamed(Routes.grades),
            //         icon: const Icon(Icons.grade),
            //         label: const Text('إدخال الدرجات'),
            //         style: ElevatedButton.styleFrom(
            //           padding: const EdgeInsets.symmetric(vertical: 16),
            //         ),
            //       ),
            //     ),
            //     const SizedBox(width: 12),
            //     // Expanded(
            //     //   child: OutlinedButton.icon(
            //     //     onPressed: () => Get.toNamed(Routes.behavior),
            //     //     icon: const Icon(Icons.psychology),
            //     //     label: const Text('تسجيل السلوك'),
            //     //     style: OutlinedButton.styleFrom(
            //     //       padding: const EdgeInsets.symmetric(vertical: 16),
            //     //     ),
            //     //   ),
            //     // ),
            //   ],
            // ),
            
            const SizedBox(height: 12),
            
            // زر رفع جدول الامتحانات
            // SizedBox(
            //   width: double.infinity,
            //   child: OutlinedButton.icon(
            //     onPressed: () => _showExamScheduleUpload(context),
            //     icon: const Icon(Icons.upload_file),
            //     // label: const Text('رفع جدول الامتحانات'),
            //     style: OutlinedButton.styleFrom(
            //       padding: const EdgeInsets.symmetric(vertical: 16),
            //       foregroundColor: Colors.orange,
            //       side: const BorderSide(color: Colors.orange),
            //     ),
            //   ),
            // ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklySchedule(BuildContext context, ColorScheme colorScheme) {
    final days = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'];
    final periods = ['الأولى', 'الثانية', 'الثالثة', 'الرابعة', 'الخامسة', 'السادسة', 'السابعة'];
    final subjects = ['الرياضيات', 'العربية', 'الإنجليزية', 'العلوم', 'التاريخ', 'الجغرافيا', 'التربية'];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // رأس الجدول
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 80),
                ...periods.map((period) => Expanded(
                      child: Text(
                        period,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: colorScheme.primary,
                        ),
                      ),
                    )),
              ],
            ),
          ),
          // صفوف الأيام
          ...days.asMap().entries.map((entry) {
            final dayIndex = entry.key;
            final day = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: colorScheme.outline.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  ...List.generate(7, (periodIndex) {
                    final subject = subjects[periodIndex % subjects.length];
                    final color = _getClassColor(periodIndex);
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Text(
                          subject,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _showExamScheduleUpload(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رفع جدول الامتحانات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // const Text('يمكنك رفع جدول الامتحانات من خلال الطرق التالية:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.upload_file, color: Colors.blue),
              title: const Text('رفع من ملف'),
              subtitle: const Text('Excel, PDF, أو صورة'),
              onTap: () {
                Get.back();
                _uploadExamScheduleFile();
              },
            ),
            // ListTile(
            //   leading: const Icon(Icons.edit, color: Colors.green),
            //   title: const Text('إدخال يدوي'),
            //   subtitle: const Text('إضافة الامتحانات يدوياً'),
            //   onTap: () {
            //     Get.back();
            //     // _addExamManually();
            //   },
            // ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _uploadExamScheduleFile() {
    // TODO: تطبيق رفع الملف
    Get.snackbar(
      'قريباً',
      'ميزة رفع الملفات ستكون متاحة قريباً',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }

  // void _addExamManually() {
  //   // TODO: فتح صفحة إضافة الامتحانات يدوياً
  //   Get.snackbar(
  //     'قريباً',
  //     'صفحة إضافة الامتحانات ستكون متاحة قريباً',
  //     backgroundColor: Colors.blue,
  //     colorText: Colors.white,
  //   );
  // }

  Widget _buildDrawer(BuildContext context, ColorScheme colorScheme) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // رأس الـ Drawer
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.8),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'الأستاذ/ة أحمد محمد',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'مدرس رياضيات',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // لوحة التحكم
          ListTile(
            leading: Icon(Icons.dashboard, color: colorScheme.primary),
            title: const Text('لوحة التحكم'),
            selected: true,
            selectedTileColor: colorScheme.primary.withOpacity(0.1),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          
          // الفصول
          ListTile(
            leading: Icon(Icons.school, color: Colors.blue),
            title: const Text('الفصول الدراسية'),
            onTap: () {
              Navigator.pop(context);
              try {
                final mainController = Get.find<MainNavigationController>();
                mainController.changeTab(1);
              } catch (e) {
                Get.toNamed(Routes.classes);
              }
            },
          ),
          
          // الطلاب
          ListTile(
            leading: Icon(Icons.people, color: Colors.green),
            title: const Text('الطلاب'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/students');
            },
          ),
          
          // الحضور والغياب
          ListTile(
            leading: Icon(Icons.fact_check, color: Colors.orange),
            title: const Text('الحضور والغياب'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/attendance');
            },
          ),
          
          // الواجبات
          ListTile(
            leading: Icon(Icons.assignment, color: Colors.purple),
            title: const Text('الواجبات'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/assignments');
            },
          ),
          
          // الدرجات
          ListTile(
            leading: Icon(Icons.grade, color: Colors.red),
            title: const Text('الدرجات'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/grades');
            },
          ),
          
          // السلوك
          ListTile(
            leading: Icon(Icons.psychology, color: Colors.indigo),
            title: const Text('متابعة السلوك'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/behavior');
            },
          ),
          
          // الرسائل
          ListTile(
            leading: Icon(Icons.message, color: Colors.teal),
            title: const Text('الرسائل'),
            onTap: () {
              Navigator.pop(context);
              try {
                final mainController = Get.find<MainNavigationController>();
                mainController.changeTab(2);
              } catch (e) {
                Get.toNamed(Routes.messaging);
              }
            },
          ),
          
          const Divider(),
          
          // الجدول الدراسي
          ListTile(
            leading: Icon(Icons.schedule, color: Colors.brown),
            title: const Text('الجدول الدراسي'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/schedule');
            },
          ),
          
          // جدول الامتحانات
          ListTile(
            leading: Icon(Icons.quiz, color: Colors.purple),
            title: const Text('جدول الامتحانات'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/exams');
            },
          ),
          
          // التقارير
          ListTile(
            leading: Icon(Icons.analytics, color: Colors.pink),
            title: const Text('التقارير'),
            onTap: () {
              Navigator.pop(context);
              Get.snackbar('التقارير', 'عرض التقارير والإحصائيات');
            },
          ),
          
          // الإعدادات
          ListTile(
            leading: Icon(Icons.settings, color: Colors.grey[600]),
            title: const Text('الإعدادات'),
            onTap: () {
              Navigator.pop(context);
              _showSettingsDialog(context);
            },
          ),
          
          const Divider(),
          
          // تسجيل الخروج
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: const Text('تسجيل الخروج'),
            onTap: () {
              Navigator.pop(context);
              _showLogoutDialog(context);
            },
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الإعدادات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('تغيير اللغة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Get.back();
                _showLanguageDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('المظهر الداكن'),
              trailing: Switch(
                value: Get.isDarkMode,
                onChanged: (value) {
                  Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                  Get.back();
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('الإشعارات'),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  Get.snackbar(
                    'الإشعارات',
                    value ? 'تم تفعيل الإشعارات' : 'تم إيقاف الإشعارات',
                    backgroundColor: value ? Colors.green : Colors.orange,
                    colorText: Colors.white,
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر اللغة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇸🇦'),
              title: const Text('العربية'),
              trailing: Get.locale?.languageCode == 'ar' 
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                Get.updateLocale(const Locale('ar'));
                Get.back();
                Get.snackbar('اللغة', 'تم تغيير اللغة إلى العربية');
              },
            ),
            ListTile(
              leading: const Text('🇺🇸'),
              title: const Text('English'),
              trailing: Get.locale?.languageCode == 'en' 
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                Get.updateLocale(const Locale('en'));
                Get.back();
                Get.snackbar('Language', 'Language changed to English');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'تسجيل الخروج',
                'تم تسجيل الخروج بنجاح',
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
              // TODO: تطبيق تسجيل الخروج الفعلي
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Color _getClassColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
    ];
    return colors[index % colors.length];
  }
}