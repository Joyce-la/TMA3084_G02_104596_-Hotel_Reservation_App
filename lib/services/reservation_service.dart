import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'reservation_repository.dart';

class ReservationService implements ReservationRepository {
  ReservationService({
    String? Function()? currentUserId,
    this.saveReservation,
  }) : _currentUserId = currentUserId ??
           (() => FirebaseAuth.instance.currentUser?.uid);

  final String? Function() _currentUserId;
  final Future<String> Function(Map<String, Object?> data)? saveReservation;

  @override
  Future<String> createReservation({
    required String guestName,
    required String phoneNumber,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    final userId = _currentUserId();

    if (userId == null) {
      throw Exception('User is not authenticated.');
    }

    final data = <String, Object?>{
      'guest_name': guestName,
      'phone_number': phoneNumber,
      'check_in': Timestamp.fromDate(checkIn),
      'guests': guests,
      'room_type': roomType,
      'breakfast': breakfast,
      'status': 'pending',
      'user_id': userId,
      'created_at': FieldValue.serverTimestamp(),
    };

    if (saveReservation != null) {
      return saveReservation!(data);
    }

    final document = await FirebaseFirestore.instance
        .collection('reservations')
        .add(data);

    return document.id;
  }
}
