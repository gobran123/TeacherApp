import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/attendance_controller.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AttendanceController());
    
    // تهيئة البيانات للطلاب
    controller.setup(25); // 25 طالب افتراضياً

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الحضور'),
        actions: [
          Obx(() => TextButton(
            onPressed: controller.attendance.isEmpty ? null : () {
              controller.saveAttendance();
            },
            child: const Text('حفظ'),
          )),
        ],
      ),
      body: Column(
        children: [
          // معلومات اليوم
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('تاريخ اليوم', style: TextStyle(fontWeight: FontWeight.bold)),
                        Obx(() => Text(controller.currentDate.value)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('إجمالي الطلاب', style: TextStyle(fontWeight: FontWeight.bold)),
                        Obx(() => Text('${controller.attendance.length}')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(height: 4),
                            Obx(() => Text('حاضر: ${controller.presentCount}')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.cancel, color: Colors.red),
                            const SizedBox(height: 4),
                            Obx(() => Text('غائب: ${controller.absentCount}')),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.markAll(true),
                        icon: const Icon(Icons.check_circle),
                        label: const Text('تحديد الكل حاضر'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.markAll(false),
                        icon: const Icon(Icons.cancel),
                        label: const Text('تحديد الكل غائب'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // قائمة الطلاب
          Expanded(
            child: Obx(() => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.attendance.length,
              itemBuilder: (context, index) {
                final isPresent = controller.attendance[index];
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPresent ? Colors.green : Colors.red,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text('طالب ${index + 1}'),
                    subtitle: Text(
                      isPresent ? 'حاضر' : 'غائب',
                      style: TextStyle(
                        color: isPresent ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => controller.mark(index, true),
                          icon: Icon(
                            Icons.check_circle,
                            color: isPresent ? Colors.green : Colors.grey,
                          ),
                        ),
                        IconButton(
                          onPressed: () => controller.mark(index, false),
                          icon: Icon(
                            Icons.cancel,
                            color: !isPresent ? Colors.red : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _showStudentOptions(context, controller, index),
                  ),
                );
              },
            )),
          ),
        ],
      ),
    );
  }

  void _showStudentOptions(BuildContext context, AttendanceController controller, int index) {
    final student = 'طالب ${index + 1}';
    final isPresent = controller.attendance[index];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(
                        isPresent ? 'حاضر' : 'غائب',
                        style: TextStyle(
                          color: isPresent ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      controller.mark(index, true);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('حاضر'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPresent ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      controller.mark(index, false);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('غائب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !isPresent ? Colors.red : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _showLateDialog(context, controller, index);
              },
              icon: const Icon(Icons.access_time),
              label: const Text('تأخير'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLateDialog(BuildContext context, AttendanceController controller, int index) {
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تسجيل تأخير - طالب ${index + 1}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('سبب التأخير:'),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'اكتب سبب التأخير...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.mark(index, true); // تسجيل كحاضر مع تأخير
              // يمكن إضافة منطق حفظ سبب التأخير هنا
              Navigator.pop(context);
              Get.snackbar(
                'تم التسجيل',
                'تم تسجيل تأخير الطالب ${index + 1}',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}