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

class NewChatScreen extends ConsumerStatefulWidget {
  const NewChatScreen({super.key});

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  final _selected = <String>{};
  bool _group = false;
  String _query = '';
  String _title = '';

  Future<void> _open(String uid) async {
    final id = await ref.read(chatStoreProvider).openContact(uid);
    if (mounted) {
      context.pushReplacement(Routes.chatRoomPath(id));
    }
  }

  Future<void> _create() async {
    final id = await ref
        .read(chatStoreProvider)
        .createGroup(
          creatorId: mockUid,
          title: _title.trim(),
          memberIds: _selected.toList(),
        );
    if (mounted) {
      context.pushReplacement(Routes.chatRoomPath(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = mockContacts.entries
        .where((e) => e.value.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_group ? l10n.newGroup : l10n.newChatTitle),
        actions: [
          IconButton(
            tooltip: l10n.newGroup,
            icon: Icon(_group ? Icons.close : Icons.group_add),
            onPressed: () => setState(() {
              _group = !_group;
              _selected.clear();
            }),
          ),
        ],
      ),
      floatingActionButton:
          _group && _selected.isNotEmpty && _title.trim().isNotEmpty
          ? FloatingActionButton(
              tooltip: l10n.create,
              onPressed: _create,
              child: const Icon(Icons.check),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          if (_group)
            TextField(
              decoration: InputDecoration(labelText: l10n.groupName),
              onChanged: (v) => setState(() => _title = v),
            ),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.searchHint,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          if (found.isEmpty)
            EmptyState(icon: Icons.person_search, title: l10n.noResults),
          for (final contact in found)
            ListTile(
              leading: Avatar(name: contact.value, size: 44),
              title: Text(contact.value),
              trailing: _group
                  ? Icon(
                      _selected.contains(contact.key)
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                    )
                  : null,
              onTap: () {
                if (!_group) {
                  _open(contact.key);
                  return;
                }
                setState(() {
                  if (!_selected.remove(contact.key)) {
                    _selected.add(contact.key);
                  }
                });
              },
            ),
        ],
      ),
    );
  }
}
