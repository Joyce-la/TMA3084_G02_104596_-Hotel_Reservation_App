import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/services/reservation_repository.dart';

class FakeReservationRepository implements ReservationRepository {
  @override
  Future<String> createReservation({
    required String guestName,
    required String phoneNumber,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    return 'test-reservation-id';
  }
}

Future<void> pumpForm(WidgetTester tester) async {
  // Make the test screen tall enough to show the entire form.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;

  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: BookingFormPage(reservationRepository: FakeReservationRepository()),
    ),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) {
  return find.widgetWithText(TextFormField, label);
}

void main() {
  // AC1: Empty form validation
  testWidgets('AC1: empty form shows errors for every required field', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);

    expect(find.text('Please enter your phone number'), findsOneWidget);

    expect(find.text('Choose a check-in date'), findsOneWidget);

    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  // AC2: Invalid phone number
  testWidgets('AC2: phone number with fewer than 10 digits is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Phone number'), '12345');

    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  // AC3: Invalid guest name
  testWidgets('AC3: name shorter than 3 characters is rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Guest name'), 'Al');

    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  // AC4: Valid booking navigates to room selection
  testWidgets('AC4: valid booking opens the Choose Your Room screen', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Guest name'), 'Ali Hassan');

    await tester.enterText(field('Phone number'), '0123456789');

    // Select check-in date.
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Accept hotel policy.
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    // Submit booking.
    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  // AC5: Correcting the name removes the error
  testWidgets('AC5: typing a valid name removes the name error', (
    tester,
  ) async {
    await pumpForm(tester);

    // Submit empty form.
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);

    // Enter a valid name.
    await tester.enterText(field('Guest name'), 'Ali Hassan');

    await tester.pump();

    expect(find.text('Please enter your name'), findsNothing);
  });

  testWidgets(
    'returning from room selection keeps the form and allows another booking',
    (tester) async {
      await pumpForm(tester);

      await tester.enterText(field('Guest name'), 'Ali Hassan');
      await tester.enterText(field('Phone number'), '0123456789');

      await tester.tap(find.text('Choose check-in date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();
      expect(find.text('Choose Your Room'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Reserve'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester.widget<TextFormField>(field('Guest name')).controller!.text,
        'Ali Hassan',
      );
      expect(
        tester.widget<TextFormField>(field('Phone number')).controller!.text,
        '0123456789',
      );

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();
      expect(find.text('Choose Your Room'), findsOneWidget);
    },
  );
}
