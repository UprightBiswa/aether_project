import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class RaidJoiner {
  Future<bool> joinRaid({required String userId});
}

class RaidService implements RaidJoiner {
  RaidService({
    required FirebaseFirestore firestore,
    this.eventId = 'dragon_raid',
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;
  final String eventId;
  Future<void> _joinQueue = Future<void>.value();

  @override
  Future<bool> joinRaid({required String userId}) async {
    return _synchronized<bool>(() => _joinRaidTransaction(userId: userId));
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final Completer<T> completer = Completer<T>();
    _joinQueue = _joinQueue.then((void _) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<bool> _joinRaidTransaction({required String userId}) async {
    final DocumentReference<Map<String, dynamic>> eventRef =
        _firestore.collection('events').doc(eventId);
    final DocumentReference<Map<String, dynamic>> participantRef =
        eventRef.collection('participants').doc(userId);

    return _firestore.runTransaction<bool>((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> participantSnapshot =
          await transaction.get(participantRef);
      if (participantSnapshot.exists) {
        return true;
      }

      final DocumentSnapshot<Map<String, dynamic>> eventSnapshot =
          await transaction.get(eventRef);
      final Map<String, dynamic>? eventData = eventSnapshot.data();
      if (eventData == null) {
        return false;
      }

      final Object? slotsFilledValue = eventData['slots_filled'];
      final Object? maxSlotsValue = eventData['max_slots'];
      final int slotsFilled = slotsFilledValue is int ? slotsFilledValue : 0;
      final int maxSlots = maxSlotsValue is int ? maxSlotsValue : 15;

      if (slotsFilled >= maxSlots) {
        return false;
      }

      transaction.set(participantRef, <String, Object>{
        'user_id': userId,
        'joined_at': FieldValue.serverTimestamp(),
      });
      transaction.update(eventRef, <String, Object>{
        'slots_filled': slotsFilled + 1,
      });

      return true;
    });
  }
}
