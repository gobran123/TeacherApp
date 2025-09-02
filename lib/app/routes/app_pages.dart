import 'package:get/get.dart';
import 'app_routes.dart';
import '../../modules/auth/views/login_page.dart';
import '../../modules/main_navigation/views/main_navigation_page.dart';
import '../../modules/dashboard/views/dashboard_page.dart';
import '../../modules/classes/views/classes_page.dart';
import '../../modules/classes/views/class_details_page.dart';
import '../../modules/students/views/students_page.dart';
import '../../modules/attendance/views/attendance_page.dart';
import '../../modules/assignments/views/assignments_page.dart';
import '../../modules/grades/views/grades_page.dart';
import '../../modules/behavior/views/behavior_page.dart';
import '../../modules/messaging/views/messaging_page.dart';
import '../../modules/excuses/views/excuses_page.dart';
import '../../modules/schedule/views/schedule_page.dart';
import '../../modules/exams/views/exams_page.dart';

class AppPages {
  static const initial = Routes.login;

  static final routes = <GetPage>[
    GetPage(name: Routes.login, page: () => const LoginPage()),
    GetPage(name: Routes.home, page: () => const MainNavigationPage()),
    GetPage(name: Routes.dashboard, page: () => const  DashboardPage()),
    GetPage(name: Routes.classes, page: () => const ClassesPage()),
    GetPage(name: Routes.classDetails, page: () => ClassDetailsPage.fromRoute()),
    GetPage(name: Routes.students, page: () => const StudentsPage()),
    GetPage(name: Routes.attendance, page: () => const AttendancePage()),
    GetPage(name: Routes.assignments, page: () => const AssignmentsPage()),
    GetPage(name: Routes.grades, page: () => const GradesPage()),
    GetPage(name: Routes.behavior, page: () => const BehaviorPage()),
    GetPage(name: Routes.messaging, page: () => const MessagingPage()),
    GetPage(name: Routes.excuses, page: () => const ExcusesPage()),
    GetPage(name: Routes.schedule, page: () => const SchedulePage()),
    GetPage(name: Routes.exams, page: () => const ExamsPage()),
  ];
}