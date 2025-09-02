import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/excuses_controller.dart';
import '../../../data/models/excuse_model.dart';
import 'package:badges/badges.dart' as badges;
class ExcusesPage extends StatelessWidget {
  const ExcusesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExcusesController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الأعذار'),
        actions: [
         Obx(() => badges.Badge(
                badgeContent: Text(
                  '${controller.getPendingExcuses().length}',
                  style: const TextStyle(color: Colors.white),
                ),
                child: const Icon(Icons.notification_important),
              )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.excuses.isEmpty) {
          return  Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'لا توجد أعذار',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.excuses.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final excuse = controller.excuses[index];
            return _ExcuseCard(
              excuse: excuse,
              onStatusUpdate: (status, notes) {
                controller.updateExcuseStatus(excuse.id!, status, notes);
              },
            );
          },
        );
      }),
    );
  }
}

class _ExcuseCard extends StatelessWidget {
  final ExcuseModel excuse;
  final Function(ExcuseStatus, String?) onStatusUpdate;

  const _ExcuseCard({
    required this.excuse,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExcusesController>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person, size: 20),
                const SizedBox(width: 8),
                Text(
                  'طالب رقم ${excuse.studentId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: controller.getStatusColor(excuse.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    controller.getStatusText(excuse.status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            Text(
              'تاريخ الغياب: ${excuse.date.day}/${excuse.date.month}/${excuse.date.year}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            
            Text('سبب الغياب:', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(excuse.reason),
            
            if (excuse.attachmentUrl != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.attachment, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'يحتوي على مرفق',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],

            if (excuse.teacherNotes != null && excuse.teacherNotes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ملاحظات المعلم:',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(excuse.teacherNotes!),
                  ],
                ),
              ),
            ],

            if (excuse.status == ExcuseStatus.pending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showResponseDialog(context, true),
                      icon: const Icon(Icons.check),
                      label: const Text('قبول'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showResponseDialog(context, false),
                      icon: const Icon(Icons.close),
                      label: const Text('رفض'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),
            Text(
              'تم التقديم: ${excuse.createdAt.day}/${excuse.createdAt.month}/${excuse.createdAt.year}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResponseDialog(BuildContext context, bool isApprove) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isApprove ? 'قبول العذر' : 'رفض العذر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isApprove 
                ? 'هل تريد قبول هذا العذر؟'
                : 'هل تريد رفض هذا العذر؟',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختيارية)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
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
              onStatusUpdate(
                isApprove ? ExcuseStatus.approved : ExcuseStatus.rejected,
                notesController.text.isNotEmpty ? notesController.text : null,
              );
              Get.back();
            },
            child: Text(isApprove ? 'قبول' : 'رفض'),
          ),
        ],
      ),
    );
  }
}