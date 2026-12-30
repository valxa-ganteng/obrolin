// /status/compose: preview teks/gambar, warna latar, caption, kirim.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class StatusComposeScreen extends StatelessWidget {
  const StatusComposeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: context.l10n.statusComposeTitle);
}
