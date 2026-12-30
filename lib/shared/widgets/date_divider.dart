import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/date_time_extensions.dart';

class DateDivider extends StatelessWidget {
  const DateDivider({super.key, required this.date, this.now});

  final DateTime date;

  /// Diisi di test agar "Hari ini" tidak bergantung jam perangkat.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = (now ?? DateTime.now()).dateOnly;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final label = date.isSameDay(today)
        ? context.l10n.today
        : date.isSameDay(yesterday)
        ? context.l10n.yesterday
        : MaterialLocalizations.of(context).formatMediumDate(date);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: context.chatColors.bubbleIn,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: context.chatColors.muted),
        ),
      ),
    );
  }
}
