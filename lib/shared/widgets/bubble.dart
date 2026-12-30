import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/models/enums.dart';

/// Gelembung pesan: ekor, radius 8, jam dan centang di dalam.
/// [child] menerima teks, media, atau kutipan balasan.
class Bubble extends StatelessWidget {
  const Bubble({
    super.key,
    required this.child,
    required this.time,
    required this.isMine,
    this.status = MessageStatus.sent,
    this.showTail = true,
  });

  final Widget child;
  final DateTime time;
  final bool isMine;
  final MessageStatus status;
  final bool showTail;

  @override
  Widget build(BuildContext context) {
    final colors = context.chatColors;
    final color = isMine ? colors.bubbleOut : colors.bubbleIn;
    final clock = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: true,
    );
    const radius = Radius.circular(8);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: CustomPaint(
            painter: showTail ? _TailPainter(color, isMine) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                  topLeft: showTail && !isMine ? Radius.zero : radius,
                  topRight: showTail && isMine ? Radius.zero : radius,
                  bottomLeft: radius,
                  bottomRight: radius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 6, 7, 4),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    child,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          clock,
                          style: TextStyle(fontSize: 11, color: colors.muted),
                        ),
                        if (isMine) ...[
                          const SizedBox(width: 3),
                          Icon(
                            switch (status) {
                              MessageStatus.sending => Icons.schedule,
                              MessageStatus.sent => Icons.check,
                              _ => Icons.done_all,
                            },
                            size: 15,
                            color: status == MessageStatus.read
                                ? const Color(0xFF53BDEB)
                                : colors.muted,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color, this.isMine);

  final Color color;
  final bool isMine;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = isMine ? size.width : 0.0;
    final direction = isMine ? 1.0 : -1.0;
    canvas.drawPath(
      Path()
        ..moveTo(edge - direction, 0)
        ..lineTo(edge + 7 * direction, 0)
        ..lineTo(edge - direction, 10)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) =>
      old.color != color || old.isMine != isMine;
}
