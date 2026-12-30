import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  runApp(
    // Retry otomatis Riverpod 3 dimatikan supaya error state langsung terlihat
    // dan pengguna yang menentukan kapan mencoba lagi.
    ProviderScope(retry: (_, _) => null, child: const ObrolinApp()),
  );
}
