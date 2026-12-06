import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'reservation_repository.dart';

class ReservationService implements ReservationRepository {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  @override
  Future<String> createReservation({
    required String guestName,
    required String phoneNumber,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final document = await _firestore
        .collection('reservations')
        .add({
      'guest_name': guestName,
      'phone_number': phoneNumber,
      'check_in': Timestamp.fromDate(checkIn),
      'guests': guests,
      'room_type': roomType,
      'breakfast': breakfast,
      'status': 'pending',
      'user_id': user.uid,
      'created_at': FieldValue.serverTimestamp(),
    });

    return document.id;
  }
}
