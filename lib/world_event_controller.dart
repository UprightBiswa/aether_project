import 'dart:async';

import 'package:flutter/foundation.dart';

class WorldEventController extends ChangeNotifier {
  WorldEventController({
    required Duration duration,
    Duration tickRate = const Duration(milliseconds: 100),
  })  : _duration = duration,
        _remaining = duration,
        _tickRate = tickRate {
    _startedAt = DateTime.now();
    _timer = Timer.periodic(_tickRate, _handleTick);
  }

  final Duration _duration;
  final Duration _tickRate;
  late final DateTime _startedAt;
  late final Timer _timer;
  Duration _remaining;

  Duration get remaining => _remaining;

  double get progress {
    final int total = _duration.inMilliseconds;
    if (total <= 0) {
      return 1;
    }
    return 1 - (_remaining.inMilliseconds / total).clamp(0, 1);
  }

  String get displayTime {
    final int minutes = _remaining.inMinutes.remainder(60);
    final int seconds = _remaining.inSeconds.remainder(60);
    final int tenths = (_remaining.inMilliseconds.remainder(1000) / 100).floor();
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.$tenths';
  }

  void _handleTick(Timer timer) {
    final Duration elapsed = DateTime.now().difference(_startedAt);
    final Duration nextRemaining = _duration - elapsed;
    _remaining = nextRemaining.isNegative ? Duration.zero : nextRemaining;
    notifyListeners();

    if (_remaining == Duration.zero) {
      timer.cancel();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
