import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../../config/supabase_config.dart';
import '../../config/firebase_config.dart';
import '../../data/models/teacher_model.dart';

class EnhancedAuthService extends GetxService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  
  // حالة المصادقة
  final Rx<User?> _user = Rx<User?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isAuthenticated = false.obs;
  final Rx<TeacherModel?> _currentTeacher = Rx<TeacherModel?>(null);
  
  // Getters
  User? get user => _user.value;
  bool get isLoading => _isLoading.value;
  bool get isAuthenticated => _isAuthenticated.value;
  TeacherModel? get currentTeacher => _currentTeacher.value;
  String? get userId => _user.value?.id;
  String? get userEmail => _user.value?.email;
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeAuth();
  }
  
  Future<void> _initializeAuth() async {
    try {
      _isLoading.value = true;
      
      // التحقق من الجلسة المحفوظة
      final session = SupabaseConfig.supabase.auth.currentSession;
      if (session != null) {
        _user.value = session.user;
        _isAuthenticated.value = true;
        await _loadTeacherProfile();
      }
      
      // الاستماع لتغييرات حالة المصادقة
      SupabaseConfig.supabase.auth.onAuthStateChange.listen((data) {
        final AuthChangeEvent event = data.event;
        final Session? session = data.session;
        
        if (event == AuthChangeEvent.signedIn && session != null) {
          _user.value = session.user;
          _isAuthenticated.value = true;
          _loadTeacherProfile();
        } else if (event == AuthChangeEvent.signedOut) {
          _user.value = null;
          _isAuthenticated.value = false;
          _currentTeacher.value = null;
          _clearStoredCredentials();
        }
      });
      
    } catch (e) {
      print('خطأ في تهيئة المصادقة: $e');
    } finally {
      _isLoading.value = false;
    }
  }
  
  // تسجيل الدخول بالهاتف وكلمة المرور
  Future<AuthResponse> signInWithPhoneAndPassword({
    required String phoneNumber,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      _isLoading.value = true;
      
      // تحويل رقم الهاتف إلى email مؤقت للمصادقة
      String email = _phoneToEmail(phoneNumber);
      
      final response = await SupabaseConfig.supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        _user.value = response.user;
        _isAuthenticated.value = true;
        
        // حفظ بيانات الدخول إذا كان rememberMe مفعل
        if (rememberMe) {
          await _storeCredentials(phoneNumber, password);
        }
        
        // تحميل بيانات المعلم
        await _loadTeacherProfile();
        
        // الحصول على token FCM وحفظه
        // String? fcmToken = await FirebaseConfig.getToken();
        // if (fcmToken != null) {
        //   await _updateFCMToken(fcmToken);
        // }
      }
      
      return response;
    } catch (e) {
      print('خطأ في تسجيل الدخول: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }
  
  // تسجيل معلم جديد
  Future<AuthResponse> signUpTeacher({
    required String phoneNumber,
    required String password,
    required String fullName,
    required String teacherCode,
    String? email,
  }) async {
    try {
      _isLoading.value = true;
      
      String authEmail = email ?? _phoneToEmail(phoneNumber);
      
      final response = await SupabaseConfig.supabase.auth.signUp(
        email: authEmail,
        password: password,
      );
      
      if (response.user != null) {
        // إنشاء سجل المعلم في قاعدة البيانات
        await SupabaseConfig.supabase.from('teachers').insert({
          'user_id': response.user!.id,
          'phone_number': phoneNumber,
          'full_name': fullName,
          'teacher_code': teacherCode,
          'email': email,
          'is_active': true,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      
      return response;
    } catch (e) {
      print('خطأ في تسجيل المعلم: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }
  
  // تسجيل الخروج
  Future<void> signOut() async {
    try {
      _isLoading.value = true;
      
      await SupabaseConfig.supabase.auth.signOut();
      await _clearStoredCredentials();
      
      _user.value = null;
      _isAuthenticated.value = false;
      _currentTeacher.value = null;
      
    } catch (e) {
      print('خطأ في تسجيل الخروج: $e');
    } finally {
      _isLoading.value = false;
    }
  }
  
  // تحميل بيانات المعلم
  Future<void> _loadTeacherProfile() async {
    try {
      if (_user.value == null) return;
      
      final response = await SupabaseConfig.supabase
          .from('teachers')
          .select()
          .eq('user_id', _user.value!.id)
          .maybeSingle();
      
      if (response != null) {
        _currentTeacher.value = TeacherModel.fromMap(response);
      }
    } catch (e) {
      print('خطأ في تحميل بيانات المعلم: $e');
    }
  }
  
  // تحديث token FCM
  Future<void> _updateFCMToken(String token) async {
    try {
      if (_user.value == null) return;
      
      await SupabaseConfig.supabase
          .from('teachers')
          .update({'fcm_token': token})
          .eq('user_id', _user.value!.id);
    } catch (e) {
      print('خطأ في تحديث FCM Token: $e');
    }
  }
  
  // حفظ بيانات الدخول
  Future<void> _storeCredentials(String phoneNumber, String password) async {
    try {
      String hashedPassword = _hashPassword(password);
      await _storage.write(key: 'phone_number', value: phoneNumber);
      await _storage.write(key: 'password_hash', value: hashedPassword);
      await _storage.write(key: 'remember_me', value: 'true');
    } catch (e) {
      print('خطأ في حفظ بيانات الدخول: $e');
    }
  }
  
  // مسح بيانات الدخول المحفوظة
  Future<void> _clearStoredCredentials() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      print('خطأ في مسح بيانات الدخول: $e');
    }
  }
  
  // التحقق من بيانات الدخول المحفوظة
  Future<Map<String, String>?> getStoredCredentials() async {
    try {
      String? phoneNumber = await _storage.read(key: 'phone_number');
      String? passwordHash = await _storage.read(key: 'password_hash');
      String? rememberMe = await _storage.read(key: 'remember_me');
      
      if (phoneNumber != null && passwordHash != null && rememberMe == 'true') {
        return {
          'phone_number': phoneNumber,
          'password_hash': passwordHash,
        };
      }
    } catch (e) {
      print('خطأ في قراءة بيانات الدخول: $e');
    }
    return null;
  }
  
  // تحويل رقم الهاتف إلى email
  String _phoneToEmail(String phoneNumber) {
    String cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return '${cleanPhone}@teacher-app.local';
  }
  
  // تشفير كلمة المرور
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  // تغيير كلمة المرور
  Future<void> changePassword(String newPassword) async {
    try {
      _isLoading.value = true;
      
      await SupabaseConfig.supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      Get.snackbar('نجح', 'تم تغيير كلمة المرور بنجاح');
    } catch (e) {
      print('خطأ في تغيير كلمة المرور: $e');
      Get.snackbar('خطأ', 'فشل في تغيير كلمة المرور');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }
  
  // إعادة تعيين كلمة المرور
  Future<void> resetPassword(String phoneNumber) async {
    try {
      _isLoading.value = true;
      
      String email = _phoneToEmail(phoneNumber);
      await SupabaseConfig.supabase.auth.resetPasswordForEmail(email);
      
      Get.snackbar('تم الإرسال', 'تم إرسال رابط إعادة تعيين كلمة المرور');
    } catch (e) {
      print('خطأ في إعادة تعيين كلمة المرور: $e');
      Get.snackbar('خطأ', 'فشل في إرسال رابط إعادة التعيين');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }
}