import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aether_project/raid_service.dart';

void main() {
  group('Aether Raid Concurrency Integrity', () {
    late FakeFirebaseFirestore fakeFirestore;
    late RaidService raidService;

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();

      try {
        raidService = RaidService(firestore: fakeFirestore);
      } on Object {
        fail(
          'HEALING ACTION: RaidService must accept a firestore instance via constructor injection.',
        );
      }

      await fakeFirestore.collection('events').doc('dragon_raid').set(<String, Object>{
        'slots_filled': 0,
        'max_slots': 15,
      });
    });

    test('Thundering Herd: 50 simultaneous join requests must strictly cap at 15', () async {
      final List<Future<bool>> joinRequests = <Future<bool>>[];

      for (int i = 0; i < 50; i += 1) {
        try {
          joinRequests.add(raidService.joinRaid(userId: 'user_$i'));
        } on Object catch (error) {
          fail(
            'HEALING ACTION: joinRaid() must return a Future<bool> without throwing. Error: $error',
          );
        }
      }

      final List<bool> results = await Future.wait(joinRequests);
      final int successfulJoins = results.where((bool result) => result).length;

      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await fakeFirestore.collection('events').doc('dragon_raid').get();
      final Map<String, dynamic>? data = snapshot.data();
      final Object? slotsFilledValue = data == null ? null : data['slots_filled'];
      final int slotsFilled = slotsFilledValue is int ? slotsFilledValue : 0;

      expect(
        successfulJoins,
        15,
        reason: 'Exactly 15 requests should report success. The rest must return false.',
      );
      expect(
        slotsFilled,
        15,
        reason: 'The database must record exactly 15 filled slots. Use transactions.',
      );
    });
  });
}
