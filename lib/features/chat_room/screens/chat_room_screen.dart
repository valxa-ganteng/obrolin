// /chat/:id: app bar, bubble list, indikator typing, input bar.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ChatRoomScreen extends StatelessWidget {
  const ChatRoomScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.chatRoomTitle,
    parameter: chatId,
  );
}
