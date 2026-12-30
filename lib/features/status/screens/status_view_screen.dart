import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/client_id.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../data/mock/mock_feed.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/message.dart';
import '../../../data/models/status_story.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../chats/providers/chat_providers.dart';

class StatusViewScreen extends ConsumerStatefulWidget {
  const StatusViewScreen({required this.uid, super.key});

  final String uid;

  @override
  ConsumerState<StatusViewScreen> createState() => _ViewState();
}

class _ViewState extends ConsumerState<StatusViewScreen>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this);
  final _reply = TextEditingController();
  final _focus = FocusNode();
  late final List<(String, StatusItem)> _items = [
    for (final story in ref.read(statusProvider))
      if (story.uid == widget.uid)
        for (final item in story.items) (story.id, item),
  ];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _go(1);
      }
    });
    // Jeda saat mengetik balasan.
    _focus.addListener(() {
      _focus.hasFocus ? _progress.stop() : _progress.forward();
    });
    if (_items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _reply.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _play() {
    if (!mounted) {
      return;
    }
    ref.read(seenProvider.notifier).mark(_items[_index].$1);
    _progress.duration = _items[_index].$2.duration;
    _progress.forward(from: 0);
  }

  void _go(int step) {
    final next = _index + step;
    if (next >= _items.length) {
      context.pop();
      return;
    }
    setState(() => _index = next < 0 ? 0 : next);
    _play();
  }

  Future<void> _sendReply() async {
    final text = _reply.text.trim();
    if (text.isEmpty) {
      return;
    }
    final store = ref.read(chatStoreProvider);
    final chatId = await store.openContact(widget.uid);
    final id = newClientId();
    await store.send(
      Message(
        id: id,
        clientId: id,
        chatId: chatId,
        senderId: mockUid,
        type: MessageType.text,
        text: text,
      ),
    );
    if (mounted) {
      _reply.clear();
      _focus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.donut_large,
          title: context.l10n.noResults,
        ),
      );
    }
    final item = _items[_index].$2;
    return Scaffold(
      backgroundColor: Color(item.bgColor ?? 0xFF000000),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) => LinearProgressIndicator(
                          value: i < _index
                              ? 1
                              : i == _index
                              ? _progress.value
                              : 0,
                          color: Colors.white,
                          backgroundColor: Colors.white30,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _go(
                  d.localPosition.dx < MediaQuery.sizeOf(context).width / 3
                      ? -1
                      : 1,
                ),
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) > 200) {
                    context.pop();
                  }
                },
                child: Center(
                  child: Text(
                    item.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 28),
                  ),
                ),
              ),
            ),
            if (widget.uid != mockUid)
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  controller: _reply,
                  focusNode: _focus,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: context.l10n.messageHint,
                    hintStyle: const TextStyle(color: Colors.white70),
                    suffixIcon: IconButton(
                      onPressed: _sendReply,
                      icon: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
