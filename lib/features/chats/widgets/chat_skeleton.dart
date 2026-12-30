import 'package:material_ui/material_ui.dart';

/// Kerangka loading daftar chat (statis).
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1);
    Widget bar(double width) => Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: 12,
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: color,
      ),
    );
    return ListView.builder(
      itemCount: rows,
      itemBuilder: (context, index) => ListTile(
        leading: CircleAvatar(radius: 26, backgroundColor: color),
        title: bar(140),
        subtitle: bar(220),
      ),
    );
  }
}
