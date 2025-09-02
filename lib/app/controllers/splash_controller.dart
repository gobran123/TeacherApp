import 'package:get/get.dart';
import '../../shared/services/enhanced_auth_service.dart';
import '../../shared/services/connectivity_service.dart';
import '../../data/local/database_helper.dart';
import '../../config/supabase_config.dart';
import '../../config/firebase_config.dart';

class SplashController extends GetxController {
  final RxBool _isLoading = true.obs;
  final RxDouble _progress = 0.0.obs;
  final RxString _loadingMessage = 'جاري تهيئة التطبيق...'.obs;
  
  bool get isLoading => _isLoading.value;
  double get progress => _progress.value;
  String get loadingMessage => _loadingMessage.value;

  @override
  void onInit() {
    super.onInit();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // خطوة 1: تهيئة قاعدة البيانات المحلية
      _updateProgress(0.1, 'تهيئة قاعدة البيانات...');
      await _initializeDatabase();
      
      // خطوة 2: فحص الاتصال
      _updateProgress(0.2, 'فحص الاتصال...');
      await _checkConnectivity();
      
      // خطوة 3: تهيئة Supabase
      _updateProgress(0.4, 'تهيئة الخدمات السحابية...');
      await _initializeSupabase();
      
      // خطوة 4: تهيئة Firebase
      _updateProgress(0.6, 'تهيئة الإشعارات...');
      await _initializeFirebase();
      
      // خطوة 5: التحقق من المصادقة
      _updateProgress(0.8, 'التحقق من المصادقة...');
      await _checkAuthentication();
      
      // خطوة 6: الانتهاء
      _updateProgress(1.0, 'تم الانتهاء');
      
      // انتظار قصير لإظهار التقدم الكامل
      await Future.delayed(const Duration(milliseconds: 500));
      
      _navigateToNextScreen();
      
    } catch (e) {
      print('خطأ في تهيئة التطبيق: $e');
      _handleInitializationError(e);
    }
  }

  void _updateProgress(double value, String message) {
    _progress.value = value;
    _loadingMessage.value = message;
  }

  Future<void> _initializeDatabase() async {
    try {
      await dbHelper.database;
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('خطأ في تهيئة قاعدة البيانات: $e');
      throw Exception('فشل في تهيئة قاعدة البيانات');
    }
  }

  Future<void> _checkConnectivity() async {
    try {
      final connectivityService = Get.find<ConnectivityService>();
      await connectivityService.checkConnection();
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      print('خطأ في فحص الاتصال: $e');
      // يمكن المتابعة حتى بدون اتصال
    }
  }

  Future<void> _initializeSupabase() async {
    try {
      // Supabase تم تهيئته في main.dart
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('خطأ في تهيئة Supabase: $e');
      // يمكن المتابعة في الوضع المحلي
    }
  }

  Future<void> _initializeFirebase() async {
    try {
      // Firebase تم تهيئته في main.dart
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('خطأ في تهيئة Firebase: $e');
      // يمكن المتابعة بدون إشعارات push
    }
  }

  Future<void> _checkAuthentication() async {
    try {
      final authService = Get.find<EnhancedAuthService>();
      // سيتم التحقق من المصادقة في onInit للخدمة
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('خطأ في التحقق من المصادقة: $e');
      // سيتم التوجه لشاشة تسجيل الدخول
    }
  }

  void _navigateToNextScreen() {
    _isLoading.value = false;
    
    try {
      final authService = Get.find<EnhancedAuthService>();
      
      if (authService.isAuthenticated) {
        // المستخدم مسجل الدخول، الانتقال للداشبورد
        Get.offAllNamed('/dashboard');
      } else {
        // المستخدم غير مسجل الدخول، الانتقال لشاشة تسجيل الدخول
        Get.offAllNamed('/login');
      }
    } catch (e) {
      // في حالة عدم توفر خدمة المصادقة، الانتقال لشاشة تسجيل الدخول
      Get.offAllNamed('/login');
    }
  }

  void _handleInitializationError(dynamic error) {
    _isLoading.value = false;
    
    Get.dialog(
      AlertDialog(
        title: const Text('خطأ في التهيئة'),
        content: Text('حدث خطأ أثناء تهيئة التطبيق:\n${error.toString()}'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _retryInitialization();
            },
            child: const Text('إعادة المحاولة'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.offAllNamed('/login');
            },
            child: const Text('المتابعة'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _retryInitialization() {
    _isLoading.value = true;
    _progress.value = 0.0;
    _loadingMessage.value = 'جاري إعادة التهيئة...';
    _initializeApp();
  }

  // التحقق من الصلاحيات المطلوبة
  Future<void> _checkPermissions() async {
    try {
      // التحقق من صلاحيات الكاميرا والمعرض والملفات
      // سيتم التعامل مع هذا في الخدمات المختصة
      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e) {
      print('خطأ في التحقق من الصلاحيات: $e');
    }
  }

  // تحديث البيانات المحلية إذا لزم الأمر
  Future<void> _updateLocalData() async {
    try {
      // تحديث البيانات الأساسية من الخادم إذا كان متاحاً
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      print('خطأ في تحديث البيانات: $e');
    }
  }
}