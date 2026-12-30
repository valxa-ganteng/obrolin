// Keputusan: notifikasi kustom per chat menyusul bersama pengaturan (3e).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../chats/providers/chat_providers.dart';

class ChatInfoScreen extends ConsumerWidget {
  const ChatInfoScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final store = ref.watch(chatStoreProvider);
    final chat = ref.watch(chatProvider(chatId)).value;
    if (chat == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.chatInfoTitle)),
        body: EmptyState(icon: Icons.info_outline, title: l10n.noResults),
      );
    }
    final name = chat.title ?? chat.id;
    final candidates = mockContacts.keys
        .where((id) => !chat.memberIds.contains(id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatInfoTitle)),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(child: Avatar(name: name, size: 112)),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall,
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.chatMediaTitle),
            onTap: () => context.push(Routes.mediaPath(chatId)),
          ),
          ListTile(
            leading: const Icon(Icons.search),
            title: Text(l10n.chatSearchTitle),
            onTap: () => context.push(Routes.chatSearchPath(chatId)),
          ),
          SwitchListTile(
            title: Text(l10n.mute),
            value: chat.isMutedFor(mockUid),
            onChanged: (v) => store.setMuted(chatId, mockUid, muted: v),
          ),
          SwitchListTile(
            title: Text(l10n.pin),
            value: chat.isPinnedFor(mockUid),
            onChanged: (v) => store.setPinned(chatId, mockUid, pinned: v),
          ),
          if (chat.isGroup) ...[
            const Divider(),
            for (final id in chat.memberIds)
              ListTile(
                leading: Avatar(name: mockContacts[id] ?? l10n.you, size: 40),
                title: Text(
                  id == mockUid ? l10n.you : mockContacts[id] ?? id,
                ),
                subtitle: chat.isAdmin(id) ? Text(l10n.admin) : null,
                trailing: chat.isAdmin(mockUid) && !chat.isAdmin(id)
                    ? TextButton(
                        onPressed: () =>
                            store.setAdmin(chatId, id, isAdmin: true),
                        child: Text(l10n.makeAdmin),
                      )
                    : null,
              ),
            if (chat.isAdmin(mockUid))
              for (final id in candidates)
                ListTile(
                  leading: const Icon(Icons.person_add),
                  title: Text('${l10n.addMember}: ${mockContacts[id]}'),
                  onTap: () => store.addMembers(chatId, [id]),
                ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.leaveGroup),
              onTap: () async {
                try {
                  await store.leaveGroup(chatId, mockUid);
                  if (context.mounted) {
                    context.go(Routes.chats);
                  }
                } on StateError {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.lastAdmin)),
                    );
                  }
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
