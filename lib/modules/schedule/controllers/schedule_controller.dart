import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/schedule_model.dart';

class ScheduleController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<ScheduleModel> schedules = <ScheduleModel>[].obs;
  final RxList<ExamScheduleModel> examSchedules = <ExamScheduleModel>[].obs;
  final RxInt selectedClassId = 0.obs;

  Future<void> loadSchedulesByClass(int classId) async {
    try {
      isLoading.value = true;
      selectedClassId.value = classId;
      
      // تحميل الجدول الدراسي
      final schedulesList = await dbHelper.getSchedulesByClass(classId);
      schedules.assignAll(schedulesList);
      
      // تحميل جدول الامتحانات
      final examSchedulesList = await dbHelper.getExamSchedulesByClass(classId);
      examSchedules.assignAll(examSchedulesList);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الجداول: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addScheduleItem({
    required int classId,
    required String subject,
    required String day,
    required String startTime,
    required String endTime,
    String? room,
  }) async {
    try {
      final newSchedule = ScheduleModel(
        classId: classId,
        subject: subject,
        day: day,
        startTime: startTime,
        endTime: endTime,
        room: room,
        createdAt: DateTime.now(),
      );

      final id = await dbHelper.insertSchedule(newSchedule);
      final createdSchedule = ScheduleModel(
        id: id,
        classId: newSchedule.classId,
        subject: newSchedule.subject,
        day: newSchedule.day,
        startTime: newSchedule.startTime,
        endTime: newSchedule.endTime,
        room: newSchedule.room,
        createdAt: newSchedule.createdAt,
      );

      if (selectedClassId.value == classId) {
        schedules.add(createdSchedule);
      }

      Get.snackbar('تم', 'تم إضافة الحصة بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة الحصة: $e');
    }
  }

  Future<void> addExamSchedule({
    required int classId,
    required String subject,
    required DateTime examDate,
    required String startTime,
    required String endTime,
    String? room,
    String? notes,
  }) async {
    try {
      final newExamSchedule = ExamScheduleModel(
        classId: classId,
        subject: subject,
        examDate: examDate,
        startTime: startTime,
        endTime: endTime,
        room: room,
        notes: notes,
        createdAt: DateTime.now(),
      );

      final id = await dbHelper.insertExamSchedule(newExamSchedule);
      final createdExamSchedule = ExamScheduleModel(
        id: id,
        classId: newExamSchedule.classId,
        subject: newExamSchedule.subject,
        examDate: newExamSchedule.examDate,
        startTime: newExamSchedule.startTime,
        endTime: newExamSchedule.endTime,
        room: newExamSchedule.room,
        notes: newExamSchedule.notes,
        createdAt: newExamSchedule.createdAt,
      );

      if (selectedClassId.value == classId) {
        examSchedules.add(createdExamSchedule);
      }

      Get.snackbar('تم', 'تم إضافة الامتحان بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إضافة الامتحان: $e');
    }
  }

  List<String> get weekDays => [
    'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'
  ];
  
  List<ScheduleModel> getSchedulesByDay(String day) {
    return schedules.where((s) => s.day == day).toList();
  }
}