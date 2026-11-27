import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

Future<void> pumpBookingForm(WidgetTester tester) async {
  // Give the scrollable form enough room for the Reserve button.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;

  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    const MaterialApp(
      home: BookingFormPage(),
    ),
  );

  // Let the form's entrance animation finish before interacting with it.
  await tester.pumpAndSettle();
}

Finder bookingField(String label) {
  return find.widgetWithText(TextFormField, label);
}

void main() {
  testWidgets(
    'AC1: submitting an empty form shows all required validation errors',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your phone number'), findsOneWidget);
      expect(find.text('Choose a check-in date'), findsOneWidget);
      expect(find.text('Please accept the hotel policy'), findsOneWidget);
    },
  );

  testWidgets(
    'AC2: submitting a phone number shorter than 10 digits shows its error',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(bookingField('Phone number'), '12345');
      await tester.tap(find.text('Reserve'));
      await tester.pump();

      expect(
        find.text('Use 10 or 11 digits, numbers only'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AC3: submitting a guest name shorter than 3 characters shows its error',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(bookingField('Guest name'), 'Al');
      await tester.tap(find.text('Reserve'));
      await tester.pump();

      expect(
        find.text('Name must have at least 3 characters'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AC4: valid booking details and accepted policy open room selection',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(bookingField('Guest name'), 'Ali Hassan');
      await tester.enterText(bookingField('Phone number'), '0123456789');

      await tester.tap(find.text('Choose check-in date'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
    },
  );

  testWidgets(
    'AC5: entering a valid guest name removes the name validation error',
    (tester) async {
      await pumpBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);

      await tester.enterText(bookingField('Guest name'), 'Ali Hassan');
      await tester.pump();

      expect(find.text('Please enter your name'), findsNothing);
    },
  );
}