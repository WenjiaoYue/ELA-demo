// lib/models/chat_message.dart
class ChatMessage {
  final int? id;
  final String content;
  final String role; // 'user' 或 'assistant'
  final String timestamp;

  ChatMessage({
    this.id,
    required this.content,
    required this.role,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'role': role,
      'timestamp': timestamp,
    };
  }
}