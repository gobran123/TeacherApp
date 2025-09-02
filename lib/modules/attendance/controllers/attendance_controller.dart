import 'package:get/get.dart';

class AttendanceController extends GetxController {
  final RxList<bool> attendance = <bool>[].obs;
  final RxBool isLoading = false.obs;
  final RxString currentDate = ''.obs;

  void setup(int totalStudents) {
    attendance.value = List.generate(totalStudents, (_) => false);
    currentDate.value = DateTime.now().toString().split(' ')[0];
  }

  void mark(int index, bool value) {
    if (index >= 0 && index < attendance.length) {
      attendance[index] = value;
    }
  }

  void markAll(bool value) {
    for (int i = 0; i < attendance.length; i++) {
      attendance[i] = value;
    }
  }

  int get presentCount => attendance.where((present) => present).length;
  int get absentCount => attendance.length - presentCount;

  void saveAttendance() {
    // هنا سيتم حفظ البيانات في قاعدة البيانات
    Get.snackbar('تم الحفظ', 'تم حفظ الحضور بنجاح');
  }
}