import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/repositories/chat_repository.dart';
import 'package:khetify/domain/models/chat_model.dart';
import 'package:khetify/data/models/pending_operation.dart';
import 'package:khetify/presentation/providers/connectivity_provider.dart';
import 'package:khetify/core/services/connectivity_service.dart';

class ChatNotifier extends StateNotifier<AsyncValue<List<ChatMessage>>> {
  final ChatRepository _repository;
  final Ref _ref;

  ChatNotifier(this._ref)
      : _repository = ChatRepository(),
        super(const AsyncValue.data([])) {
    _loadMessages();
  }

  void _loadMessages() {
    final history = _repository.loadHistory();
    state = AsyncValue.data(history);
  }

  /// Send a message to the AI assistant and get a response
  Future<void> sendMessage(String content) async {
    final currentMessages = List<ChatMessage>.from(state.value ?? []);

    // Create user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );

    final isOffline = _ref.read(isOfflineProvider);

    state = AsyncValue.data([...currentMessages, userMessage]);

    // If offline, queue the message for later sync
    if (isOffline) {
      _ref.read(syncManagerProvider).queueOperation(
        PendingOperation(
          id: 'chat_${userMessage.id}',
          type: OperationType.chatMessage,
          createdAt: DateTime.now(),
          payload: {'content': content, 'messageId': userMessage.id},
        ),
      );
    }

    // Show loading indicator
    final loadingMessage = ChatMessage(
      id: 'loading',
      content: '',
      type: MessageType.ai,
      timestamp: DateTime.now(),
      isLoading: true,
    );
    state = AsyncValue.data([...currentMessages, userMessage, loadingMessage]);

    try {
      // Get AI response from Gemini API (with local fallback)
      final aiMessage = await _repository.sendToAi(content);

      // Save AI response
      _repository.saveMessage(aiMessage);

      // Update state (remove loading, add AI response)
      final updatedMessages = [
        ...currentMessages,
        userMessage,
        aiMessage,
      ];
      state = AsyncValue.data(updatedMessages);

      // Batch save all messages for consistency
      _repository.saveMessages(updatedMessages);
    } catch (e) {
      // Remove loading message on error
      final messagesWithoutLoading = (state.value ?? [])
          .where((m) => !m.isLoading)
          .toList();

      // Add fallback error message
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content:
            'क्षमा करें, मैं अभी उत्तर नहीं दे पा रहा हूँ। कृपया अपने इंटरनेट कनेक्शन की जाँच करें और फिर से पूछें। 🌾',
        type: MessageType.ai,
        timestamp: DateTime.now(),
      );

      state = AsyncValue.data([...messagesWithoutLoading, errorMessage]);
    }
  }

  /// Clear all chat history
  void clearChat() {
    _repository.clearHistory();
    state = const AsyncValue.data([]);
  }

  /// Reload messages from storage
  void reloadMessages() {
    _loadMessages();
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, AsyncValue<List<ChatMessage>>>(
  (ref) => ChatNotifier(ref),
);
