// /chat/:id: app bar, banner, bubble + divider tanggal, typing, input.
// Cicilan berikutnya: media dan voice note.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/date_time_extensions.dart';
import '../../../core/utils/client_id.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/mock/mock_feed.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/message.dart';
import '../../../shared/widgets/bubble.dart';
import '../../../shared/widgets/chat_app_bar.dart';
import '../../../shared/widgets/chat_wallpaper.dart';
import '../../../shared/widgets/date_divider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/input_bar.dart';
import '../../../shared/widgets/typing_indicator.dart';
import '../../chats/providers/chat_providers.dart';
import '../widgets/voice_note.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({required this.chatId, super.key});

  final String chatId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  Message? _replyTo;

  @override
  void initState() {
    super.initState();
    ref.read(chatStoreProvider).resetUnread(widget.chatId, mockUid);
  }

  void _send(String text) {
    final id = newClientId();
    final reply = _replyTo;
    ref
        .read(chatStoreProvider)
        .send(
          Message(
            id: id,
            clientId: id,
            chatId: widget.chatId,
            senderId: mockUid,
            type: MessageType.text,
            text: text,
            replyTo: reply == null
                ? null
                : ReplyRef(
                    messageId: reply.id,
                    senderId: reply.senderId,
                    preview: reply.text,
                  ),
          ),
        );
    setState(() => _replyTo = null);
  }

  void _sendMedia(MessageType type, String label, [MediaMeta? meta]) {
    final id = newClientId();
    ref
        .read(chatStoreProvider)
        .send(
          Message(
            id: id,
            clientId: id,
            chatId: widget.chatId,
            senderId: mockUid,
            type: type,
            text: label,
            mediaMeta: meta,
          ),
        );
  }

  void _call(CallType type) {
    final id = ref
        .read(callsProvider.notifier)
        .start(
          widget.chatId,
          ref
                  .read(chatProvider(widget.chatId))
                  .value
                  ?.peerIdFor(mockUid) ??
              widget.chatId,
          type,
        );
    context.push(Routes.callPath(id));
  }

  Future<void> _attach() async {
    final l10n = context.l10n;
    final type = await showModalBottomSheet<MessageType>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (type, icon, label) in [
              (MessageType.image, Icons.image, l10n.samplePhoto),
              (MessageType.doc, Icons.description, l10n.sampleDoc),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.pop(context, type),
              ),
          ],
        ),
      ),
    );
    if (type != null && mounted) {
      _sendMedia(
        type,
        type == MessageType.image ? l10n.samplePhoto : l10n.sampleDoc,
      );
    }
  }

  Widget _content(Message message) {
    final meta = message.mediaMeta;
    if (message.type == MessageType.audio && meta != null) {
      return VoiceNote(
        waveform: meta.waveform,
        duration: meta.duration ?? Duration.zero,
      );
    }
    if (message.type == MessageType.image ||
        message.type == MessageType.doc) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            message.type == MessageType.image
                ? Icons.image
                : Icons.description,
            size: 40,
          ),
          const SizedBox(width: 8),
          Text(message.text),
        ],
      );
    }
    final reply = message.replyTo;
    if (reply == null) {
      return Text(message.text);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.only(left: 8),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: AppTheme.primary, width: 3),
            ),
          ),
          child: Text(
            reply.preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.chatColors.muted),
          ),
        ),
        Text(message.text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = ref.watch(chatProvider(widget.chatId)).value;
    final messages = ref.watch(messagesProvider(widget.chatId));
    final typing =
        ref.watch(typingProvider(widget.chatId)).value?.isNotEmpty ?? false;

    return Scaffold(
      backgroundColor: context.chatColors.chatBg,
      appBar: ChatAppBar(
        name: chat?.title ?? l10n.chatRoomTitle,
        photoUrl: chat?.photoUrl,
        subtitle: typing ? l10n.typing : null,
        onCall: chat == null || chat.isGroup
            ? null
            : () => _call(CallType.voice),
        onVideoCall: chat == null || chat.isGroup
            ? null
            : () => _call(CallType.video),
        onTitleTap: () => context.push(Routes.chatInfoPath(widget.chatId)),
      ),
      body: ChatWallpaper(
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              l10n.encryptionBanner,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.chatColors.muted),
            ),
          ),
          Expanded(
            child: messages.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => EmptyState(
                icon: Icons.error_outline,
                title: l10n.loadFailed,
                actionLabel: l10n.retry,
                onAction: () =>
                    ref.invalidate(messagesProvider(widget.chatId)),
              ),
              data: (all) {
                final items = all
                    .where((m) => !m.isDeletedFor(mockUid))
                    .toList();
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.forum_outlined,
                    title: l10n.emptyMessages,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(messagesProvider(widget.chatId)),
                  child: ListView.builder(
                    reverse: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final message = items[index];
                      final time = message.createdAt ?? DateTime.now();
                      // Daftar terbaru dulu: index + 1 adalah pesan lebih lama.
                      final newDay =
                          index == items.length - 1 ||
                          !time.isSameDay(
                            items[index + 1].createdAt ?? time,
                          );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (newDay) DateDivider(date: time),
                          GestureDetector(
                            onLongPress: () =>
                                setState(() => _replyTo = message),
                            child: Bubble(
                              isMine: message.senderId == mockUid,
                              time: time,
                              status: message.status,
                              child: _content(message),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          if (typing)
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: 12),
                child: TypingIndicator(),
              ),
            ),
          InputBar(
            onSend: _send,
            onAttach: _attach,
            // Durasi dan waveform contoh; rekaman asli menyusul.
            onRecordEnd: () => _sendMedia(
              MessageType.audio,
              l10n.voiceNote,
              const MediaMeta(
                duration: Duration(seconds: 4),
                waveform: [20, 55, 80, 40, 90, 65, 30, 70, 45, 85, 35, 25],
              ),
            ),
            replyPreview: _replyTo?.text,
            onCancelReply: () => setState(() => _replyTo = null),
          ),
        ],
      ),
      ),
    );
  }
}
