import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/extensions/context_extensions.dart';

/// Voice note dengan waveform. Tahap 3: belum memutar audio sungguhan.
class VoiceNote extends StatefulWidget {
  const VoiceNote({super.key, required this.waveform, required this.duration});

  final List<int> waveform;
  final Duration duration;

  @override
  State<VoiceNote> createState() => _VoiceNoteState();
}

class _VoiceNoteState extends State<VoiceNote> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final seconds = widget.duration.inSeconds;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.l10n.voiceNote,
          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
          onPressed: () => setState(() => _playing = !_playing),
        ),
        for (final level in widget.waveform)
          Container(
            width: 3,
            height: 4 + level * 0.24,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            color: _playing ? AppTheme.primary : context.chatColors.muted,
          ),
        const SizedBox(width: 8),
        Text('${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'),
      ],
    );
  }
}
