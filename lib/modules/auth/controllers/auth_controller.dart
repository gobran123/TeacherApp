import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/auth_model.dart';

class AuthController extends GetxController {
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
final RxBool isPasswordHidden = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }
   void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  Future<void> checkAuthStatus() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final userIdStr = await _storage.read(key: _userIdKey);
      
      if (token != null && userIdStr != null) {
        final userId = int.tryParse(userIdStr);
        if (userId != null) {
          // هنا يمكن التحقق من صحة التوكن مع Supabase
          // للآن سنعتبر المستخدم مسجل دخول
          isLoggedIn.value = true;
          // يمكن تحميل بيانات المستخدم من قاعدة البيانات المحلية
        }
      }
    } catch (e) {
      print('خطأ في التحقق من حالة المصادقة: $e');
    }
  }

  Future<bool> login(String phoneNumber, String password) async {
    try {
      isLoading.value = true;

      // محاكاة المصادقة مع Supabase
      // في التطبيق الحقيقي، سيتم استدعاء Supabase API
      if (_validateCredentials(phoneNumber, password)) {
        
        // البحث عن المستخدم في قاعدة البيانات المحلية أو إنشاؤه
        UserModel? user = await dbHelper.getUserByPhone(phoneNumber);
        
        if (user == null) {
          // إنشاء مستخدم جديد
          user = UserModel(
            phoneNumber: phoneNumber,
            name: 'معلم تجريبي',
            role: 'teacher',
            teacherId: 'T001',
            createdAt: DateTime.now(),
          );
          
          final userId = await dbHelper.insertUser(user);
          user = UserModel(
            id: userId,
            phoneNumber: user.phoneNumber,
            name: user.name,
            role: user.role,
            teacherId: user.teacherId,
            createdAt: user.createdAt,
          );
        }

        // حفظ بيانات الجلسة
        final token = _generateToken();
        await _storage.write(key: _tokenKey, value: token);
        await _storage.write(key: _userIdKey, value: user.id.toString());

        currentUser.value = user;
        isLoggedIn.value = true;

        Get.snackbar('مرحباً', 'تم تسجيل الدخول بنجاح');
        // توجيه إلى الصفحة الرئيسية الجديدة
        Get.offAllNamed('/home');
        return true;
      } else {
        Get.snackbar('خطأ', 'رقم الجوال أو كلمة المرور غير صحيحة');
        return false;
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تسجيل الدخول: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _userIdKey);
      
      currentUser.value = null;
      isLoggedIn.value = false;
      
      Get.snackbar('تم', 'تم تسجيل الخروج بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تسجيل الخروج: $e');
    }
  }

  bool _validateCredentials(String phoneNumber, String password) {
    // محاكاة التحقق من البيانات
    // في التطبيق الحقيقي، سيتم التحقق مع Supabase
    return phoneNumber.isNotEmpty && password.length >= 6;
  }

  String _generateToken() {
    // محاكاة إنشاء توكن
    // في التطبيق الحقيقي، سيأتي التوكن من Supabase
    return 'token_${DateTime.now().millisecondsSinceEpoch}';
  }
}