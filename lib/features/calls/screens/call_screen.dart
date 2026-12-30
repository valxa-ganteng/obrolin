// /call/:id: avatar, status, timer, tombol mute/speaker/video/end.

import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({required this.callId, super.key});

  final String callId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: context.l10n.callTitle, parameter: callId);
}
