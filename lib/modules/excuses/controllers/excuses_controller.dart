import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/excuse_model.dart';

class ExcusesController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<ExcuseModel> excuses = <ExcuseModel>[].obs;
  final RxInt selectedClassId = 0.obs;

  Future<void> loadExcusesByClass(int classId) async {
    try {
      isLoading.value = true;
      selectedClassId.value = classId;
      
      final excusesList = await dbHelper.getExcusesByClass(classId);
      excuses.assignAll(excusesList);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الأعذار: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateExcuseStatus(int excuseId, ExcuseStatus status, String? notes) async {
    try {
      await dbHelper.updateExcuseStatus(excuseId, status, notes);
      
      // تحديث القائمة المحلية
      final index = excuses.indexWhere((e) => e.id == excuseId);
      if (index != -1) {
        final updatedExcuse = ExcuseModel(
          id: excuses[index].id,
          studentId: excuses[index].studentId,
          classId: excuses[index].classId,
          parentId: excuses[index].parentId,
          date: excuses[index].date,
          reason: excuses[index].reason,
          attachmentUrl: excuses[index].attachmentUrl,
          status: status,
          teacherNotes: notes,
          createdAt: excuses[index].createdAt,
        );
        excuses[index] = updatedExcuse;
      }

      Get.snackbar('تم', 'تم تحديث حالة العذر بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحديث حالة العذر: $e');
    }
  }

  String getStatusText(ExcuseStatus status) {
    switch (status) {
      case ExcuseStatus.pending:
        return 'في الانتظار';
      case ExcuseStatus.approved:
        return 'مقبول';
      case ExcuseStatus.rejected:
        return 'مرفوض';
    }
  }

  Color getStatusColor(ExcuseStatus status) {
    switch (status) {
      case ExcuseStatus.pending:
        return Colors.orange;
      case ExcuseStatus.approved:
        return Colors.green;
      case ExcuseStatus.rejected:
        return Colors.red;
    }
  }

  List<ExcuseModel> getPendingExcuses() {
    return excuses.where((e) => e.status == ExcuseStatus.pending).toList();
  }
}