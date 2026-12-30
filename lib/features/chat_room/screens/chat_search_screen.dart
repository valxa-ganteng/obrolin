// /chat/:id/search: cari pesan dalam chat, highlight hasil.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ChatSearchScreen extends StatelessWidget {
  const ChatSearchScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.chatSearchTitle,
    parameter: chatId,
  );
}
