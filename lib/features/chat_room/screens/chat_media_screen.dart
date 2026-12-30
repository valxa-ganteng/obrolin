import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../chats/providers/chat_providers.dart';

class ChatMediaScreen extends ConsumerWidget {
  const ChatMediaScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final all = ref.watch(messagesProvider(chatId)).value ?? const [];
    final media = all.where((m) => m.type == MessageType.image).toList();
    final docs = all.where((m) => m.type == MessageType.doc).toList();
    final links = all.where((m) => m.text.contains('https://')).toList();
    final empty = EmptyState(icon: Icons.folder_open, title: l10n.noResults);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.chatMediaTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.media),
              Tab(text: l10n.docs),
              Tab(text: l10n.links),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            if (media.isEmpty)
              empty
            else
              GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                children: [
                  for (final _ in media)
                    const ColoredBox(
                      color: Colors.black12,
                      child: Icon(Icons.image, size: 40),
                    ),
                ],
              ),
            for (final (list, icon) in [
              (docs, Icons.description),
              (links, Icons.link),
            ])
              if (list.isEmpty)
                empty
              else
                ListView(
                  children: [
                    for (final m in list)
                      ListTile(leading: Icon(icon), title: Text(m.text)),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}
