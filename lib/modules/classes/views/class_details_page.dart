import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/section_header.dart';
import '../controllers/class_details_controller.dart';
import '../../students/controllers/students_controller.dart';
import '../../attendance/controllers/attendance_controller.dart';
import '../../assignments/controllers/assignments_controller.dart';
import '../../grades/controllers/grades_controller.dart';
import '../../students/views/students_page.dart';
import '../../attendance/views/attendance_page.dart';
import '../../assignments/views/assignments_page.dart';
import '../../grades/views/grades_page.dart';

class ClassDetailsPage extends StatelessWidget {
  final String className;
  const ClassDetailsPage({super.key, required this.className});

  /// Allow GetX route to construct with argument if not passed directly
  factory ClassDetailsPage.fromRoute() {
    final arg = Get.arguments as String? ?? 'فصل غير معروف';
    return ClassDetailsPage(className: arg);
  }

  @override
  Widget build(BuildContext context) {
    final studentsC = Get.put(StudentsController());
    final attendanceC = Get.put(AttendanceController());
    final assignmentsC = Get.put(AssignmentsController());
    final gradesC = Get.put(GradesController());

    studentsC.load(className);
    assignmentsC.load();
    Future.microtask(() {
      attendanceC.setup(studentsC.students.length);
      gradesC.load(studentsC.students.length);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(className),
      ),
      body: Column(
        children: [
          // حقل البحث المحسن
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'البحث عن طالب بالاسم...',
                prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
                suffixIcon: IconButton(
                  onPressed: () {
                    // مسح البحث
                    studentsC.clearSearch();
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              onChanged: (value) {
                studentsC.filterStudents(value);
              },
            ),
          ),
          // أزرار الوظائف الرئيسية المحسنة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // الصف الأول
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedActionCard(
                        context,
                        icon: Icons.people,
                        label: 'الطلاب',
                        subtitle: 'إدارة الطلاب',
                        color: Colors.blue,
                        onTap: () => Get.to(() => const StudentsPage()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildEnhancedActionCard(
                        context,
                        icon: Icons.check_circle,
                        label: 'الحضور',
                        subtitle: 'تسجيل الحضور',
                        color: Colors.green,
                        onTap: () => Get.to(() => const AttendancePage()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // الصف الثاني
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedActionCard(
                        context,
                        icon: Icons.assignment,
                        label: 'الواجبات',
                        subtitle: 'إدارة المهام',
                        color: Colors.purple,
                        onTap: () => Get.to(() => const AssignmentsPage()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildEnhancedActionCard(
                        context,
                        icon: Icons.grade,
                        label: 'الدرجات',
                        subtitle: 'كشوف النقاط',
                        color: Colors.orange,
                        onTap: () => Get.to(() => const GradesPage()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // عرض المحتوى الافتراضي - قائمة الطلاب
          Expanded(
            child: _StudentsTab(studentsC: studentsC),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentsTab extends StatelessWidget {
  final StudentsController studentsC;
  const _StudentsTab({required this.studentsC});
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Obx(() => Column(
            children: [
              const SectionHeader(
                  title: 'قائمة الطلاب',
                  icon: Icons.people,
                  color: Colors.blue),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: studentsC.students.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(studentsC.students[i].name),
                    trailing: IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.more_horiz),
                    ),
                  ),
                ),
              ),
            ],
          )),
    );
  }
}