// /media/:chatId: grid media, tab media/docs/links.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ChatMediaScreen extends StatelessWidget {
  const ChatMediaScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.chatMediaTitle,
    parameter: chatId,
  );
}
