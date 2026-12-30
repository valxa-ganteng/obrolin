// /chats: search, daftar chat, FAB chat baru, swipe archive/pin/delete.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: context.l10n.tabChats, embedded: true);
}
