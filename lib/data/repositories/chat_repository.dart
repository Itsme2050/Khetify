import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';
import 'package:khetify/data/api/gemini_api.dart';
import 'package:khetify/data/api/api_client.dart';
import 'package:khetify/domain/models/chat_model.dart';

/// Manages chat history with Hive persistence and Gemini AI integration
class ChatRepository {
  final GeminiApi _geminiApi;
  final ApiClient _client;
  static const int _maxHistoryItems = 100;

  ChatRepository()
      : _geminiApi = GeminiApi(),
        _client = ApiClient(baseUrl: ''); // Dummy for connectivity check

  /// Load chat history from Storage
  List<ChatMessage> loadHistory() {
    try {
      final historyJson = (Storage.get<List<dynamic>>(
        AppConstants.chatBox, 'messages',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      if (historyJson.isEmpty) {
        return [ChatMessage.welcome];
      }

      final messages = historyJson
          .map((json) => _deserializeMessage(json))
          .where((m) => m != null)
          .cast<ChatMessage>()
          .toList();

      if (messages.isEmpty) {
        return [ChatMessage.welcome];
      }

      return messages;
    } catch (e) {
      return [ChatMessage.welcome];
    }
  }

  /// Save message to local storage
  void saveMessage(ChatMessage message) {
    try {
      final historyJson = (Storage.get<List<dynamic>>(
        AppConstants.chatBox, 'messages',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      historyJson.add(_serializeMessage(message));

      // Trim history to max items
      if (historyJson.length > _maxHistoryItems) {
        historyJson.removeRange(0, historyJson.length - _maxHistoryItems);
      }

      Storage.set(AppConstants.chatBox, 'messages', historyJson);
    } catch (_) {}
  }

  /// Save multiple messages at once (batch)
  void saveMessages(List<ChatMessage> messages) {
    try {
      final serialized = messages
          .map((m) => _serializeMessage(m))
          .toList();
      Storage.set(AppConstants.chatBox, 'messages', serialized);
    } catch (_) {}
  }

  /// Clear all chat history
  void clearHistory() {
    Storage.delete(AppConstants.chatBox, 'messages');
  }

  /// Send message to AI and get response
  Future<ChatMessage> sendToAi(String userMessage) async {
    final response = await _geminiApi.sendMessage(userMessage);

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: response,
      type: MessageType.ai,
      timestamp: DateTime.now(),
    );
  }

  /// Serialize message to JSON string
  String _serializeMessage(ChatMessage message) {
    final map = {
      'id': message.id,
      'content': message.content,
      'type': message.type.index,
      'timestamp': message.timestamp.millisecondsSinceEpoch,
      'category': message.category.index,
    };
    return jsonEncode(map);
  }

  /// Deserialize JSON string to ChatMessage
  ChatMessage? _deserializeMessage(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return ChatMessage(
        id: map['id'] as String,
        content: map['content'] as String,
        type: MessageType.values[map['type'] as int],
        timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
        category: ChatCategory.values[map['category'] as int? ?? 0],
      );
    } catch (_) {
      return null;
    }
  }
}

/// Riverpod provider for ChatRepository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});
