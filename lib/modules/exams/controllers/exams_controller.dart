import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/exam_model.dart';
import '../../../data/local/database_helper.dart';
import '../../../shared/services/file_service.dart';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';

class ExamsController extends GetxController {
  final RxList<ExamModel> exams = <ExamModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'all'.obs; // all, scheduled, completed, cancelled
  final FileService fileService = Get.find<FileService>();

  @override
  void onInit() {
    super.onInit();
    loadExams();
  }

  Future<void> loadExams() async {
    try {
      isLoading.value = true;
      
      // محاولة تحميل الامتحانات من قاعدة البيانات
      // في حالة عدم وجود بيانات، سيتم عرض بيانات تجريبية
      await Future.delayed(const Duration(milliseconds: 500));
      
      final sampleExams = [
        ExamModel(
          id: 1,
          name: 'امتحان الرياضيات الشهري',
          subject: 'الرياضيات',
          className: 'الصف الأول الثانوي',
          classId: 1,
          teacherName: 'أحمد محمد',
          type: 'monthly',
          date: DateTime.now().add(const Duration(days: 7)),
          totalMarks: 50,
          duration: 90,
          instructions: 'امتحان شهري يغطي الوحدة الأولى والثانية',
          status: 'scheduled',
          createdAt: DateTime.now(),
        ),
        ExamModel(
          id: 2,
          name: 'امتحان نصف السنة - العلوم',
          subject: 'العلوم',
          className: 'الصف الأول الثانوي',
          classId: 1,
          teacherName: 'فاطمة أحمد',
          type: 'midterm',
          date: DateTime.now().add(const Duration(days: 14)),
          totalMarks: 100,
          duration: 120,
          instructions: 'امتحان نصف السنة يشمل جميع الوحدات المدروسة',
          status: 'scheduled',
          createdAt: DateTime.now(),
        ),
        ExamModel(
          id: 3,
          name: 'امتحان نهائي - اللغة العربية',
          subject: 'اللغة العربية',
          className: 'الصف الأول الثانوي',
          classId: 1,
          teacherName: 'سارة علي',
          type: 'final_exam',
          date: DateTime.now().add(const Duration(days: 21)),
          totalMarks: 100,
          duration: 180,
          instructions: 'الامتحان النهائي للفصل الدراسي الأول',
          status: 'scheduled',
          createdAt: DateTime.now(),
        ),
      ];
      
      exams.assignAll(sampleExams);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل جدول الامتحانات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<ExamModel> get filteredExams {
    List<ExamModel> filtered = exams;
    
    // تطبيق فلتر الحالة
    if (selectedFilter.value != 'all') {
      filtered = filtered.where((exam) => exam.status == selectedFilter.value).toList();
    }
    
    // تطبيق البحث
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered.where((exam) =>
          exam.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          exam.subject.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          exam.className.toLowerCase().contains(searchQuery.value.toLowerCase())
      ).toList();
    }
    
    // ترتيب حسب التاريخ
    filtered.sort((a, b) => a.date.compareTo(b.date));
    
    return filtered;
  }

  void searchExams(String query) {
    searchQuery.value = query;
  }

  void filterExams(String filter) {
    selectedFilter.value = filter;
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  Future<void> addExam({
    required String name,
    required String subject,
    required String className,
    required int classId,
    required String type,
    required DateTime date,
    double totalMarks = 100.0,
    int duration = 60,
    String? instructions,
  }) async {
    try {
      final newExam = ExamModel(
        name: name,
        subject: subject,
        className: className,
        classId: classId,
        teacherName: 'المعلم الحالي', // سيتم تحديثها من بيانات المستخدم
        type: type,
        date: date,
        totalMarks: totalMarks,
        duration: duration,
        instructions: instructions,
        createdAt: DateTime.now(),
      );
      
      // إضافة إلى قاعدة البيانات (سيتم تنفيذها لاحقاً)
      // final id = await dbHelper.insertExam(newExam);
      
      exams.add(newExam);
      Get.snackbar(
        'نجح',
        'تم إضافة الامتحان بنجاح',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في إضافة الامتحان: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> updateExam(ExamModel exam) async {
    try {
      // تحديث في قاعدة البيانات (سيتم تنفيذها لاحقاً)
      // await dbHelper.updateExam(exam);
      
      final index = exams.indexWhere((e) => e.id == exam.id);
      if (index != -1) {
        exams[index] = exam;
      }
      
      Get.snackbar(
        'نجح',
        'تم تحديث الامتحان بنجاح',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في تحديث الامتحان: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> deleteExam(int examId) async {
    try {
      // حذف من قاعدة البيانات (سيتم تنفيذها لاحقاً)
      // await dbHelper.deleteExam(examId);
      
      exams.removeWhere((exam) => exam.id == examId);
      Get.snackbar(
        'نجح',
        'تم حذف الامتحان',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في حذف الامتحان: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> uploadExamSchedule() async {
    try {
      final file = await fileService.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'xlsx', 'xls', 'jpg', 'jpeg', 'png'],
      );
      
      if (file != null) {
        isLoading.value = true;
        
        // رفع الملف إلى الخادم
        final uploadedUrl = await fileService.uploadFile(file, folder: 'exam_schedules');
        
        if (uploadedUrl != null) {
          Get.snackbar(
            'نجح',
            'تم رفع جدول الامتحانات بنجاح',
            backgroundColor: Get.theme.colorScheme.primary,
            colorText: Get.theme.colorScheme.onPrimary,
          );
          
          // إعادة تحميل البيانات
          await loadExams();
        } else {
          Get.snackbar(
            'خطأ',
            'فشل في رفع الملف',
            backgroundColor: Get.theme.colorScheme.error,
            colorText: Get.theme.colorScheme.onError,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'فشل في رفع جدول الامتحانات: $e',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String getExamTypeText(String type) {
    switch (type) {
      case 'monthly':
        return 'شهري';
      case 'midterm':
        return 'نصف السنة';
      case 'final_exam':
        return 'نهائي';
      case 'quiz':
        return 'اختبار قصير';
      case 'assignment':
        return 'واجب';
      case 'project':
        return 'مشروع';
      case 'oral':
        return 'شفوي';
      case 'practical':
        return 'عملي';
      default:
        return type;
    }
  }

  String getExamStatusText(String status) {
    switch (status) {
      case 'scheduled':
        return 'مجدول';
      case 'ongoing':
        return 'جاري';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      case 'postponed':
        return 'مؤجل';
      default:
        return status;
    }
  }

  Color getExamStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return Colors.blue;
      case 'ongoing':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'postponed':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}