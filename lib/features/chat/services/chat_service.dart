import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../auth/services/auth_service.dart';

/// Chat service - handles messaging
class ChatService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AuthService _authService = AuthService();
  final _uuid = const Uuid();

  /// Get all messages
  Future<List<ChatMessage>> getMessages() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return [];

      final db = await _dbHelper.database;
      final maps = await db.query(
        'chat_messages',
        where: 'user_id = ?',
        whereArgs: [user.userId],
        orderBy: 'timestamp ASC',
        limit: 100, // Last 100 messages
      );

      return maps.map((map) => ChatMessage.fromMap(map)).toList();
    } catch (e) {
      // Error getting messages
      return [];
    }
  }

  /// Send a message
  Future<bool> sendMessage(String message) async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return false;

      final messageId = 'msg_${_uuid.v4()}';
      final db = await _dbHelper.database;

      await db.insert('chat_messages', {
        'message_id': messageId,
        'user_id': user.userId,
        'coach_id': user.assignedCoach ?? 'coach_default',
        'sender': 'user',
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
        'read': 0,
        'synced': 0, // Mark as not synced to Google Sheets
      });

      return true;
    } catch (e) {
      // Error sending message
      return false;
    }
  }
}

/// Chat message model
class ChatMessage {
  final String message;
  final String sender;
  final DateTime timestamp;

  ChatMessage({
    required this.message,
    required this.sender,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'sender': sender,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      message: map['message'] as String,
      sender: map['sender'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}

