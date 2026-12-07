import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

void main() {
  test('returns generated text and forwards the question', () async {
    String? receivedQuestion;
    final service = GeminiService(
      generateContent: (question) async {
        receivedQuestion = question;
        return 'The Double Room is suitable.';
      },
    );

    expect(await service.askQuestion('Which room should I book?'),
        'The Double Room is suitable.');
    expect(receivedQuestion, 'Which room should I book?');
  });

  test('returns a fallback when the model has no text', () async {
    final service = GeminiService(generateContent: (_) async => null);

    expect(
      await service.askQuestion('Hello'),
      'Sorry, I could not generate an answer.',
    );
  });

  test('wraps model failures with a Gemini-specific error', () async {
    final service = GeminiService(
      generateContent: (_) async => throw StateError('offline'),
    );

    await expectLater(
      service.askQuestion('Hello'),
      throwsA(isA<Exception>().having(
        (error) => error.toString(),
        'message',
        contains('Gemini AI error'),
      )),
    );
  });
}
