import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/behavior_model.dart';

class BehaviorController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<BehaviorModel> behaviors = <BehaviorModel>[].obs;
  final RxInt selectedStudentId = 0.obs;

  Future<void> loadBehaviorsByStudent(int studentId) async {
    try {
      isLoading.value = true;
      selectedStudentId.value = studentId;
      
      final behaviorsList = await dbHelper.getBehaviorsByStudent(studentId);
      behaviors.assignAll(behaviorsList);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل السلوكيات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addBehavior({
    required int studentId,
    required int classId,
    required BehaviorType type,
    required String title,
    required String description,
    required int points,
    String? notes,
  }) async {
    try {
      final newBehavior = BehaviorModel(
        studentId: studentId,
        classId: classId,
        type: type,
        title: title,
        description: description,
        points: points,
        date: DateTime.now(),
        notes: notes,
        createdAt: DateTime.now(), teacherId: '',
      );

      final id = await dbHelper.insertBehavior(newBehavior);
      final createdBehavior = BehaviorModel(
        id: id,
        studentId: newBehavior.studentId,
        classId: newBehavior.classId,
        type: newBehavior.type,
        title: newBehavior.title,
        description: newBehavior.description,
        points: newBehavior.points,
        date: newBehavior.date,
        notes: newBehavior.notes,
        createdAt: newBehavior.createdAt, teacherId: '',
      );

      if (selectedStudentId.value == studentId) {
        behaviors.insert(0, createdBehavior);
      }

      Get.snackbar('تم', 'تم إضافة السلوك بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة السلوك: $e');
    }
  }

  int getTotalPoints(int studentId) {
    return behaviors
        .where((b) => b.studentId == studentId)
        .fold(0, (total, behavior) => total + behavior.points);
  }

  List<BehaviorModel> getPositiveBehaviors(int studentId) {
    return behaviors
        .where((b) => b.studentId == studentId && b.type == BehaviorType.positive)
        .toList();
  }

  List<BehaviorModel> getNegativeBehaviors(int studentId) {
    return behaviors
        .where((b) => b.studentId == studentId && b.type == BehaviorType.negative)
        .toList();
  }
}