import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/grade_model.dart';

class GradesController extends GetxController {
  final RxList<GradeModel> grades = <GradeModel>[].obs;
  final RxList<GradeModel> filteredGrades = <GradeModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedSubject = RxString('');
  final RxInt selectedStudentId = RxInt(0);
  int currentClassId = 1;

  get gradeType => null;

  get semesterType => null;

  get subjectCode => null;

  @override
  void onInit() {
    super.onInit();
    loadGrades();
  }

  Future<void> loadGrades() async {
    try {
      isLoading.value = true;

      // تحميل الدرجات من قاعدة البيانات
      final gradesData = await dbHelper.getGradesByClass(currentClassId);
      grades.assignAll(gradesData);

      if (grades.isEmpty) {
        // إنشاء بيانات تجريبية
        await _createSampleGrades();
      }

      filterGrades();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الدرجات: $e');
      await _createSampleGrades();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _createSampleGrades() async {
    final subjects = [
      'الرياضيات',
      'العلوم',
      'اللغة العربية',
      'اللغة الإنجليزية'
    ];
    final sampleGrades = <GradeModel>[];

    for (int studentId = 1; studentId <= 25; studentId++) {
      for (String subject in subjects) {
        final grade = GradeModel(
          id: sampleGrades.length + 1,
          studentId: studentId,
          classId: currentClassId,
          subject: subject,
          grade: 70 + (studentId + subject.length) % 30,
          maxGrade: 100,
          notes: studentId % 5 == 0 ? 'أداء ممتاز' : null,
          createdAt: DateTime.now(),
          subjectCode: subjectCode, // أضف هذا
          // gradeType: gradeType, // أضف هذا
          // semesterType: semesterType, // أضف هذا
          gradeDate: DateTime.now(),
        );
        sampleGrades.add(grade);
      }
    }
    grades.assignAll(sampleGrades);
  }

  Future<void> addGrade({
    required int studentId,
    required String subject,
    required double grade,
    required double maxGrade,
    String? notes,
  }) async {
    try {
      final newGrade = GradeModel(
        studentId: studentId,
        classId: currentClassId,
        subject: subject,
        grade: grade,
        maxGrade: maxGrade,
        notes: notes,
        createdAt: DateTime.now(),
        subjectCode: subjectCode, // أضف هذا
        // gradeType: gradeType, // أضف هذا
        // semesterType: semesterType, // أضف هذا
        gradeDate: DateTime.now(),
      );

      final id = await dbHelper.insertGrade(newGrade);
      final createdGrade = GradeModel(
        id: id,
        studentId: studentId,
        classId: currentClassId,
        subject: subject,
        grade: grade,
        maxGrade: maxGrade,
        notes: notes,
        createdAt: DateTime.now(),
        subjectCode: subjectCode, 
        // gradeType: gradeType, 
        // semesterType: semesterType, 
        gradeDate: DateTime.now(),
      );

      grades.add(createdGrade);
      filterGrades();

      Get.snackbar(
        'نجح',
        'تم إضافة الدرجة بنجاح',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في إضافة الدرجة: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> updateGrade(
      int gradeId, double newGrade, double newMaxGrade, String? notes) async {
    try {
      final index = grades.indexWhere((g) => g.id == gradeId);
      if (index != -1) {
        final updatedGrade = GradeModel(
          id: gradeId,
          studentId: grades[index].studentId,
          classId: grades[index].classId,
          subject: grades[index].subject,
          grade: newGrade,
          maxGrade: newMaxGrade,
          notes: notes,
          createdAt: grades[index].createdAt,
          gradeDate: grades[index].gradeDate, // أو DateTime.now()
          subjectCode: grades[index].subjectCode, 
          // gradeType: grades[index].gradeType, 
          // semesterType: grades[index].semesterType, 
        );

        // await dbHelper.updateGrade(updatedGrade);
        grades[index] = updatedGrade;
        filterGrades();

        Get.snackbar(
          'نجح',
          'تم تحديث الدرجة بنجاح',
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
        );
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحديث الدرجة: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> deleteGrade(int gradeId) async {
    try {
      // await dbHelper.deleteGrade(gradeId);
      grades.removeWhere((grade) => grade.id == gradeId);
      filterGrades();

      Get.snackbar(
        'نجح',
        'تم حذف الدرجة',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في حذف الدرجة: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  void filterGrades() {
    var filtered = grades.where((grade) => true);

    if (selectedSubject.value.isNotEmpty) {
      filtered =
          filtered.where((grade) => grade.subject == selectedSubject.value);
    }

    if (selectedStudentId.value > 0) {
      filtered =
          filtered.where((grade) => grade.studentId == selectedStudentId.value);
    }

    filteredGrades.assignAll(filtered.toList());
  }

  void clearFilters() {
    selectedSubject.value = '';
    selectedStudentId.value = 0;
    filterGrades();
  }

  // إحصائيات
  double get averageGrade {
    if (filteredGrades.isEmpty) return 0.0;
    final total = filteredGrades.fold(0.0, (sum, grade) => sum + grade.grade);
    return total / filteredGrades.length;
  }

  double get highestGrade {
    if (filteredGrades.isEmpty) return 0.0;
    return filteredGrades.map((g) => g.grade).reduce((a, b) => a > b ? a : b);
  }

  double get lowestGrade {
    if (filteredGrades.isEmpty) return 0.0;
    return filteredGrades.map((g) => g.grade).reduce((a, b) => a < b ? a : b);
  }

  List<String> get availableSubjects {
    return grades.map((g) => g.subject).toSet().toList();
  }

  List<int> get availableStudentIds {
    return grades.map((g) => g.studentId).toSet().toList();
  }

  void load(int studentsCount) {
    // تحميل الدرجات لعدد معين من الطلاب
    loadGrades();
  }
}
