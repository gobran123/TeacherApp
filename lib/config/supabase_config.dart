import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // يجب إضافة URL و Anon Key الخاصين بمشروع Supabase
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  
  static late SupabaseClient client;
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: true,
    );
    client = Supabase.instance.client;
  }
  
  // الحصول على العميل
  static SupabaseClient get supabase => client;
  
  // التحقق من الاتصال
  static bool get isConnected => client.auth.currentUser != null;
  
  // الحصول على المستخدم الحالي
  static User? get currentUser => client.auth.currentUser;
  
  // الحصول على معرف المستخدم
  static String? get userId => client.auth.currentUser?.id;
}