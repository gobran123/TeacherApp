import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/students_controller.dart';
import '../../../data/models/student_model.dart';

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StudentsController());
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلاب'),
        actions: [
          IconButton(
            onPressed: () => _showAddStudentDialog(context, controller),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: controller.searchStudents,
              decoration: InputDecoration(
                hintText: 'البحث عن طالب...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        onPressed: controller.clearSearch,
                        icon: const Icon(Icons.clear),
                      )
                    : const SizedBox()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
          
          // قائمة الطلاب
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final students = controller.filteredStudents;
              
              if (students.isEmpty) {
          return  Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'لا يوجد طلاب',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'اضغط على + لإضافة طالب جديد',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    student.name.isNotEmpty ? student.name[0] : '؟',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(student.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('رقم الطالب: ${student.studentId}'),
                    if (student.parentPhone != null)
                      Text('جوال ولي الأمر: ${student.parentPhone}'),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                     PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('تعديل'),
                        ],
                      ),
                    ),
                     PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('حذف', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditStudentDialog(context, controller, student);
                    } else if (value == 'delete') {
                      _showDeleteConfirmation(context, controller, student);
                    }
                  },
                ),
                onTap: () => _showStudentDetails(context, student),
                  ),
                );
              },
            );
            }),
          ),
        ],
      ),
    );
  }

  void _showAddStudentDialog(BuildContext context, StudentsController controller) {
    final nameController = TextEditingController();
    final studentIdController = TextEditingController();
    final parentPhoneController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة طالب جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الطالب',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: studentIdController,
              decoration: const InputDecoration(
                labelText: 'رقم الطالب',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: parentPhoneController,
              decoration: const InputDecoration(
                labelText: 'جوال ولي الأمر',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && studentIdController.text.isNotEmpty) {
                controller.addStudent(
                  name: nameController.text,
                  studentId: studentIdController.text,
                  parentPhone: parentPhoneController.text.isEmpty ? null : parentPhoneController.text,
                );
                Get.back();
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditStudentDialog(BuildContext context, StudentsController controller, StudentModel student) {
    final nameController = TextEditingController(text: student.name);
    final studentIdController = TextEditingController(text: student.studentId);
    final parentPhoneController = TextEditingController(text: student.parentPhone ?? '');

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل بيانات الطالب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الطالب',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: studentIdController,
              decoration: const InputDecoration(
                labelText: 'رقم الطالب',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: parentPhoneController,
              decoration: const InputDecoration(
                labelText: 'جوال ولي الأمر',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && studentIdController.text.isNotEmpty) {
                // controller.updateStudent(student.id!, nameController.text, studentIdController.text, parentPhoneController.text);
                Get.back();
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, StudentsController controller, StudentModel student) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف الطالب "${student.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // controller.deleteStudent(student.id!);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showStudentDetails(BuildContext context, StudentModel student) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  radius: 30,
                  child: Text(
                    student.name.isNotEmpty ? student.name[0] : '؟',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'رقم الطالب: ${student.studentId}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (student.parentPhone != null) ...[
              Row(
                children: [
                  const Icon(Icons.phone, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text('جوال ولي الأمر: ${student.parentPhone}'),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.green),
                const SizedBox(width: 8),
                Text('تاريخ الإضافة: ${student.createdAt.toString().split(' ')[0]}'),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.toNamed('/attendance', arguments: student),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('الحضور'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.toNamed('/behavior', arguments: student),
                    icon: const Icon(Icons.star),
                    label: const Text('السلوكيات'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}