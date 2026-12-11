enum MessageType { user, ai, system }

enum ChatCategory {
  general,
  pestDisease,
  cropAdvice,
  weather,
  soil,
  market,
}

class ChatMessage {
  final String id;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final ChatCategory category;
  final bool isVoiceMessage;
  final String? audioPath;
  final bool isLoading;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.category = ChatCategory.general,
    this.isVoiceMessage = false,
    this.audioPath,
    this.isLoading = false,
  });

  ChatMessage copyWith({
    String? id,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    ChatCategory? category,
    bool? isVoiceMessage,
    String? audioPath,
    bool? isLoading,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      isVoiceMessage: isVoiceMessage ?? this.isVoiceMessage,
      audioPath: audioPath ?? this.audioPath,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  // Sample welcome message
  static const welcome = ChatMessage(
    id: 'welcome',
    content: 'Namaste! 🌾 I\'m your AI farming assistant. Ask me anything about farming, crops, pest control, or weather!',
    type: MessageType.ai,
    timestamp: DateTime(2026, 7, 21, 5, 30),
    category: ChatCategory.general,
  );

  // Sample suggestions
  static const List<String> suggestions = [
    'What crops should I sow this season?',
    'How to control pest in tomato crop?',
    'What fertilizer is best for wheat?',
    'Weather forecast for next week',
    'Market price of crops today',
    'How to improve soil quality?',
  ];

  static const List<Map<String, String>> quickReplies = [
    {'icon': '🌱', 'text': 'Crop Advice'},
    {'icon': '🐛', 'text': 'Pest Control'},
    {'icon': '🌤️', 'text': 'Weather'},
    {'icon': '💰', 'text': 'Market Price'},
    {'icon': '🧪', 'text': 'Soil Test'},
    {'icon': '💧', 'text': 'Irrigation'},
  ];
}
