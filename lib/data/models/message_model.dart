class MessageModel {
  final String? id;
  final String senderId;
  final String receiverId;
  final String? conversationId;
  final String content;
  final MessageType type;
  final String? filePath;
  final String? fileName;
  final int? fileSize;
  final bool isRead;
  final bool isDelivered;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? replyToId;
final int classId;  
final String? attachmentUrl;

  MessageModel({
    this.id,
    required this.senderId,
    required this.receiverId,
    this.conversationId,
    required this.content,
    this.type = MessageType.text,
    this.filePath,
    this.fileName,
    this.fileSize,
    this.isRead = false,
    this.isDelivered = false,
    required this.createdAt,
    this.readAt,
    this.replyToId,
     required this.classId,
  this.attachmentUrl,
  
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'conversation_id': conversationId,
      'content': content,
      'type': type.name,
      'file_path': filePath,
      'file_name': fileName,
      'file_size': fileSize,
      'is_read': isRead,
      'is_delivered': isDelivered,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
      'reply_to_id': replyToId,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id']?.toString(),
      senderId: map['sender_id'] ?? '',
      receiverId: map['receiver_id'] ?? '',
      conversationId: map['conversation_id'],
      content: map['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => MessageType.text,
      ),
      
    classId: map['class_id'] ?? 0,   
      filePath: map['file_path'],
      fileName: map['file_name'],
      fileSize: map['file_size'],
      isRead: map['is_read'] ?? false,
      isDelivered: map['is_delivered'] ?? false,
      createdAt: DateTime.parse(map['created_at']),
      readAt: map['read_at'] != null ? DateTime.parse(map['read_at']) : null,
      replyToId: map['reply_to_id'],
    );
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? conversationId,
    String? content,
    MessageType? type,
    String? filePath,
    String? fileName,
    int? fileSize,
    bool? isRead,
    bool? isDelivered,
    DateTime? createdAt,
    DateTime? readAt,
    String? replyToId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      conversationId: conversationId ?? this.conversationId,
      content: content ?? this.content,
      type: type ?? this.type,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      isRead: isRead ?? this.isRead,
      isDelivered: isDelivered ?? this.isDelivered,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      replyToId: replyToId ?? this.replyToId,
       classId: classId,              // 👈 جديد
    attachmentUrl: attachmentUrl ?? this.attachmentUrl, // 👈 جديد
    );
  }
}

enum MessageType {
  text,
  image,
  audio,
  file,
  video,
  location,
}

class ConversationModel {
  final String? id;
  final String teacherId;
  final String parentId;
  final String? studentId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isArchived;
  final DateTime createdAt;

  ConversationModel({
    this.id,
    required this.teacherId,
    required this.parentId,
    this.studentId,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isArchived = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'parent_id': parentId,
      'student_id': studentId,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'unread_count': unreadCount,
      'is_archived': isArchived,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id']?.toString(),
      teacherId: map['teacher_id'] ?? '',
      parentId: map['parent_id'] ?? '',
      studentId: map['student_id'],
      lastMessage: map['last_message'],
      lastMessageAt: map['last_message_at'] != null 
          ? DateTime.parse(map['last_message_at']) 
          : null,
      unreadCount: map['unread_count'] ?? 0,
      isArchived: map['is_archived'] ?? false,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  ConversationModel copyWith({
    String? id,
    String? teacherId,
    String? parentId,
    String? studentId,
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isArchived,
    DateTime? createdAt,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      parentId: parentId ?? this.parentId,
      studentId: studentId ?? this.studentId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}