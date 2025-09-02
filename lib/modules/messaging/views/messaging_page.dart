import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/messaging_controller.dart';
import '../../../data/models/message_model.dart';

class MessagingPage extends StatelessWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MessagingController());
    final messageController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الرسائل والتواصل'),
      ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.messages.isEmpty) {
                return  Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.message_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'لا توجد رسائل',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'ابدأ محادثة جديدة',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[controller.messages.length - 1 - index];
                  return _MessageBubble(message: message);
                },
              );
            }),
          ),

          // حقل إدخال الرسالة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالتك هنا...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    maxLines: null,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    // إرفاق ملف
                    Get.snackbar('قريباً', 'إرفاق الملفات سيكون متاحاً قريباً');
                  },
                  icon: const Icon(Icons.attach_file),
                ),
                IconButton(
                  onPressed: () {
                    if (messageController.text.trim().isNotEmpty) {
                      controller.sendMessage(
                        classId: 1, // سيتم تحديثه حسب الفصل المحدد
                        content: messageController.text.trim(),
                      );
                      messageController.clear();
                    }
                  },
                  icon: const Icon(Icons.send),
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.senderId == 1; // سيتم تحديثه حسب المعلم الحالي
    final cs = Theme.of(context).colorScheme;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isMe ? cs.primary : cs.surface,
            borderRadius: BorderRadius.circular(20).copyWith(
              bottomRight: isMe ? const Radius.circular(4) : null,
              bottomLeft: isMe ? null : const Radius.circular(4),
            ),
            border: isMe ? null : Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.type != MessageType.text)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    _getTypeIcon(message.type),
                    style: TextStyle(
                      fontSize: 12,
                      color: isMe ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ),
              Text(
                message.content,
                style: TextStyle(
                  color: isMe ? Colors.white : cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 10,
                  color: isMe ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeIcon(MessageType type) {
    switch (type) {
      case MessageType.text:
        return '';
      case MessageType.image:
        return ' صورة';
      case MessageType.file:
        return ' ملف';
      case MessageType.audio:
        return ' رسالة صوتية';
         default:
      throw Exception('نوع رسالة غير معروف: $type');
    }
    
  }
}