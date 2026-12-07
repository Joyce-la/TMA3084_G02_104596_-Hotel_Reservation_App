import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/services/reservation_service.dart';

void main() {
  test('rejects reservation creation when the user is signed out', () async {
    final service = ReservationService(currentUserId: () => null);

    await expectLater(
      service.createReservation(
        guestName: 'Ali Hassan',
        phoneNumber: '0123456789',
        checkIn: DateTime(2026, 12, 20),
        guests: 2,
        roomType: 'Double',
        breakfast: false,
      ),
      throwsA(isA<Exception>().having(
        (error) => error.toString(),
        'message',
        contains('User is not authenticated'),
      )),
    );
  });

  test('saves all reservation fields for the authenticated user', () async {
    Map<String, Object?>? savedData;
    final service = ReservationService(
      currentUserId: () => 'user-42',
      saveReservation: (data) async {
        savedData = data;
        return 'reservation-7';
      },
    );
    final checkIn = DateTime(2026, 12, 20);

    final id = await service.createReservation(
      guestName: 'Ali Hassan',
      phoneNumber: '0123456789',
      checkIn: checkIn,
      guests: 3,
      roomType: 'Family',
      breakfast: true,
    );

    expect(id, 'reservation-7');
    expect(savedData, containsPair('guest_name', 'Ali Hassan'));
    expect(savedData, containsPair('phone_number', '0123456789'));
    expect(savedData?['check_in'], isA<Object>());
    expect(savedData, containsPair('guests', 3));
    expect(savedData, containsPair('room_type', 'Family'));
    expect(savedData, containsPair('breakfast', true));
    expect(savedData, containsPair('status', 'pending'));
    expect(savedData, containsPair('user_id', 'user-42'));
    expect(savedData?['created_at'], isNotNull);
  });
}
