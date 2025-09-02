import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'app/routes/app_pages.dart';
import 'app/themes/app_theme.dart';
import 'app/constants/app_strings.dart';
import 'app/localization/enhanced_translations.dart';
import 'app/error/error_app.dart';
import 'data/local/database_helper.dart';
import 'modules/main_navigation/controllers/main_navigation_controller.dart';
import 'config/supabase_config.dart';
import 'config/firebase_config.dart';
import 'shared/services/enhanced_auth_service.dart';
import 'shared/services/connectivity_service.dart';
import 'shared/services/file_service.dart';
import 'shared/services/realtime_messaging_service.dart';
import 'shared/services/reports_service.dart';
import 'shared/services/sql_server_integration_service.dart';

void main() async {
   sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
    Get.put(SyncService());
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // تهيئة Firebase
    // await FirebaseConfig.initialize();
    
    // تهيئة Supabase
    await SupabaseConfig.initialize();
    
    // تهيئة قاعدة البيانات المحلية
    await dbHelper.database;
    
    // تهيئة الخدمات الأساسية
    await _initializeServices();
    
    runApp(const TeacherApp());
  } catch (e) {
    print('خطأ في تهيئة التطبيق: $e');
    runApp(const ErrorApp());
  }
}

Future<void> _initializeServices() async {
  // تسجيل الخدمات في GetX
  Get.put(EnhancedAuthService(), permanent: true);
  Get.put(ConnectivityService(), permanent: true);
  Get.put(SyncService(), permanent: true);
  Get.put(FileService(), permanent: true);
  Get.put(RealtimeMessagingService(), permanent: true);
  Get.put(ReportsService(), permanent: true);
  Get.put(SqlServerIntegrationService(), permanent: true);
  Get.put(MainNavigationController(), permanent: true);
}

class TeacherApp extends StatelessWidget {
  const TeacherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      
      // إضافة دعم الترجمة
      translations: EnhancedTranslations(),
      locale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('en', 'US'),
      
      // تحديد اتجاه النص بناءً على اللغة
      builder: (context, child) {
        return Directionality(
          textDirection: Get.locale?.languageCode == 'ar' 
              ? TextDirection.rtl 
              : TextDirection.ltr,
          child: child!,
        );
      },
    );
  }
}