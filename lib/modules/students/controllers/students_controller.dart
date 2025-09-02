import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/student_model.dart';

class StudentsController extends GetxController {
  final RxList<StudentModel> students = <StudentModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  int currentClassId = 1;

  @override
  void onInit() {
    super.onInit();
    loadStudents();
  }

  Future<void> loadStudents() async {
    try {
      isLoading.value = true;
      
      // تحميل طلاب الفصل
      final studentsData = await dbHelper.getStudentsByClass(currentClassId);
      students.assignAll(studentsData);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الطلاب: $e');
      // البيانات الاحتياطية
      final sampleStudents = List.generate(25, (index) => StudentModel(
        id: index + 1,
        name: "طالب ${index + 1}",
        studentId: "STU${(index + 1).toString().padLeft(3, '0')}",
        classId: currentClassId,
        parentPhone: index % 3 == 0 ? "05${(50000000 + index).toString()}" : null,
        createdAt: DateTime.now(), className: '', department: '', nameEnglish: "nameEnglish", section: '', stage: '', studentCode: '',
      ));
      students.assignAll(sampleStudents);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addStudent({
    required String name,
    required String studentId,
    String? parentPhone,
  }) async {
    try {
      final newStudent = StudentModel(
        name: name,
        studentId: studentId,
        classId: currentClassId,
        parentPhone: parentPhone,
        createdAt: DateTime.now(),
         className: '', department: '', nameEnglish: "nameEnglish", section: '', stage: '', studentCode: '',
      );
      
      final id = await dbHelper.insertStudent(newStudent);
      final createdStudent = StudentModel(
        id: id,
        name: name,
        studentId: studentId,
        classId: currentClassId,
        parentPhone: parentPhone,
        createdAt: DateTime.now(),
         className: '', department: '', nameEnglish: "nameEnglish", section: '', stage: '', studentCode: '',
      );
      
      students.add(createdStudent);
      Get.snackbar(
        'نجح',
        'تم إضافة الطالب بنجاح',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في إضافة الطالب: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> updateStudent(StudentModel student) async {
    try {
      await dbHelper.updateStudent(student);
      final index = students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        students[index] = student;
      }
      Get.snackbar(
        'نجح',
        'تم تحديث بيانات الطالب',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحديث الطالب: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> deleteStudent(int studentId) async {
    try {
      await dbHelper.deleteStudent(studentId);
      students.removeWhere((student) => student.id == studentId);
      Get.snackbar(
        'نجح',
        'تم حذف الطالب',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في حذف الطالب: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  List<StudentModel> get filteredStudents {
    if (searchQuery.value.isEmpty) {
      return students;
    }
    return students.where((student) =>
        student.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
        student.studentId.toLowerCase().contains(searchQuery.value.toLowerCase())
    ).toList();
  }

  void searchStudents(String query) {
    searchQuery.value = query;
  }

  void filterStudents(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  void load(String className) {
    // تحديد الفصل المطلوب وتحميل طلابه
    loadStudents();
  }
}