import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../controllers/classes_controller.dart';

class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ClassesController());
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('الفصول')),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: c.items.length,
          itemBuilder: (context, index) {
            final item = c.items[index];
            return GestureDetector(
              onTap: () =>
                  Get.toNamed(Routes.classDetails, arguments: item.name),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.class_, size: 48, color: cs.primary),
                      const SizedBox(height: 10),
                      Text(item.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('المرحلة: ${item.stage}',
                          style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 6),
                      Text('الطلاب: ${item.studentsCount}',
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.snackbar('إضافة', 'هنا نضيف فصل جديد'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
