// lib/chat_message.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String role;
  final String text;

  ChatMessage({required this.role, required this.text});

  Map<String, dynamic> toMap() => {
    'role': role,
    'text': text,
    'timestamp': FieldValue.serverTimestamp(),
  };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    role: map['role'] as String? ?? '',
    text: map['text'] as String? ?? '',
  );
}

class ChatSession {
  final String id;
  final String title;
  final List<ChatMessage> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'createdAt': FieldValue.serverTimestamp(),
    'messages': messages.map((m) => m.toMap()).toList(),
  };

  factory ChatSession.fromMap(String id, Map<String, dynamic> data) {
    final raw = data['messages'];
    final msgs = <ChatMessage>[];
    if (raw is List) {
      for (var e in raw.whereType<Map<String, dynamic>>()) {
        msgs.add(ChatMessage.fromMap(e));
      }
    }
    return ChatSession(
      id: id,
      title: data['title'] as String? ?? '',
      messages: msgs,
    );
  }
}
