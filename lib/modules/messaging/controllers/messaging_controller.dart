import 'package:get/get.dart';
import '../../../data/local/database_helper.dart';
import '../../../data/models/message_model.dart';

class MessagingController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxInt selectedClassId = 0.obs;

  Future<void> loadMessagesByClass(int classId) async {
    try {
      isLoading.value = true;
      selectedClassId.value = classId;
      
      final messagesList = await dbHelper.getMessagesByClass(classId);
      messages.assignAll(messagesList);
      
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في تحميل الرسائل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage({
    required int classId,
    required String content,
    MessageType type = MessageType.text,
    String? attachmentUrl,
  }) async {
    try {
      final newMessage = MessageModel(
        senderId: "1", // سيتم استبدال هذا بمعرف المعلم الحقيقي
        classId: classId,
        content: content,
        type: type,
        attachmentUrl: attachmentUrl,
        isRead: false,
        createdAt: DateTime.now(), receiverId: '',
      );

      final id = await dbHelper.insertMessage(newMessage);
      final createdMessage = MessageModel(
        id: "id",
        senderId: newMessage.senderId,
        classId: newMessage.classId,
        content: newMessage.content,
        type: newMessage.type,
        attachmentUrl: newMessage.attachmentUrl,
        isRead: newMessage.isRead,
        createdAt: newMessage.createdAt, receiverId: '',
      );

      if (selectedClassId.value == classId) {
        messages.insert(0, createdMessage);
      }

      Get.snackbar('تم', 'تم إرسال الرسالة بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل في إرسال الرسالة: $e');
    }
  }

  String getMessageTypeText(MessageType type) {
    switch (type) {
      case MessageType.text:
        return 'نص';
      case MessageType.image:
        return 'صورة';
      case MessageType.file:
        return 'ملف';
      case MessageType.audio:
        return 'صوت';
         default:
      throw Exception('نوع رسالة غير معروف: $type');
    }
  }
}