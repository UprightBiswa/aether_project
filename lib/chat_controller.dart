import 'dart:async';

import 'package:flutter/foundation.dart';

class ChatMessage {
  const ChatMessage({
    required this.userName,
    required this.text,
    required this.sentAt,
  });

  final String userName;
  final String text;
  final DateTime sentAt;
}

class ChatController extends ChangeNotifier {
  ChatController() {
    _messages.addAll(<ChatMessage>[
      ChatMessage(
        userName: 'Raid Lead',
        text: 'Stack east when the pulse hits 10 seconds.',
        sentAt: DateTime.now(),
      ),
      ChatMessage(
        userName: 'Scout',
        text: 'Dragon wings active. Keep cleanse ready.',
        sentAt: DateTime.now(),
      ),
    ]);
  }

  final StreamController<List<ChatMessage>> _streamController =
      StreamController<List<ChatMessage>>.broadcast();
  final List<ChatMessage> _messages = <ChatMessage>[];

  List<ChatMessage> get messages => List<ChatMessage>.unmodifiable(_messages);
  Stream<List<ChatMessage>> get messageStream => _streamController.stream;

  void sendMessage({
    required String userName,
    required String text,
  }) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _messages.add(ChatMessage(
      userName: userName,
      text: trimmed,
      sentAt: DateTime.now(),
    ));

    if (_messages.length > 50) {
      _messages.removeRange(0, _messages.length - 50);
    }

    _streamController.add(messages);
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_streamController.close());
    super.dispose();
  }
}
