import 'package:get/get.dart';

class ClassDetailsController extends GetxController {
  final RxString className = ''.obs;
  final RxBool isLoading = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    // يمكن تحميل بيانات الفصل هنا
  }
  
  void loadClassDetails(String name) {
    className.value = name;
    isLoading.value = true;
    
    // محاكاة تحميل البيانات
    Future.delayed(const Duration(milliseconds: 300), () {
      isLoading.value = false;
    });
  }
}