import 'package:get/get.dart';
import '../../../data/models/assignment_model.dart';

class AssignmentsController extends GetxController {
  final RxList<AssignmentModel> assignments = <AssignmentModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void load() {
    isLoading.value = true;
    
    // محاكاة تحميل الواجبات من قاعدة البيانات
    Future.delayed(const Duration(milliseconds: 300), () {
      assignments.value = [
        AssignmentModel(
          id: 1,
          title: 'واجب الرياضيات - الجبر',
          description: 'حل المعادلات من 1 إلى 20',
          classId: 1,
          dueDate: DateTime(2024, 12, 30),
          createdAt: DateTime.now(),
        ),
        AssignmentModel(
          id: 2,
          title: 'بحث التاريخ الإسلامي',
          description: 'كتابة بحث عن الدولة الأموية',
          classId: 1,
          dueDate: DateTime(2024, 12, 28),
          createdAt: DateTime.now(),
        ),
        AssignmentModel(
          id: 3,
          title: 'تمارين اللغة العربية',
          description: 'حل تمارين النحو والصرف',
          classId: 1,
          dueDate: DateTime(2024, 12, 25),
          createdAt: DateTime.now(),
        ),
      ];
      isLoading.value = false;
    });
  }

  void addAssignment(String title, String description, DateTime dueDate) {
    if (title.trim().isEmpty) return;
    
    final newAssignment = AssignmentModel(
      id: assignments.length + 1,
      title: title.trim(),
      description: description.trim().isEmpty ? null : description.trim(),
      classId: 1, // افتراضي
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    
    assignments.add(newAssignment);
    Get.snackbar('تم', 'تم إضافة الواجب بنجاح');
  }

  void removeAssignment(int index) {
    if (index >= 0 && index < assignments.length) {
      assignments.removeAt(index);
      Get.snackbar('تم', 'تم حذف الواجب بنجاح');
    }
  }

  void updateAssignment(int index, String title, String description, DateTime dueDate) {
    if (index >= 0 && index < assignments.length) {
      final updatedAssignment = AssignmentModel(
        id: assignments[index].id,
        title: title.trim(),
        description: description.trim().isEmpty ? null : description.trim(),
        classId: assignments[index].classId,
        dueDate: dueDate,
        createdAt: assignments[index].createdAt,
      );
      
      assignments[index] = updatedAssignment;
      Get.snackbar('تم', 'تم تحديث الواجب بنجاح');
    }
  }
}