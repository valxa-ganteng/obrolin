// /chats: search, daftar chat, FAB, geser kiri = arsip/pin/hapus.
// Keputusan: geser membuka lembar aksi (tiga aksi dalam satu gestur).
// Daftar arsip belum dibuat di cicilan ini; arsip bisa dibatalkan via snackbar.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/date_time_extensions.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/models/chat.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/unread_badge.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_skeleton.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _query = '';

  Future<void> _actions(Chat chat) async {
    final l10n = context.l10n;
    final store = ref.read(chatStoreProvider);
    final messenger = ScaffoldMessenger.of(context);
    final pinned = chat.isPinnedFor(mockUid);

    Widget option(IconData icon, String label, String value) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.pop(context, value),
    );

    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(Icons.archive_outlined, l10n.archive, 'archive'),
            option(Icons.push_pin_outlined, pinned ? l10n.unpin : l10n.pin, 'pin'),
            option(Icons.delete_outline, l10n.delete, 'delete'),
          ],
        ),
      ),
    );
    switch (action) {
      case 'pin':
        await store.setPinned(chat.id, mockUid, pinned: !pinned);
      case 'delete':
        await store.clearForUser(chat.id, mockUid);
      case 'archive':
        await store.setArchived(chat.id, mockUid, archived: true);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.archived),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () =>
                  store.setArchived(chat.id, mockUid, archived: false),
            ),
          ),
        );
    }
  }

  Widget _tile(Chat chat) {
    final colors = context.chatColors;
    final title = chat.title ?? chat.id;
    final at = chat.lastMessage.at;
    final material = MaterialLocalizations.of(context);
    final time = at == null
        ? ''
        : at.isSameDay(DateTime.now())
        ? material.formatTimeOfDay(
            TimeOfDay.fromDateTime(at),
            alwaysUse24HourFormat: true,
          )
        : material.formatShortDate(at);

    return Dismissible(
      key: ValueKey(chat.id),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: colors.header,
        child: const Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: 24),
            child: Icon(Icons.more_horiz, color: Colors.white),
          ),
        ),
      ),
      confirmDismiss: (_) async {
        await _actions(chat);
        return false;
      },
      child: ListTile(
        onTap: () => context.push(Routes.chatRoomPath(chat.id)),
        onLongPress: () => _actions(chat),
        leading: Avatar(name: title, photoUrl: chat.photoUrl),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          chat.lastMessage.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: colors.muted),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(time, style: TextStyle(fontSize: 12, color: colors.muted)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (chat.isMutedFor(mockUid))
                  Icon(Icons.notifications_off, size: 16, color: colors.muted),
                if (chat.isPinnedFor(mockUid))
                  Icon(Icons.push_pin, size: 16, color: colors.muted),
                const SizedBox(width: 4),
                UnreadBadge(count: chat.unreadFor(mockUid)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.newChatTitle,
        onPressed: () => context.push(Routes.newChat),
        child: const Icon(Icons.chat),
      ),
      body: ref
          .watch(chatsProvider)
          .when(
            loading: () => const ChatSkeleton(),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(chatsProvider),
            ),
            data: (chats) {
              final visible =
                  chats
                      .where(
                        (c) =>
                            !c.isArchivedFor(mockUid) &&
                            !c.isHiddenFor(mockUid) &&
                            (c.title ?? '').toLowerCase().contains(
                              _query.toLowerCase(),
                            ),
                      )
                      .toList();
              final ordered = [
                ...visible.where((c) => c.isPinnedFor(mockUid)),
                ...visible.where((c) => !c.isPinnedFor(mockUid)),
              ];
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(chatsProvider),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: l10n.searchHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    if (ordered.isEmpty)
                      EmptyState(
                        icon: Icons.chat_bubble_outline,
                        title: l10n.emptyChatsTitle,
                        message: l10n.emptyChatsMessage,
                      ),
                    for (final chat in ordered) _tile(chat),
                  ],
                ),
              );
            },
          ),
    );
  }
}
