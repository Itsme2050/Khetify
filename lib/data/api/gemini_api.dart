import 'dart:convert';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/data/api/api_client.dart';
import 'package:khetify/data/dto/gemini_dto.dart';

class GeminiApi {
  final ApiClient _client;
  static const String _model = 'gemini-pro';

  GeminiApi()
      : _client = ApiClient(
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
        );

  /// Send a chat message and get AI response
  Future<String> sendMessage(String message) async {
    try {
      final requestDto = GeminiRequestDto.farmingQuery(message);

      final response = await _client.post(
        '/models/$_model:generateContent',
        queryParameters: {
          'key': AppConstants.geminiApiKey,
        },
        data: requestDto.toJson(),
      );

      final responseDto = GeminiResponseDto.fromJson(
        response.data as Map<String, dynamic>,
      );

      return responseDto.text ?? _getLocalFallback(message);
    } on ApiException {
      // If Gemini API fails, fall back to local responses
      return _getLocalFallback(message);
    } catch (e) {
      return _getLocalFallback(message);
    }
  }

  /// Local fallback responses when API is unavailable
  String _getLocalFallback(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('crop') &&
        (lowerQuery.contains('sow') || lowerQuery.contains('plant'))) {
      return '🌾 Based on the current season, I recommend these crops:\n\n'
          '• **Kharif** (Monsoon): Rice, Cotton, Groundnut, Sugarcane\n'
          '• **Rabi** (Winter): Wheat, Mustard, Gram, Peas\n'
          '• **Zaid** (Summer): Watermelon, Cucumber, Fodder\n\n'
          'Tell me your soil type and region for personalized advice!';
    }

    if (lowerQuery.contains('pest') || lowerQuery.contains('disease')) {
      return '🐛 **Natural Pest Control Methods:**\n\n'
          '• **Neem Spray**: 5ml neem oil + 1L water - for most pests\n'
          '• **Garlic Spray**: Crush 10 garlic cloves in 1L water, strain & spray\n'
          '• **Tobacco Water**: Soak 100g tobacco in 1L water for 24hrs\n'
          '• **Dish Soap**: 1 tsp mild soap in 1L water for soft-bodied insects\n\n'
          'Which crop is affected? I can give specific advice!';
    }

    if (lowerQuery.contains('fertilizer') || lowerQuery.contains('manure')) {
      return '🧪 **Fertilizer Guide for Indian Farmers:**\n\n'
          '🌱 **Organic Options:**\n'
          '• Vermicompost: 5 tonnes/acre\n'
          '• FYM (Farm Yard Manure): 10-15 tonnes/acre\n'
          '• Green Manure: Sunhemp or Dhaincha\n\n'
          '🧪 **Chemical (NPK per acre):**\n'
          '• Rice: 120:60:40 kg\n'
          '• Wheat: 120:60:40 kg\n'
          '• Cotton: 80:40:40 kg\n\n'
          '⚠️ Always do soil test before applying!';
    }

    if (lowerQuery.contains('weather') || lowerQuery.contains('rain')) {
      return '🌤️ For accurate weather updates, please check the Weather section in the app.\n\n'
          '**General Farm Advisory:**\n'
          '• ☀️ Sunny: Good for harvesting and spraying\n'
          '• 🌧️ Rainy: Avoid fertilizer/pesticide application\n'
          '• 💨 Windy: Delay spraying operations\n'
          '• 🌡️ Hot (>35°C): Irrigate in evening hours';
    }

    if (lowerQuery.contains('price') ||
        lowerQuery.contains('market') ||
        lowerQuery.contains('sell') ||
        lowerQuery.contains('rate')) {
      return '💰 **Approximate Market Prices (per quintal):**\n\n'
          '• Paddy (Common): ₹2,040\n'
          '• Wheat: ₹2,150\n'
          '• Cotton: ₹7,000+\n'
          '• Tomato: ₹1,500-3,000\n'
          '• Onion: ₹2,500-4,000\n'
          '• Potato: ₹800-1,500\n\n'
          '📱 Check e-NAM portal for real-time mandi prices!';
    }

    if (lowerQuery.contains('soil')) {
      return '🌍 **Soil Health Management:**\n\n'
          '1. 📋 **Test every 2 years** - Soil testing is free at govt labs\n'
          '2. 🌱 **Add organic matter** - Compost, FYM, green manure\n'
          '3. 🔄 **Crop rotation** - Rotate legumes with cereals\n'
          '4. 🌿 **Mulching** - Use crop residue to retain moisture\n'
          '5. 🧪 **Lime application** - For acidic soils (pH < 5.5)\n\n'
          '💧 Good soil = 30% higher yield!';
    }

    if (lowerQuery.contains('irrigation') || lowerQuery.contains('water')) {
      return '💧 **Smart Irrigation Tips:**\n\n'
          '• **Drip Irrigation**: Best for vegetables, 40% water saving\n'
          '• **Sprinkler**: Good for wheat, pulses\n'
          '• **Flood irrigation**: Traditional for paddy\n\n'
          '⏰ **Best Time to Water:**\n'
          '• Summer: Early morning or evening\n'
          '• Winter: Mid-day (11am-2pm)\n'
          '• Monsoon: Only if needed\n\n'
          '💰 Get subsidy on drip/sprinkler - up to 50%!';
    }

    return '🌾 Namaste! I\'m your Khetify farming assistant.\n\n'
        'I can help you with:\n'
        '🌱 Crop recommendations for your region\n'
        '🐛 Pest & disease control (organic & chemical)\n'
        '🧪 Fertilizer schedules and soil management\n'
        '🌤️ Weather-based farm planning\n'
        '💰 Market prices and selling advice\n\n'
        'What would you like to know about your farm? 😊';
  }
}
