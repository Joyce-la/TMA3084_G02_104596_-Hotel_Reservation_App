abstract class ReservationRepository {
  Future<String> createReservation({
    required String guestName,
    required String phoneNumber,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  });
}