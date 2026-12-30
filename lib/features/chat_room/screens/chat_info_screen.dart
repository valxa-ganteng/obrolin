// /chat/:id/info: info kontak/grup, media, mute, pin, anggota, keluar.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class ChatInfoScreen extends StatelessWidget {
  const ChatInfoScreen({required this.chatId, super.key});

  final String chatId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.chatInfoTitle,
    parameter: chatId,
  );
}
