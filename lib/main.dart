import 'package:flutter/material.dart';

import 'chat_controller.dart';
import 'demo_raid_service.dart';
import 'raid_controller.dart';
import 'world_event_controller.dart';

void main() {
  runApp(const AetherApp());
}

class AetherApp extends StatelessWidget {
  const AetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Project Aether',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A88F),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101418),
        useMaterial3: true,
      ),
      home: const AetherScreen(),
    );
  }
}

class AetherScreen extends StatefulWidget {
  const AetherScreen({super.key});

  @override
  State<AetherScreen> createState() => _AetherScreenState();
}

class _AetherScreenState extends State<AetherScreen> {
  late final WorldEventController _eventController;
  late final RaidController _raidController;
  late final ChatController _chatController;
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _eventController = WorldEventController(duration: const Duration(minutes: 3));
    _raidController = RaidController(
      raidService: DemoRaidService(),
      userId: 'local_commander',
    );
    _chatController = ChatController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _chatController.dispose();
    _raidController.dispose();
    _eventController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 760;
            final List<Widget> panels = <Widget>[
              Expanded(child: _PulsePanel(controller: _eventController)),
              Expanded(child: _RaidPanel(controller: _raidController)),
              Expanded(
                child: _ChatPanel(
                  controller: _chatController,
                  messageController: _messageController,
                ),
              ),
            ];

            return Padding(
              padding: const EdgeInsets.all(16),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _withSpacing(panels, horizontal: true),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _withSpacing(panels, horizontal: false),
                    ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _withSpacing(List<Widget> children, {required bool horizontal}) {
    final List<Widget> spaced = <Widget>[];
    for (int index = 0; index < children.length; index += 1) {
      if (index > 0) {
        spaced.add(SizedBox(
          width: horizontal ? 12 : 0,
          height: horizontal ? 0 : 12,
        ));
      }
      spaced.add(children[index]);
    }
    return spaced;
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF171D22),
        border: Border.all(color: const Color(0xFF2C3942)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFFB8F3E8),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 18),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _PulsePanel extends StatelessWidget {
  const _PulsePanel({required this.controller});

  final WorldEventController controller;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Global Pulse',
      child: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                controller.displayTime,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                minHeight: 10,
                value: controller.progress,
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF00C2A8),
                backgroundColor: const Color(0xFF263139),
              ),
              const SizedBox(height: 14),
              const Text(
                'World Boss: Obsidian Wyrm',
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RaidPanel extends StatelessWidget {
  const _RaidPanel({required this.controller});

  final RaidController controller;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Geo-Raid',
      child: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          final String statusText = switch (controller.status) {
            RaidJoinStatus.idle => 'Awaiting sign-up',
            RaidJoinStatus.joining => 'Reserving slot...',
            RaidJoinStatus.joined => 'Slot secured',
            RaidJoinStatus.full => 'Raid is full',
            RaidJoinStatus.failed => 'Join failed',
          };

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${controller.slotsFilled}/${controller.maxSlots}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(statusText, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: controller.canJoin ? controller.joinRaid : null,
                child: const Text('Join Raid'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChatPanel extends StatelessWidget {
  const _ChatPanel({
    required this.controller,
    required this.messageController,
  });

  final ChatController controller;
  final TextEditingController messageController;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Engagement Chat',
      child: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          return Column(
            children: <Widget>[
              Expanded(
                child: ListView.builder(
                  itemCount: controller.messages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ChatMessage message = controller.messages[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '${message.userName}: ',
                              style: const TextStyle(
                                color: Color(0xFFB8F3E8),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(text: message.text),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      decoration: const InputDecoration(
                        hintText: 'Message raid',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (String value) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                    tooltip: 'Send',
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _send() {
    controller.sendMessage(
      userName: 'You',
      text: messageController.text,
    );
    messageController.clear();
  }
}
