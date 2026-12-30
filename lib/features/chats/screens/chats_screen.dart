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

enum _ChatFilter { all, unread, groups }

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _query = '';
  _ChatFilter _filter = _ChatFilter.all;
  bool _showArchived = false;

  Future<void> _actions(Chat chat) async {
    final l10n = context.l10n;
    final store = ref.read(chatStoreProvider);
    final messenger = ScaffoldMessenger.of(context);
    final pinned = chat.isPinnedFor(mockUid);
    final archived = chat.isArchivedFor(mockUid);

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
            option(
              archived ? Icons.unarchive_outlined : Icons.archive_outlined,
              archived ? l10n.undo : l10n.archive,
              archived ? 'unarchive' : 'archive',
            ),
            option(Icons.push_pin, pinned ? l10n.unpin : l10n.pin, 'pin'),
            option(Icons.delete_outline, l10n.delete, 'delete'),
          ],
        ),
      ),
    );

    if (action == null) {
      return;
    }

    switch (action) {
      case 'pin':
        await store.setPinned(chat.id, mockUid, pinned: !pinned);
        break;
      case 'delete':
        await store.clearForUser(chat.id, mockUid);
        break;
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
        break;
      case 'unarchive':
        await store.setArchived(chat.id, mockUid, archived: false);
        break;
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
    final unread = chat.unreadFor(mockUid) > 0;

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
            Text(
              time,
              style: TextStyle(
                fontSize: 12,
                color: unread ? context.colors.primary : colors.muted,
                fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (chat.isMutedFor(mockUid))
                  Icon(Icons.volume_off, size: 16, color: colors.muted),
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
    final query = _query.trim().toLowerCase();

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
              final visible = chats.where((chat) {
                if (chat.isHiddenFor(mockUid)) {
                  return false;
                }
                if (chat.isArchivedFor(mockUid) != _showArchived) {
                  return false;
                }
                if (_filter == _ChatFilter.unread &&
                    chat.unreadFor(mockUid) == 0) {
                  return false;
                }
                if (_filter == _ChatFilter.groups && !chat.isGroup) {
                  return false;
                }
                return (chat.title ?? chat.id).toLowerCase().contains(query);
              }).toList();
              final ordered = [
                ...visible.where((chat) => chat.isPinnedFor(mockUid)),
                ...visible.where((chat) => !chat.isPinnedFor(mockUid)),
              ];

              Widget filterChip(String label, _ChatFilter filter) => ChoiceChip(
                label: Text(label),
                selected: _filter == filter,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _filter = filter);
                  }
                },
              );

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(chatsProvider),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: SearchBar(
                        hintText: l10n.searchHint,
                        leading: const Icon(Icons.search),
                        onChanged: (value) => setState(() => _query = value),
                        elevation: WidgetStatePropertyAll<double?>(0.0),
                        shape: WidgetStatePropertyAll<OutlinedBorder?>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          filterChip(l10n.filterAll, _ChatFilter.all),
                          const SizedBox(width: 8),
                          filterChip(l10n.filterUnread, _ChatFilter.unread),
                          const SizedBox(width: 8),
                          filterChip(l10n.filterGroups, _ChatFilter.groups),
                        ],
                      ),
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.archive_outlined),
                      title: Text(l10n.archivedChats),
                      trailing: Icon(
                        _showArchived
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                      onTap: () => setState(() => _showArchived = !_showArchived),
                    ),
                    const Divider(height: 1, thickness: 1),
                    if (ordered.isEmpty)
                      EmptyState(
                        icon: Icons.chat_bubble_outline,
                        title: l10n.emptyChatsTitle,
                        message: l10n.emptyChatsMessage,
                      ),
                    for (var i = 0; i < ordered.length; i++) ...[
                      if (i > 0) const Divider(height: 1, thickness: 1),
                      _tile(ordered[i]),
                    ],
                  ],
                ),
              );
            },
          ),
    );
  }
}
