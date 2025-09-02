import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  final Rx<Locale> currentLocale = const Locale('ar', 'SA').obs;
  final RxBool isArabic = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  Future<void> loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString('language') ?? 'ar';
      
      if (savedLanguage == 'en') {
        currentLocale.value = const Locale('en', 'US');
        isArabic.value = false;
      } else {
        currentLocale.value = const Locale('ar', 'SA');
        isArabic.value = true;
      }
      
      Get.updateLocale(currentLocale.value);
    } catch (e) {
      // Use default Arabic
      currentLocale.value = const Locale('ar', 'SA');
      isArabic.value = true;
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', languageCode);
      
      if (languageCode == 'en') {
        currentLocale.value = const Locale('en', 'US');
        isArabic.value = false;
      } else {
        currentLocale.value = const Locale('ar', 'SA');
        isArabic.value = true;
      }
      
      Get.updateLocale(currentLocale.value);
      
      Get.snackbar(
        isArabic.value ? 'تم' : 'Success',
        isArabic.value 
            ? 'تم تغيير اللغة بنجاح' 
            : 'Language changed successfully',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
    } catch (e) {
      Get.snackbar(
        isArabic.value ? 'خطأ' : 'Error',
        isArabic.value 
            ? 'فشل في تغيير اللغة' 
            : 'Failed to change language',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  void toggleLanguage() {
    final newLanguage = isArabic.value ? 'en' : 'ar';
    changeLanguage(newLanguage);
  }

  String get currentLanguageName {
    return isArabic.value ? 'العربية' : 'English';
  }

  String get alternativeLanguageName {
    return isArabic.value ? 'English' : 'العربية';
  }

  TextDirection get textDirection {
    return isArabic.value ? TextDirection.rtl : TextDirection.ltr;
  }

  Alignment get alignment {
    return isArabic.value ? Alignment.centerRight : Alignment.centerLeft;
  }

  EdgeInsets getMargin({double start = 0, double end = 0, double top = 0, double bottom = 0}) {
    if (isArabic.value) {
      return EdgeInsets.only(
        right: start,
        left: end,
        top: top,
        bottom: bottom,
      );
    } else {
      return EdgeInsets.only(
        left: start,
        right: end,
        top: top,
        bottom: bottom,
      );
    }
  }

  EdgeInsets getPadding({double start = 0, double end = 0, double top = 0, double bottom = 0}) {
    if (isArabic.value) {
      return EdgeInsets.only(
        right: start,
        left: end,
        top: top,
        bottom: bottom,
      );
    } else {
      return EdgeInsets.only(
        left: start,
        right: end,
        top: top,
        bottom: bottom,
      );
    }
  }
}