// /chat/new: cari + daftar kontak, chat 1-on-1 atau buat grup.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class NewChatScreen extends StatelessWidget {
  const NewChatScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: context.l10n.newChatTitle);
}
