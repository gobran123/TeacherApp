import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/behavior_controller.dart';
import '../../../data/models/behavior_model.dart';

class BehaviorPage extends StatelessWidget {
  const BehaviorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BehaviorController());
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تتبع السلوكيات'),
        actions: [
          IconButton(
            onPressed: () => _showAddBehaviorDialog(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.behaviors.isEmpty) {
          return  Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.psychology_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'لا توجد سلوكيات مسجلة',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'اضغط + لإضافة سلوك جديد',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.behaviors.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final behavior = controller.behaviors[index];
            return _BehaviorCard(behavior: behavior);
          },
        );
      }),
    );
  }

  void _showAddBehaviorDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final pointsController = TextEditingController(text: '5');
    BehaviorType selectedType = BehaviorType.positive;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة سلوك جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // نوع السلوك
              DropdownButtonFormField<BehaviorType>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'نوع السلوك'),
                items: const [
                  DropdownMenuItem(value: BehaviorType.positive, child: Text('إيجابي')),
                  DropdownMenuItem(value: BehaviorType.negative, child: Text('سلبي')),
                  DropdownMenuItem(value: BehaviorType.warning, child: Text('إنذار')),
                  DropdownMenuItem(value: BehaviorType.pledge, child: Text('تعهد')),
                ],
                onChanged: (value) => selectedType = value!,
              ),
              const SizedBox(height: 16),

              // العنوان
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'العنوان'),
              ),
              const SizedBox(height: 16),

              // الوصف
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // النقاط
              TextFormField(
                controller: pointsController,
                decoration: const InputDecoration(labelText: 'النقاط'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                Get.find<BehaviorController>().addBehavior(
                  studentId: 1, // سيتم تحديثه حسب الطالب المحدد
                  classId: 1, // سيتم تحديثه حسب الفصل المحدد
                  type: selectedType,
                  title: titleController.text,
                  description: descriptionController.text,
                  points: int.tryParse(pointsController.text) ?? 0,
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
}

class _BehaviorCard extends StatelessWidget {
  final BehaviorModel behavior;

  const _BehaviorCard({required this.behavior});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPositive = behavior.type == BehaviorType.positive;
    final color = isPositive ? Colors.green : Colors.red;
    final icon = _getIconForType(behavior.type);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        behavior.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        behavior.description,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${behavior.points > 0 ? '+' : ''}${behavior.points}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (behavior.notes != null && behavior.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                behavior.notes!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'التاريخ: ${behavior.date.day}/${behavior.date.month}/${behavior.date.year}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(BehaviorType type) {
    switch (type) {
      case BehaviorType.positive:
        return Icons.thumb_up;
      case BehaviorType.negative:
        return Icons.thumb_down;
      case BehaviorType.warning:
        return Icons.warning;
      case BehaviorType.pledge:
        return Icons.handshake;
         default:
      return Icons.help; // أيقونة افتراضية (Default)
    }
    
  }
}