// /status/view/:id: fullscreen, progress segmented, tap = next, swipe = close.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class StatusViewScreen extends StatelessWidget {
  const StatusViewScreen({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: context.l10n.statusViewTitle,
    parameter: uid,
  );
}
