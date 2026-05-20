import 'package:flutter/foundation.dart';

import 'raid_service.dart';

enum RaidJoinStatus {
  idle,
  joining,
  joined,
  full,
  failed,
}

class RaidController extends ChangeNotifier {
  RaidController({
    required RaidJoiner raidService,
    required String userId,
    int maxSlots = 15,
  })  : _raidService = raidService,
        _userId = userId,
        _maxSlots = maxSlots;

  final RaidJoiner _raidService;
  final String _userId;
  final int _maxSlots;
  int _slotsFilled = 0;
  RaidJoinStatus _status = RaidJoinStatus.idle;

  int get slotsFilled => _slotsFilled;
  int get maxSlots => _maxSlots;
  RaidJoinStatus get status => _status;
  bool get canJoin {
    return _status != RaidJoinStatus.joining && _status != RaidJoinStatus.joined;
  }

  Future<void> joinRaid() async {
    if (!canJoin) {
      return;
    }

    _status = RaidJoinStatus.joining;
    notifyListeners();

    try {
      final bool joined = await _raidService.joinRaid(userId: _userId);
      if (joined) {
        _slotsFilled = (_slotsFilled + 1).clamp(0, _maxSlots).toInt();
        _status = RaidJoinStatus.joined;
      } else {
        _slotsFilled = _maxSlots;
        _status = RaidJoinStatus.full;
      }
    } on Object {
      _status = RaidJoinStatus.failed;
    }

    notifyListeners();
  }
}
