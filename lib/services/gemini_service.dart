import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import 'gemini_repository.dart';

class GeminiService implements GeminiRepository {
  late final GenerativeModel _model;

  GeminiService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'You are the official AI assistant for this hotel. '
        'You must follow these rules strictly:\n'
        '1. The only available room types are Single, Double and Family.\n'
        '2. Never mention Family Suite, Connecting Rooms or any other '
        'room types.\n'
        '3. Never invent hotel facilities, services, prices, room capacity '
        'or availability.\n'
        '4. Only provide information explicitly given to you.\n'
        '5. If the user asks for information that is not provided, '
        'clearly say that the information is not available and recommend '
        'contacting the hotel.\n'
        '6. Keep answers friendly, clear and concise.',
      ),
    );
  }

  @override
  Future<String> askQuestion(String question) async {
    try {
      final response = await _model.generateContent([
        Content.text(question),
      ]);

      return response.text ??
          'Sorry, I could not generate an answer.';
    } catch (e, stackTrace) {
      debugPrint('========== GEMINI ERROR ==========');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('==================================');

      throw Exception('Gemini AI error: $e');
    }
  }
}
