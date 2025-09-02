import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/supabase_config.dart';
import '../../data/models/message_model.dart';
import '../services/enhanced_auth_service.dart';

class RealtimeMessagingService extends GetxService {
  late RealtimeChannel _messagesChannel;
  late RealtimeChannel _conversationsChannel;
  
  final RxList<MessageModel> _messages = <MessageModel>[].obs;
  final RxList<ConversationModel> _conversations = <ConversationModel>[].obs;
  final RxBool _isConnected = false.obs;
  
  // Getters
  List<MessageModel> get messages => _messages;
  List<ConversationModel> get conversations => _conversations;
  bool get isConnected => _isConnected.value;
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await initializeRealtimeConnection();
  }
  
  @override
  void onClose() {
    _messagesChannel.unsubscribe();
    _conversationsChannel.unsubscribe();
    super.onClose();
  }
  
  Future<void> initializeRealtimeConnection() async {
    try {
      final currentUser = Get.find<EnhancedAuthService>().user;
      if (currentUser == null) return;
      
      // الاشتراك في قناة الرسائل
      _messagesChannel = SupabaseConfig.supabase.channel('messages')
        ..on(
          RealtimeListenTypes.postgresChanges,
          ChannelFilter(
            event: '*',
            schema: 'public',
            table: 'messages',
            filter: 'receiver_id=eq.${currentUser.id}',
          ),
          (payload, [ref]) => _handleMessageUpdate(payload),
        )
        ..subscribe((status, [ref]) {
          if (status == 'SUBSCRIBED') {
            print('تم الاشتراك في قناة الرسائل');
            _isConnected.value = true;
          }
        });
      
      // الاشتراك في قناة المحادثات
      _conversationsChannel = SupabaseConfig.supabase.channel('conversations')
        ..on(
          RealtimeListenTypes.postgresChanges,
          ChannelFilter(
            event: '*',
            schema: 'public',
            table: 'conversations',
            filter: 'teacher_id=eq.${currentUser.id}',
          ),
          (payload, [ref]) => _handleConversationUpdate(payload),
        )
        ..subscribe();
      
      // تحميل المحادثات والرسائل الأولية
      await loadConversations();
      
    } catch (e) {
      print('خطأ في تهيئة اتصال Realtime: $e');
      _isConnected.value = false;
    }
  }
  
  void _handleMessageUpdate(Map<String, dynamic> payload) {
    try {
      final eventType = payload['eventType'] as String;
      final record = payload['new'] ?? payload['old'];
      
      if (record == null) return;
      
      final message = MessageModel.fromMap(record);
      
      switch (eventType) {
        case 'INSERT':
          _messages.add(message);
          _updateConversationLastMessage(message);
          _playNotificationSound();
          break;
        case 'UPDATE':
          int index = _messages.indexWhere((m) => m.id == message.id);
          if (index != -1) {
            _messages[index] = message;
          }
          break;
        case 'DELETE':
          _messages.removeWhere((m) => m.id == message.id);
          break;
      }
    } catch (e) {
      print('خطأ في معالجة تحديث الرسالة: $e');
    }
  }
  
  void _handleConversationUpdate(Map<String, dynamic> payload) {
    try {
      final eventType = payload['eventType'] as String;
      final record = payload['new'] ?? payload['old'];
      
      if (record == null) return;
      
      final conversation = ConversationModel.fromMap(record);
      
      switch (eventType) {
        case 'INSERT':
          _conversations.add(conversation);
          break;
        case 'UPDATE':
          int index = _conversations.indexWhere((c) => c.id == conversation.id);
          if (index != -1) {
            _conversations[index] = conversation;
          }
          break;
        case 'DELETE':
          _conversations.removeWhere((c) => c.id == conversation.id);
          break;
      }
    } catch (e) {
      print('خطأ في معالجة تحديث المحادثة: $e');
    }
  }
  
  // إرسال رسالة نصية
  Future<MessageModel?> sendTextMessage({
    required String receiverId,
    required String content,
    String? conversationId,
    String? replyToId,
  }) async {
    try {
      final currentUser = Get.find<EnhancedAuthService>().user;
      if (currentUser == null) return null;
      
      // إنشاء المحادثة إذا لم تكن موجودة
      conversationId ??= await _getOrCreateConversation(receiverId);
      
      final message = MessageModel(
        senderId: currentUser.id,
        receiverId: receiverId,
        conversationId: conversationId,
        content: content,
        type: MessageType.text,
        createdAt: DateTime.now(),
        replyToId: replyToId, classId: 1,
      );
      
      final response = await SupabaseConfig.supabase
          .from('messages')
          .insert(message.toMap())
          .select()
          .single();
      
      final sentMessage = MessageModel.fromMap(response);
      _messages.add(sentMessage);
      
      return sentMessage;
    } catch (e) {
      print('خطأ في إرسال الرسالة: $e');
      Get.snackbar('خطأ', 'فشل في إرسال الرسالة');
      return null;
    }
  }
  
  // إرسال رسالة بملف
  Future<MessageModel?> sendFileMessage({
    required String receiverId,
    required String filePath,
    required String fileName,
    required MessageType type,
    String? content,
    String? conversationId,
  }) async {
    try {
      final currentUser = Get.find<EnhancedAuthService>().user;
      if (currentUser == null) return null;
      
      conversationId ??= await _getOrCreateConversation(receiverId);
      
      final message = MessageModel(
        senderId: currentUser.id,
        receiverId: receiverId,
        conversationId: conversationId,
        content: content ?? fileName,
        type: type,
        filePath: filePath,
        fileName: fileName,
        createdAt: DateTime.now(), classId: 2,
      );
      
      final response = await SupabaseConfig.supabase
          .from('messages')
          .insert(message.toMap())
          .select()
          .single();
      
      final sentMessage = MessageModel.fromMap(response);
      _messages.add(sentMessage);
      
      return sentMessage;
    } catch (e) {
      print('خطأ في إرسال رسالة الملف: $e');
      Get.snackbar('خطأ', 'فشل في إرسال الملف');
      return null;
    }
  }
  
  // تحميل المحادثات
  Future<void> loadConversations() async {
    try {
      final currentUser = Get.find<EnhancedAuthService>().user;
      if (currentUser == null) return;
      
      final response = await SupabaseConfig.supabase
          .from('conversations')
          .select()
          .eq('teacher_id', currentUser.id)
          .order('last_message_at', ascending: false);
      
      _conversations.assignAll(
        response.map((data) => ConversationModel.fromMap(data)).toList(),
      );
    } catch (e) {
      print('خطأ في تحميل المحادثات: $e');
    }
  }
  
  // تحميل رسائل محادثة معينة
  Future<List<MessageModel>> loadMessages(String conversationId) async {
    try {
      final response = await SupabaseConfig.supabase
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);
      
      return response.map((data) => MessageModel.fromMap(data)).toList();
    } catch (e) {
      print('خطأ في تحميل الرسائل: $e');
      return [];
    }
  }
  
  // تحديد الرسالة كمقروءة
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await SupabaseConfig.supabase
          .from('messages')
          .update({'is_read': true, 'read_at': DateTime.now().toIso8601String()})
          .eq('id', messageId);
    } catch (e) {
      print('خطأ في تحديد الرسالة كمقروءة: $e');
    }
  }
  
  // تحديد كل رسائل المحادثة كمقروءة
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      final currentUser = Get.find<EnhancedAuthService>().user;
      if (currentUser == null) return;
      
      await SupabaseConfig.supabase
          .from('messages')
          .update({'is_read': true, 'read_at': DateTime.now().toIso8601String()})
          .eq('conversation_id', conversationId)
          .eq('receiver_id', currentUser.id)
          .eq('is_read', false);
      
      // تحديث عداد الرسائل غير المقروءة
      await SupabaseConfig.supabase
          .from('conversations')
          .update({'unread_count': 0})
          .eq('id', conversationId);
    } catch (e) {
      print('خطأ في تحديد المحادثة كمقروءة: $e');
    }
  }
  
  // الحصول على أو إنشاء محادثة
  Future<String> _getOrCreateConversation(String parentId) async {
    final currentUser = Get.find<EnhancedAuthService>().user;
    if (currentUser == null) throw Exception('المستخدم غير مسجل الدخول');
    
    // البحث عن محادثة موجودة
    final existingConversation = await SupabaseConfig.supabase
        .from('conversations')
        .select()
        .eq('teacher_id', currentUser.id)
        .eq('parent_id', parentId)
        .maybeSingle();
    
    if (existingConversation != null) {
      return existingConversation['id'].toString();
    }
    
    // إنشاء محادثة جديدة
    final newConversation = ConversationModel(
      teacherId: currentUser.id,
      parentId: parentId,
      createdAt: DateTime.now(),
    );
    
    final response = await SupabaseConfig.supabase
        .from('conversations')
        .insert(newConversation.toMap())
        .select()
        .single();
    
    return response['id'].toString();
  }
  
  // تحديث آخر رسالة في المحادثة
  void _updateConversationLastMessage(MessageModel message) {
    int index = _conversations.indexWhere(
      (c) => c.id == message.conversationId,
    );
    
    if (index != -1) {
      _conversations[index] = _conversations[index].copyWith(
        lastMessage: message.content,
        lastMessageAt: message.createdAt,
        unreadCount: _conversations[index].unreadCount + 1,
      );
    }
  }
  
  // تشغيل صوت الإشعار
  void _playNotificationSound() {
    // TODO: تشغيل صوت الإشعار
  }
  
  // حذف رسالة
  Future<bool> deleteMessage(String messageId) async {
    try {
      await SupabaseConfig.supabase
          .from('messages')
          .delete()
          .eq('id', messageId);
      
      _messages.removeWhere((m) => m.id == messageId);
      return true;
    } catch (e) {
      print('خطأ في حذف الرسالة: $e');
      return false;
    }
  }
  
  // البحث في الرسائل
  List<MessageModel> searchMessages(String query) {
    return _messages
        .where((message) => 
            message.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}