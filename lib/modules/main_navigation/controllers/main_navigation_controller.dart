import 'package:get/get.dart';
import 'package:flutter/material.dart';

class MainNavigationController extends GetxController {
  // فهرس الصفحة الحالية
  final RxInt currentIndex = 0.obs;
  
  // اللغة الحالية
  final RxString currentLanguage = 'ar'.obs;
  
  // قائمة عناصر التنقل السفلي
  final List<BottomNavigationBarItem> navigationItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard_outlined),
      activeIcon: Icon(Icons.dashboard),
      label: 'dashboard',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.class_outlined),
      activeIcon: Icon(Icons.class_),
      label: 'classes',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.checklist_outlined),
      activeIcon: Icon(Icons.checklist),
      label: 'attendance',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.assignment_outlined),
      activeIcon: Icon(Icons.assignment),
      label: 'assignments',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.chat_outlined),
      activeIcon: Icon(Icons.chat),
      label: 'WhatsAppChatPage',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    // تحديد اللغة المحفوظة
    _loadSavedLanguage();
  }

  // تغيير الصفحة الحالية
  void changeTab(int index) {
    currentIndex.value = index;
  }

  // تبديل اللغة
  void toggleLanguage() {
    if (currentLanguage.value == 'ar') {
      _changeLanguage('en');
    } else {
      _changeLanguage('ar');
    }
  }

  // تغيير اللغة
  void _changeLanguage(String languageCode) {
    currentLanguage.value = languageCode;
    
    // تحديث locale في GetX
    if (languageCode == 'ar') {
      Get.updateLocale(const Locale('ar', 'SA'));
    } else {
      Get.updateLocale(const Locale('en', 'US'));
    }
    
    // حفظ اللغة المختارة
    _saveLanguage(languageCode);
  }

  // حفظ اللغة في التخزين المحلي
  void _saveLanguage(String languageCode) {
    // TODO: حفظ في SharedPreferences أو secure storage
    print('Language saved: $languageCode');
  }

  // تحميل اللغة المحفوظة
  void _loadSavedLanguage() {
    // TODO: تحميل من SharedPreferences أو secure storage
    // للآن سنستخدم العربية كافتراضي
    currentLanguage.value = 'ar';
  }

  // الحصول على اسم اللغة الحالية
  String get currentLanguageName {
    return currentLanguage.value == 'ar' ? 'العربية' : 'English';
  }

  // الحصول على رمز اللغة المقابلة للتبديل
  String get oppositeLanguageName {
    return currentLanguage.value == 'ar' ? 'English' : 'العربية';
  }
}