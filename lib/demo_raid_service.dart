import 'dart:async';

import 'raid_service.dart';

class DemoRaidService implements RaidJoiner {
  DemoRaidService({this.maxSlots = 15});

  final int maxSlots;
  final Set<String> _participants = <String>{};
  Future<void> _queue = Future<void>.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final Completer<T> completer = Completer<T>();
    _queue = _queue.then((void _) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  @override
  Future<bool> joinRaid({required String userId}) {
    return _synchronized<bool>(() async {
      if (_participants.contains(userId)) {
        return true;
      }
      if (_participants.length >= maxSlots) {
        return false;
      }

      await Future<void>.delayed(const Duration(milliseconds: 180));
      _participants.add(userId);
      return true;
    });
  }
}
