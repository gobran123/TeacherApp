import 'dart:async';

import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../config/supabase_config.dart';
import '../../data/models/student_model.dart';
import '../../data/models/enhanced_attendance_model.dart';
import '../../data/models/enhanced_grade_model.dart';
import '../../data/models/enhanced_behavior_model.dart';
import '../../data/models/enhanced_assignment_model.dart';

class SqlServerIntegrationService extends GetxService {
  late Dio _dio;
  final RxBool _isSyncing = false.obs;
  final RxBool _isConnected = false.obs;
  final RxString _lastSyncTime = ''.obs;
  final RxList<String> _pendingOperations = <String>[].obs;
  
  // إعدادات الاتصال مع SQL Server
  // static const String baseUrl = 'https://your-api-server.com/api';
  // static const String apiKey = 'YOUR_API_KEY';
  
  // Getters
  bool get isSyncing => _isSyncing.value;
  bool get isConnected => _isConnected.value;
  String get lastSyncTime => _lastSyncTime.value;
  List<String> get pendingOperations => _pendingOperations;
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeDio();
    await _checkConnection();
    _startPeriodicSync();
  }
  
  Future<void> _initializeDio() async {
    _dio = Dio(BaseOptions(
      // baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        // 'Authorization': 'Bearer $apiKey',
      },
    ));
    
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }
  
  Future<void> _checkConnection() async {
    try {
      final response = await _dio.get('/health');
      _isConnected.value = response.statusCode == 200;
    } catch (e) {
      _isConnected.value = false;
      print('خطأ في الاتصال مع SQL Server: $e');
    }
  }
  
  void _startPeriodicSync() {
    // مزامنة كل 5 دقائق
    Timer.periodic(const Duration(minutes: 5), (timer) {
      if (_isConnected.value && !_isSyncing.value) {
        syncAllData();
      }
    });
  }
  
  // مزامنة جميع البيانات
  Future<void> syncAllData() async {
    if (_isSyncing.value) return;
    
    try {
      _isSyncing.value = true;
      
      await _checkConnection();
      if (!_isConnected.value) {
        print('لا يوجد اتصال مع SQL Server');
        return;
      }
      
      // مزامنة الطلاب
      await _syncStudents();
      
      // مزامنة الحضور
      await _syncAttendance();
      
      // مزامنة الدرجات
      await _syncGrades();
      
      // مزامنة السلوكيات
      await _syncBehaviors();
      
      // مزامنة الواجبات
      await _syncAssignments();
      
      _lastSyncTime.value = DateTime.now().toIso8601String();
      print('تمت المزامنة بنجاح');
      
    } catch (e) {
      print('خطأ في المزامنة: $e');
      Get.snackbar('خطأ في المزامنة', 'فشل في مزامنة البيانات مع النظام الرئيسي');
    } finally {
      _isSyncing.value = false;
    }
  }
  
  // مزامنة الطلاب
  Future<void> _syncStudents() async {
    try {
      // جلب الطلاب المحدثين من Supabase
      final supabaseStudents = await SupabaseConfig.supabase
          .from('students')
          .select()
          .gte('updated_at', _getLastSyncTime());
      
      if (supabaseStudents.isEmpty) return;
      
      // إرسال التحديثات إلى SQL Server
      for (final studentData in supabaseStudents) {
        final student = StudentModel.fromMap(studentData);
        await _sendStudentToSqlServer(student);
      }
      
      // جلب الطلاب الجدد من SQL Server
      final response = await _dio.get('/students', queryParameters: {
        'updated_after': _getLastSyncTime(),
      });
      
      final sqlStudents = response.data['students'] as List;
      
      // تحديث Supabase بالطلاب الجدد
      for (final studentData in sqlStudents) {
        await _updateStudentInSupabase(studentData);
      }
      
    } catch (e) {
      print('خطأ في مزامنة الطلاب: $e');
      _pendingOperations.add('sync_students');
    }
  }
  
  // مزامنة الحضور
  Future<void> _syncAttendance() async {
    try {
      // جلب سجلات الحضور المحدثة من Supabase
      final supabaseAttendance = await SupabaseConfig.supabase
          .from('attendance')
          .select()
          .gte('updated_at', _getLastSyncTime());
      
      if (supabaseAttendance.isEmpty) return;
      
      // إرسال التحديثات إلى SQL Server
      for (final attendanceData in supabaseAttendance) {
        final attendance = EnhancedAttendanceModel.fromMap(attendanceData);
        await _sendAttendanceToSqlServer(attendance);
      }
      
      // جلب سجلات الحضور الجديدة من SQL Server
      final response = await _dio.get('/attendance', queryParameters: {
        'updated_after': _getLastSyncTime(),
      });
      
      final sqlAttendance = response.data['attendance'] as List;
      
      // تحديث Supabase بسجلات الحضور الجديدة
      for (final attendanceData in sqlAttendance) {
        await _updateAttendanceInSupabase(attendanceData);
      }
      
    } catch (e) {
      print('خطأ في مزامنة الحضور: $e');
      _pendingOperations.add('sync_attendance');
    }
  }
  
  // مزامنة الدرجات
  Future<void> _syncGrades() async {
    try {
      // جلب الدرجات المحدثة من Supabase
      final supabaseGrades = await SupabaseConfig.supabase
          .from('grades')
          .select()
          .gte('updated_at', _getLastSyncTime());
      
      if (supabaseGrades.isEmpty) return;
      
      // إرسال التحديثات إلى SQL Server
      for (final gradeData in supabaseGrades) {
        final grade = EnhancedGradeModel.fromMap(gradeData);
        await _sendGradeToSqlServer(grade);
      }
      
      // جلب الدرجات الجديدة من SQL Server
      final response = await _dio.get('/grades', queryParameters: {
        'updated_after': _getLastSyncTime(),
      });
      
      final sqlGrades = response.data['grades'] as List;
      
      // تحديث Supabase بالدرجات الجديدة
      for (final gradeData in sqlGrades) {
        await _updateGradeInSupabase(gradeData);
      }
      
    } catch (e) {
      print('خطأ في مزامنة الدرجات: $e');
      _pendingOperations.add('sync_grades');
    }
  }
  
  // مزامنة السلوكيات
  Future<void> _syncBehaviors() async {
    try {
      // جلب السلوكيات المحدثة من Supabase
      final supabaseBehaviors = await SupabaseConfig.supabase
          .from('behaviors')
          .select()
          .gte('updated_at', _getLastSyncTime());
      
      if (supabaseBehaviors.isEmpty) return;
      
      // إرسال التحديثات إلى SQL Server
      for (final behaviorData in supabaseBehaviors) {
        final behavior = EnhancedBehaviorModel.fromMap(behaviorData);
        await _sendBehaviorToSqlServer(behavior);
      }
      
    } catch (e) {
      print('خطأ في مزامنة السلوكيات: $e');
      _pendingOperations.add('sync_behaviors');
    }
  }
  
  // مزامنة الواجبات
  Future<void> _syncAssignments() async {
    try {
      // جلب الواجبات المحدثة من Supabase
      final supabaseAssignments = await SupabaseConfig.supabase
          .from('assignments')
          .select()
          .gte('updated_at', _getLastSyncTime());
      
      if (supabaseAssignments.isEmpty) return;
      
      // إرسال التحديثات إلى SQL Server
      for (final assignmentData in supabaseAssignments) {
        final assignment = EnhancedAssignmentModel.fromMap(assignmentData);
        await _sendAssignmentToSqlServer(assignment);
      }
      
    } catch (e) {
      print('خطأ في مزامنة الواجبات: $e');
      _pendingOperations.add('sync_assignments');
    }
  }
  
  // إرسال طالب إلى SQL Server
  Future<void> _sendStudentToSqlServer(StudentModel student) async {
    try {
      await _dio.post('/students', data: {
        'student_id': student.studentId,
        'name': student.name,
        'class_id': student.classId,
        'phone_number': student.phoneNumber,
        'parent_phone': student.parentPhone,
        'created_at': student.createdAt.toIso8601String(),
      });
    } catch (e) {
      print('خطأ في إرسال طالب إلى SQL Server: $e');
      throw e;
    }
  }
  
  // إرسال حضور إلى SQL Server
  Future<void> _sendAttendanceToSqlServer(EnhancedAttendanceModel attendance) async {
    try {
      await _dio.post('/attendance', data: {
        'student_id': attendance.studentId,
        'class_id': attendance.classId,
        'teacher_id': attendance.teacherId,
        'date': attendance.date.toIso8601String().split('T')[0],
        'status': attendance.status.name,
        'late_reason': attendance.lateReason,
        'late_minutes': attendance.lateMinutes,
        'notes': attendance.notes,
      });
    } catch (e) {
      print('خطأ في إرسال حضور إلى SQL Server: $e');
      throw e;
    }
  }
  
  // إرسال درجة إلى SQL Server
  Future<void> _sendGradeToSqlServer(EnhancedGradeModel grade) async {
    try {
      await _dio.post('/grades', data: {
        'student_id': grade.studentId,
        'subject_id': grade.subjectId,
        'class_id': grade.classId,
        'teacher_id': grade.teacherId,
        'exam_id': grade.examId,
        'type': grade.type.name,
        'marks': grade.marks,
        'total_marks': grade.totalMarks,
        'percentage': grade.percentage,
        'exam_date': grade.examDate.toIso8601String().split('T')[0],
        'is_absent': grade.isAbsent,
        'notes': grade.notes,
      });
    } catch (e) {
      print('خطأ في إرسال درجة إلى SQL Server: $e');
      throw e;
    }
  }
  
  // إرسال سلوك إلى SQL Server
  Future<void> _sendBehaviorToSqlServer(EnhancedBehaviorModel behavior) async {
    try {
      await _dio.post('/behaviors', data: {
        'student_id': behavior.studentId,
        'teacher_id': behavior.teacherId,
        'class_id': behavior.classId,
        'behavior_type': behavior.behaviorType,
        'category': behavior.category.name,
        'description': behavior.description,
        'points': behavior.points,
        'date': behavior.date.toIso8601String().split('T')[0],
        'notes': behavior.notes,
      });
    } catch (e) {
      print('خطأ في إرسال سلوك إلى SQL Server: $e');
      throw e;
    }
  }
  
  // إرسال واجب إلى SQL Server
  Future<void> _sendAssignmentToSqlServer(EnhancedAssignmentModel assignment) async {
    try {
      await _dio.post('/assignments', data: {
        'title': assignment.title,
        'description': assignment.description,
        'subject_id': assignment.subjectId,
        'class_id': assignment.classId,
        'teacher_id': assignment.teacherId,
        'due_date': assignment.dueDate.toIso8601String(),
        'type': assignment.type.name,
        'total_marks': assignment.totalMarks,
        'has_attachments': assignment.hasAttachments,
      });
    } catch (e) {
      print('خطأ في إرسال واجب إلى SQL Server: $e');
      throw e;
    }
  }
  
  // تحديث طالب في Supabase
  Future<void> _updateStudentInSupabase(Map<String, dynamic> studentData) async {
    try {
      await SupabaseConfig.supabase
          .from('students')
          .upsert(studentData);
    } catch (e) {
      print('خطأ في تحديث طالب في Supabase: $e');
    }
  }
  
  // تحديث حضور في Supabase
  Future<void> _updateAttendanceInSupabase(Map<String, dynamic> attendanceData) async {
    try {
      await SupabaseConfig.supabase
          .from('attendance')
          .upsert(attendanceData);
    } catch (e) {
      print('خطأ في تحديث حضور في Supabase: $e');
    }
  }
  
  // تحديث درجة في Supabase
  Future<void> _updateGradeInSupabase(Map<String, dynamic> gradeData) async {
    try {
      await SupabaseConfig.supabase
          .from('grades')
          .upsert(gradeData);
    } catch (e) {
      print('خطأ في تحديث درجة في Supabase: $e');
    }
  }
  
  // الحصول على وقت آخر مزامنة
  String _getLastSyncTime() {
    if (_lastSyncTime.value.isEmpty) {
      // إذا لم تتم مزامنة من قبل، جلب البيانات من أسبوع مضى
      return DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
    }
    return _lastSyncTime.value;
  }
  
  // مزامنة قسرية لجميع البيانات
  Future<void> forceSyncAllData() async {
    _lastSyncTime.value = '';
    await syncAllData();
  }
  
  // إعادة محاولة العمليات المعلقة
  Future<void> retryPendingOperations() async {
    if (_pendingOperations.isEmpty) return;
    
    final operations = List<String>.from(_pendingOperations);
    _pendingOperations.clear();
    
    for (final operation in operations) {
      try {
        switch (operation) {
          case 'sync_students':
            await _syncStudents();
            break;
          case 'sync_attendance':
            await _syncAttendance();
            break;
          case 'sync_grades':
            await _syncGrades();
            break;
          case 'sync_behaviors':
            await _syncBehaviors();
            break;
          case 'sync_assignments':
            await _syncAssignments();
            break;
        }
      } catch (e) {
        _pendingOperations.add(operation);
        print('فشل في إعادة محاولة العملية $operation: $e');
      }
    }
  }
  
  // اختبار الاتصال
  Future<bool> testConnection() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}