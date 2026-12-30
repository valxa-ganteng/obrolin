import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count, this.max = 99});

  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const ShapeDecoration(
        color: AppTheme.primary,
        shape: StadiumBorder(),
      ),
      child: Text(
        count > max ? '$max+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF111B21),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
