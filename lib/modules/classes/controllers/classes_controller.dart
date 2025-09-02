import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/class_model.dart';

class ClassItem {
  final int? id;
  final String name;
  final String stage;
  final int studentsCount;
  
  ClassItem({
    this.id,
    required this.name,
    required this.stage,
    required this.studentsCount,
  });

  factory ClassItem.fromModel(ClassModel model) {
    return ClassItem(
      id: model.id,
      name: model.name,
      stage: model.stage,
      studentsCount: model.studentsCount,
    );
  }
}

class ClassesController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<ClassItem> items = <ClassItem>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    loadClasses();
  }
  
  Future<void> loadClasses() async {
    try {
      isLoading.value = true;
      
      final classes = await dbHelper.getAllClasses();
      items.clear();
      items.addAll(classes.map((c) => ClassItem.fromModel(c)));
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الفصول: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> addClass(String name, String stage, int studentsCount) async {
    try {
      final newClass = ClassModel(
        name: name,
        stage: stage,
        studentsCount: studentsCount,
        createdAt: DateTime.now(),
      );
      
      final id = await dbHelper.insertClass(newClass);
      items.add(ClassItem(
        id: id,
        name: name,
        stage: stage,
        studentsCount: studentsCount,
      ));
      
      Get.snackbar('تم', 'تم إضافة الفصل بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة الفصل: $e');
    }
  }
  
  Future<void> removeClass(int index) async {
    if (index >= 0 && index < items.length) {
      try {
        final classItem = items[index];
        if (classItem.id != null) {
          await dbHelper.deleteClass(classItem.id!);
          items.removeAt(index);
          Get.snackbar('تم', 'تم حذف الفصل بنجاح');
        }
      } catch (e) {
        Get.snackbar('خطأ', 'فشل في حذف الفصل: $e');
      }
    }
  }
}