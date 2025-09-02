import 'package:get/get.dart';

class DashboardController extends GetxController {
  var today = DateTime.now().obs;
  var totalClasses = 8.obs;
  var totalStudents = 200.obs;
  var pendingAssignments = 4.obs;
  var todayAttendance = 85.obs;
  var averageGrade = 78.obs;
  var isLoading = false.obs;
  
  // قائمة الفصول
  var classes = <String>[
    'الصف الأول الابتدائي',
    'الصف الثاني الابتدائي', 
    'الصف الثالث الابتدائي',
    'الصف الرابع الابتدائي',
    'الصف الخامس الابتدائي',
    'الصف السادس الابتدائي',
  ].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  void loadDashboardData() {
    // محاكاة تحميل البيانات
    isLoading.value = true;
    
    Future.delayed(const Duration(seconds: 1), () {
      isLoading.value = false;
    });
  }

  void selectClass(String className) {
    Get.snackbar('فصل محدد', 'تم اختيار $className');
    // TODO: التنقل إلى تفاصيل الفصل
  }

  void refreshData() {
    loadDashboardData();
  }
}