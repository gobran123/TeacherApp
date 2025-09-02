import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'ar': {
      // Navigation
      'dashboard': 'لوحة التحكم',
      'classes': 'الفصول',
      'students': 'الطلاب',
      'attendance': 'الحضور',
      'assignments': 'الواجبات',
      'grades': 'الدرجات',
      'behavior': 'السلوكيات',
      'messaging': 'الرسائل',
      'excuses': 'الأعذار',
      'schedule': 'الجدول',
      'settings': 'الإعدادات',
      'logout': 'تسجيل الخروج',
      
      // Auth
      'login': 'تسجيل الدخول',
      'phone_number': 'رقم الجوال',
      'password': 'كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'welcome_back': 'مرحباً بعودتك',
      'enter_credentials': 'قم بتسجيل الدخول للمتابعة',
      
      // General
      'add': 'إضافة',
      'edit': 'تعديل',
      'delete': 'حذف',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'confirm': 'تأكيد',
      'loading': 'جاري التحميل...',
      'error': 'خطأ',
      'success': 'تم بنجاح',
      'no_data': 'لا توجد بيانات',
      'search': 'بحث',
      
      // Dashboard
      'quick_stats': 'إحصائيات سريعة',
      'total_classes': 'عدد الفصول',
      'total_students': 'عدد الطلاب',
      'pending_assignments': 'واجبات قيد التسليم',
      'notifications': 'الإشعارات',
      'attendance_today': 'تسجيل الحضور اليومي',
      'start_attendance': 'ابدأ بتحديد فصل وتسجيل الحضور بسرعة',
      'start_now': 'ابدأ الآن',
      
      // Classes
      'class_name': 'اسم الفصل',
      'stage': 'المرحلة',
      'students_count': 'عدد الطلاب',
      'add_class': 'إضافة فصل جديد',
      'view_students': 'عرض الطلاب',
      
      // Behavior
      'behavior_tracking': 'تتبع السلوكيات',
      'positive': 'إيجابي',
      'negative': 'سلبي',
      'warning': 'إنذار',
      'pledge': 'تعهد',
      'behavior_type': 'نوع السلوك',
      'behavior_title': 'العنوان',
      'behavior_description': 'الوصف',
      'points': 'النقاط',
      'add_behavior': 'إضافة سلوك جديد',
      
      // Messaging
      'messages': 'الرسائل والتواصل',
      'type_message': 'اكتب رسالتك هنا...',
      'send': 'إرسال',
      'attach_file': 'إرفاق ملف',
      
      // Excuses
      'excuse_management': 'إدارة الأعذار',
      'excuse_date': 'تاريخ الغياب',
      'excuse_reason': 'سبب الغياب',
      'pending': 'في الانتظار',
      'approved': 'مقبول',
      'rejected': 'مرفوض',
      'approve': 'قبول',
      'reject': 'رفض',
      'teacher_notes': 'ملاحظات المعلم',
      
      // Additional translations
      'today_overview': 'إحصائيات اليوم',
      'in_all_classes': 'في جميع الفصول',
      'attendance_rate': 'نسبة الحضور',
      'new_assignments': 'واجب جديد',
      'average_grades': 'متوسط الدرجات',
      'quick_class_access': 'اختر فصل للوصول السريع',
      'student': 'طالب',
      'quick_actions': 'إجراءات سريعة',
      'most_used_tools': 'الأدوات الأكثر استخداماً',
      'register_attendance': 'تسجيل حضور',
      'add_assignment': 'إضافة واجب',
      'teacher_name': 'الأستاذ/ة محمد',
      
      // Language
      'language': 'اللغة',
      'arabic': 'العربية',
      'english': 'English',
      'switch_language': 'تبديل اللغة',
      
      // Logout confirmation
      'logout_confirmation': 'هل أنت متأكد من تسجيل الخروج؟',
      'logout_message': 'سيتم فقدان أي بيانات غير محفوظة',
    },
    
    'en': {
      // Navigation
      'dashboard': 'Dashboard',
      'classes': 'Classes',
      'students': 'Students',
      'attendance': 'Attendance',
      'assignments': 'Assignments',
      'grades': 'Grades',
      'behavior': 'Behavior',
      'messaging': 'Messaging',
      'excuses': 'Excuses',
      'schedule': 'Schedule',
      'settings': 'Settings',
      'logout': 'Logout',
      
      // Auth
      'login': 'Login',
      'phone_number': 'Phone Number',
      'password': 'Password',
      'forgot_password': 'Forgot Password?',
      'welcome_back': 'Welcome Back',
      'enter_credentials': 'Please login to continue',
      
      // General
      'add': 'Add',
      'edit': 'Edit',
      'delete': 'Delete',
      'save': 'Save',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'no_data': 'No Data',
      'search': 'Search',
      
      // Dashboard
      'quick_stats': 'Quick Stats',
      'total_classes': 'Total Classes',
      'total_students': 'Total Students',
      'pending_assignments': 'Pending Assignments',
      'notifications': 'Notifications',
      'attendance_today': 'Daily Attendance',
      'start_attendance': 'Start by selecting a class and register attendance quickly',
      'start_now': 'Start Now',
      
      // Classes
      'class_name': 'Class Name',
      'stage': 'Stage',
      'students_count': 'Students Count',
      'add_class': 'Add New Class',
      'view_students': 'View Students',
      
      // Behavior
      'behavior_tracking': 'Behavior Tracking',
      'positive': 'Positive',
      'negative': 'Negative',
      'warning': 'Warning',
      'pledge': 'Pledge',
      'behavior_type': 'Behavior Type',
      'behavior_title': 'Title',
      'behavior_description': 'Description',
      'points': 'Points',
      'add_behavior': 'Add New Behavior',
      
      // Messaging
      'messages': 'Messages & Communication',
      'type_message': 'Type your message here...',
      'send': 'Send',
      'attach_file': 'Attach File',
      
      // Excuses
      'excuse_management': 'Excuse Management',
      'excuse_date': 'Excuse Date',
      'excuse_reason': 'Excuse Reason',
      'pending': 'Pending',
      'approved': 'Approved',
      'rejected': 'Rejected',
      'approve': 'Approve',
      'reject': 'Reject',
      'teacher_notes': 'Teacher Notes',
      
      // Additional translations
      'today_overview': 'Today Overview',
      'in_all_classes': 'In All Classes',
      'attendance_rate': 'Attendance Rate',
      'new_assignments': 'New Assignment',
      'average_grades': 'Average Grades',
      'quick_class_access': 'Quick class access',
      'student': 'Student',
      'quick_actions': 'Quick Actions',
      'most_used_tools': 'Most used tools',
      'register_attendance': 'Register Attendance',
      'add_assignment': 'Add Assignment',
      'teacher_name': 'Teacher Mohammed',
      
      // Language
      'language': 'Language',
      'arabic': 'العربية',
      'english': 'English',
      'switch_language': 'Switch Language',
      
      // Logout confirmation
      'logout_confirmation': 'Are you sure you want to logout?',
      'logout_message': 'Any unsaved data will be lost',
    },
  };
}