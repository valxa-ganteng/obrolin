import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/models/message.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../chats/providers/chat_providers.dart';

class ChatSearchScreen extends ConsumerStatefulWidget {
  const ChatSearchScreen({required this.chatId, super.key});

  final String chatId;

  @override
  ConsumerState<ChatSearchScreen> createState() => _ChatSearchScreenState();
}

class _ChatSearchScreenState extends ConsumerState<ChatSearchScreen> {
  String _query = '';

  Widget _highlight(String text) {
    final matches = RegExp(
      RegExp.escape(_query),
      caseSensitive: false,
    ).allMatches(text);
    var last = 0;
    final spans = <TextSpan>[];
    for (final m in matches) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(
        TextSpan(
          text: text.substring(m.start, m.end),
          style: const TextStyle(
            backgroundColor: AppTheme.primary,
            color: Colors.black,
          ),
        ),
      );
      last = m.end;
    }
    spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = ref.watch(messagesProvider(widget.chatId)).value ?? const [];
    final found = _query.isEmpty
        ? <Message>[]
        : all
              .where(
                (m) => m.text.toLowerCase().contains(_query.toLowerCase()),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatSearchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.searchHint),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? EmptyState(icon: Icons.search, title: l10n.noResults)
                : ListView(
                    children: [
                      for (final m in found)
                        ListTile(title: _highlight(m.text)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
