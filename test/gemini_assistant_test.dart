import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/gemini/gemini_assistant_page.dart';
import 'package:hotel_reservation_app/services/gemini_repository.dart';
import 'dart:async';

class FakeGeminiRepository implements GeminiRepository {
  String response = 'The Family room is suitable for four guests.';
  bool shouldThrow = false;
  Completer<String>? completer;
  String? lastQuestion;

  @override
  Future<String> askQuestion(String question) async {
    lastQuestion = question;

    if (completer != null) {
      return completer!.future;
    }

    if (shouldThrow) {
      throw Exception('Test Gemini error');
    }

    return response;
  }
}

void main() {
  late FakeGeminiRepository fakeGemini;

  Future<void> pumpAssistant(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GeminiAssistantPage(
          geminiRepository: fakeGemini,
        ),
      ),
    );
  }

  setUp(() {
    fakeGemini = FakeGeminiRepository();
  });

  testWidgets('shows the welcome message and suggestions', (
    tester,
  ) async {
    await pumpAssistant(tester);

    expect(find.text('Gemini Hotel Assistant'), findsNWidgets(2));
    expect(find.textContaining('Hello! I am your AI hotel assistant.'), findsOneWidget);
    expect(
      find.text('What room is suitable for a family of four?'),
      findsOneWidget,
    );
  });

  testWidgets('sends a question and displays Gemini response', (
    tester,
  ) async {
    await pumpAssistant(tester);

    await tester.enterText(
      find.byType(TextField),
      'Which room is suitable for four guests?',
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(
      fakeGemini.lastQuestion,
      'Which room is suitable for four guests?',
    );
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Gemini AI'), findsOneWidget);
    expect(
      find.text(fakeGemini.response),
      findsOneWidget,
    );
  });

  testWidgets('shows an error message when Gemini fails', (
    tester,
  ) async {
    fakeGemini.shouldThrow = true;

    await pumpAssistant(tester);

    await tester.enterText(
      find.byType(TextField),
      'Test question',
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(
      find.textContaining('Unable to get a response from Gemini.'),
      findsOneWidget,
    );
  });

  testWidgets('does not send an empty question', (
    tester,
  ) async {
    await pumpAssistant(tester);

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(fakeGemini.lastQuestion, isNull);
    expect(find.text('Gemini AI'), findsNothing);
  });

  testWidgets('clears the conversation', (
    tester,
  ) async {
    await pumpAssistant(tester);

    await tester.enterText(
      find.byType(TextField),
      'Hello Gemini',
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Hello Gemini'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear conversation'));
    await tester.pumpAndSettle();

    expect(find.text('Hello Gemini'), findsNothing);
    expect(find.text('Gemini Hotel Assistant'), findsNWidgets(2));
  });

  testWidgets('shows loading indicator while waiting for Gemini', (
    tester,
  ) async {
    fakeGemini.completer = Completer<String>();

    await pumpAssistant(tester);

    await tester.enterText(
      find.byType(TextField),
      'Tell me about the hotel',
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(find.text('Gemini is thinking...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    fakeGemini.completer!.complete('Welcome to our hotel.');
    await tester.pumpAndSettle();

    expect(find.text('Welcome to our hotel.'), findsOneWidget);
    expect(find.text('Gemini is thinking...'), findsNothing);
  });
}
