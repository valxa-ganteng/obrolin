import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/extensions/context_extensions.dart';

/// Input pesan. Mic: tahan = rekam, geser kiri = batal, lepas = kirim.
class InputBar extends StatefulWidget {
  const InputBar({
    super.key,
    required this.onSend,
    this.onAttach,
    this.onCamera,
    this.onEmoji,
    this.onRecordStart,
    this.onRecordEnd,
    this.onRecordCancel,
    this.replyPreview,
    this.onCancelReply,
  });

  final ValueChanged<String> onSend;
  final VoidCallback? onAttach;
  final VoidCallback? onCamera;
  final VoidCallback? onEmoji;
  final VoidCallback? onRecordStart;
  final VoidCallback? onRecordEnd;
  final VoidCallback? onRecordCancel;
  final String? replyPreview;
  final VoidCallback? onCancelReply;

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  static const _cancelDistance = -80.0;

  final _controller = TextEditingController();
  bool _recording = false;
  bool _cancelled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    widget.onSend(text);
    _controller.clear();
    setState(() {});
  }

  void _start() {
    setState(() {
      _recording = true;
      _cancelled = false;
    });
    widget.onRecordStart?.call();
  }

  void _move(LongPressMoveUpdateDetails details) {
    if (!_cancelled && details.offsetFromOrigin.dx < _cancelDistance) {
      setState(() {
        _cancelled = true;
        _recording = false;
      });
      widget.onRecordCancel?.call();
    }
  }

  void _end() {
    if (!_cancelled) {
      widget.onRecordEnd?.call();
    }
    setState(() => _recording = false);
  }

  Widget _icon(IconData icon, String tooltip, VoidCallback? onPressed) =>
      IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, color: context.chatColors.muted),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reply = widget.replyPreview;
    final hasText = _controller.text.trim().isNotEmpty;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Material(
                color: context.chatColors.bubbleIn,
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (reply != null)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.reply),
                        title: Text(
                          reply,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: _icon(
                          Icons.close,
                          l10n.cancel,
                          widget.onCancelReply,
                        ),
                      ),
                    Row(
                      children: [
                        _icon(
                          Icons.emoji_emotions_outlined,
                          l10n.emoji,
                          widget.onEmoji,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            minLines: 1,
                            maxLines: 5,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: _recording
                                  ? l10n.recordingHint
                                  : l10n.messageHint,
                            ),
                          ),
                        ),
                        _icon(Icons.attach_file, l10n.attach, widget.onAttach),
                        if (!hasText)
                          _icon(
                            Icons.photo_camera,
                            l10n.camera,
                            widget.onCamera,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: hasText ? _send : null,
              onLongPressStart: hasText ? null : (_) => _start(),
              onLongPressMoveUpdate: hasText ? null : _move,
              onLongPressEnd: hasText ? null : (_) => _end(),
              child: Semantics(
                button: true,
                label: hasText ? l10n.send : l10n.holdToRecord,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: _recording
                      ? context.colors.error
                      : AppTheme.primary,
                  foregroundColor: const Color(0xFF111B21),
                  child: Icon(hasText ? Icons.send : Icons.mic),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
