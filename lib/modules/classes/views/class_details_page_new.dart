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
          // حقل البحث
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث عن طالب...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                // TODO: تطبيق البحث
                studentsC.filterStudents(value);
              },
            ),
          ),
          // أزرار الوظائف الرئيسية
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildIconButton(
                  context,
                  icon: Icons.people,
                  label: 'الطلاب',
                  color: Colors.blue,
                  onTap: () => Get.to(() => const StudentsPage()),
                ),
                _buildIconButton(
                  context,
                  icon: Icons.checklist,
                  label: 'الحضور',
                  color: Colors.green,
                  onTap: () => Get.to(() => const AttendancePage()),
                ),
                _buildIconButton(
                  context,
                  icon: Icons.assignment,
                  label: 'الواجبات',
                  color: Colors.purple,
                  onTap: () => Get.to(() => const AssignmentsPage()),
                ),
                _buildIconButton(
                  context,
                  icon: Icons.grade,
                  label: 'الدرجات',
                  color: Colors.orange,
                  onTap: () => Get.to(() => const GradesPage()),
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

  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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