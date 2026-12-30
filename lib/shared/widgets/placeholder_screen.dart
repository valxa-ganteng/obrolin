// Isi sementara Tahap 1. Diganti layar asli di Tahap 3.

import 'package:material_ui/material_ui.dart';

import '../../core/extensions/context_extensions.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    this.parameter,
    this.embedded = false,
    super.key,
  });

  final String title;

  /// Nilai path parameter, untuk memastikan routing meneruskannya.
  final String? parameter;

  /// True kalau sudah berada di dalam Scaffold (tab HomeShell).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final value = parameter;
    final body = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: context.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(context.l10n.placeholderBody, textAlign: TextAlign.center),
            if (value != null) Text(context.l10n.placeholderParameter(value)),
          ],
        ),
      ),
    );
    if (embedded) {
      return body;
    }
    return Scaffold(appBar: AppBar(title: Text(title)), body: body);
  }
}
