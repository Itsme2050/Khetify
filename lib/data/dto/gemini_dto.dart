import 'dart:convert';

/// Gemini API Request DTO
class GeminiRequestDto {
  final List<GeminiContent> contents;
  final GeminiGenerationConfig? generationConfig;
  final List<GeminiSafetySetting>? safetySettings;

  GeminiRequestDto({
    required this.contents,
    this.generationConfig,
    this.safetySettings,
  });

  Map<String, dynamic> toJson() => {
        'contents': contents.map((c) => c.toJson()).toList(),
        if (generationConfig != null) 'generationConfig': generationConfig!.toJson(),
        if (safetySettings != null)
          'safetySettings': safetySettings!.map((s) => s.toJson()).toList(),
      };

  static GeminiRequestDto farmingQuery(String query) {
    return GeminiRequestDto(
      contents: [
        GeminiContent(
          role: 'user',
          parts: [
            GeminiPart(text: _buildFarmingPrompt(query)),
          ],
        ),
      ],
      generationConfig: GeminiGenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 800,
        topP: 0.95,
        topK: 40,
      ),
    );
  }

  /// Builds a context-rich farming prompt
  static String _buildFarmingPrompt(String query) {
    return '''You are Khetify AI, a friendly farming assistant for Indian farmers. 
Answer in simple Hindi-mixed English (Hinglish) when appropriate.
Keep answers practical, actionable, and tailored for small-scale Indian farmers.
Use emojis occasionally to make it friendly.

User query: $query

Provide specific advice about crops, seasons, regions, and Indian farming practices. 
If asked about pests, include organic solutions. If asked about weather, relate it to farming activities.
If asked about prices, mention current approximate Indian market rates.';
''';
  }
}

class GeminiContent {
  final String role;
  final List<GeminiPart> parts;

  GeminiContent({required this.role, required this.parts});

  Map<String, dynamic> toJson() => {
        'role': role,
        'parts': parts.map((p) => p.toJson()).toList(),
      };
}

class GeminiPart {
  final String text;

  GeminiPart({required this.text});

  Map<String, dynamic> toJson() => {'text': text};
}

class GeminiGenerationConfig {
  final double temperature;
  final int maxOutputTokens;
  final double topP;
  final int topK;

  GeminiGenerationConfig({
    required this.temperature,
    required this.maxOutputTokens,
    required this.topP,
    required this.topK,
  });

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'maxOutputTokens': maxOutputTokens,
        'topP': topP,
        'topK': topK,
      };
}

class GeminiSafetySetting {
  final String category;
  final String threshold;

  GeminiSafetySetting({required this.category, required this.threshold});

  Map<String, dynamic> toJson() => {
        'category': category,
        'threshold': threshold,
      };
}

/// Gemini API Response DTO
class GeminiResponseDto {
  final List<GeminiCandidate>? candidates;
  final GeminiPromptFeedback? promptFeedback;

  GeminiResponseDto({this.candidates, this.promptFeedback});

  factory GeminiResponseDto.fromJson(Map<String, dynamic> json) {
    return GeminiResponseDto(
      candidates: (json['candidates'] as List<dynamic>?)
          ?.map((c) => GeminiCandidate.fromJson(c as Map<String, dynamic>))
          .toList(),
      promptFeedback: json['promptFeedback'] != null
          ? GeminiPromptFeedback.fromJson(json['promptFeedback'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Extract the text response
  String? get text => candidates?.first.content?.parts.first.text;
}

class GeminiCandidate {
  final GeminiContent? content;
  final String? finishReason;
  final double? avgLogprobs;

  GeminiCandidate({this.content, this.finishReason, this.avgLogprobs});

  factory GeminiCandidate.fromJson(Map<String, dynamic> json) {
    return GeminiCandidate(
      content: json['content'] != null
          ? GeminiContent.fromJson(json['content'] as Map<String, dynamic>)
          : null,
      finishReason: json['finishReason'] as String?,
      avgLogprobs: (json['avgLogprobs'] as num?)?.toDouble(),
    );
  }
}

// Extension to parse from JSON (for response)
extension GeminiContentFromJson on GeminiContent {
  static GeminiContent fromJson(Map<String, dynamic> json) {
    return GeminiContent(
      role: json['role'] as String? ?? 'model',
      parts: (json['parts'] as List<dynamic>?)
              ?.map((p) => GeminiPart.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

extension GeminiPartFromJson on GeminiPart {
  static GeminiPart fromJson(Map<String, dynamic> json) {
    return GeminiPart(text: json['text'] as String? ?? '');
  }
}

class GeminiPromptFeedback {
  final List<dynamic>? safetyRatings;

  GeminiPromptFeedback({this.safetyRatings});

  factory GeminiPromptFeedback.fromJson(Map<String, dynamic> json) {
    return GeminiPromptFeedback(
      safetyRatings: json['safetyRatings'] as List<dynamic>?,
    );
  }
}
