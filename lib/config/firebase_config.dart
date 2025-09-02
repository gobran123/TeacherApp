// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:get/get.dart';

// class FirebaseConfig {
//   static late FirebaseMessaging messaging;
//   static late FlutterLocalNotificationsPlugin localNotifications;
  
//   static Future<void> initialize() async {
//     // تهيئة Firebase
//     await Firebase.initializeApp();
    
//     // تهيئة Cloud Messaging
//     messaging = FirebaseMessaging.instance;
    
//     // طلب الصلاحيات
//     await requestPermissions();
    
//     // تهيئة الإشعارات المحلية
//     await initializeLocalNotifications();
    
//     // التعامل مع الرسائل
//     await setupMessageHandlers();
//   }
  
//   static Future<void> requestPermissions() async {
//     NotificationSettings settings = await messaging.requestPermission(
//       alert: true,
//       announcement: false,
//       badge: true,
//       carPlay: false,
//       criticalAlert: false,
//       provisional: false,
//       sound: true,
//     );
    
//     print('إذن الإشعارات: ${settings.authorizationStatus}');
//   }
  
//   static Future<void> initializeLocalNotifications() async {
//     localNotifications = FlutterLocalNotificationsPlugin();
    
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('@mipmap/ic_launcher');
    
//     const DarwinInitializationSettings initializationSettingsIOS =
//         DarwinInitializationSettings(
//           requestAlertPermission: true,
//           requestBadgePermission: true,
//           requestSoundPermission: true,
//         );
    
//     const InitializationSettings initializationSettings =
//         InitializationSettings(
//           android: initializationSettingsAndroid,
//           iOS: initializationSettingsIOS,
//         );
    
//     await localNotifications.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse: onNotificationTap,
//     );
//   }
  
//   static Future<void> setupMessageHandlers() async {
//     // معالج الرسائل عندما يكون التطبيق مفتوحاً
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       showLocalNotification(message);
//     });
    
//     // معالج الرسائل عندما يكون التطبيق في الخلفية
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       handleNotificationTap(message);
//     });
    
//     // معالج الرسائل عندما يكون التطبيق مغلقاً
//     RemoteMessage? initialMessage = await messaging.getInitialMessage();
//     if (initialMessage != null) {
//       handleNotificationTap(initialMessage);
//     }
//   }
  
//   static Future<void> showLocalNotification(RemoteMessage message) async {
//     const AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//           'teacher_app_channel',
//           'إشعارات تطبيق المعلم',
//           channelDescription: 'إشعارات تطبيق إدارة المعلم',
//           importance: Importance.max,
//           priority: Priority.high,
//           showWhen: false,
//         );
    
//     const DarwinNotificationDetails iOSPlatformChannelSpecifics =
//         DarwinNotificationDetails();
    
//     const NotificationDetails platformChannelSpecifics = NotificationDetails(
//       android: androidPlatformChannelSpecifics,
//       iOS: iOSPlatformChannelSpecifics,
//     );
    
//     await localNotifications.show(
//       message.hashCode,
//       message.notification?.title ?? 'إشعار جديد',
//       message.notification?.body ?? '',
//       platformChannelSpecifics,
//       payload: message.data.toString(),
//     );
//   }
  
//   static void onNotificationTap(NotificationResponse response) {
//     handleNotificationTap(null, payload: response.payload);
//   }
  
//   static void handleNotificationTap(RemoteMessage? message, {String? payload}) {
//     // التنقل حسب نوع الإشعار
//     Map<String, dynamic> data = {};
    
//     if (message != null) {
//       data = message.data;
//     } else if (payload != null) {
//       // معالجة البيانات من payload
//     }
    
//     String? type = data['type'];
//     switch (type) {
//       case 'new_message':
//         Get.toNamed('/messaging');
//         break;
//       case 'new_assignment':
//         Get.toNamed('/assignments');
//         break;
//       case 'attendance_reminder':
//         Get.toNamed('/attendance');
//         break;
//       case 'new_excuse':
//         Get.toNamed('/excuses');
//         break;
//       default:
//         Get.toNamed('/dashboard');
//     }
//   }
  
//   static Future<String?> getToken() async {
//     return await messaging.getToken();
//   }
  
//   static Future<void> subscribeToTopic(String topic) async {
//     await messaging.subscribeToTopic(topic);
//   }
  
//   static Future<void> unsubscribeFromTopic(String topic) async {
//     await messaging.unsubscribeFromTopic(topic);
//   }
// }