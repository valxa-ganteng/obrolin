import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/extensions/context_extensions.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

/// Default bahasa Indonesia. Menjadi Notifier saat menu "Bahasa" dibuat.
final localeProvider = Provider<Locale>((ref) => const Locale('id'));

class ObrolinApp extends ConsumerWidget {
  const ObrolinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: ref.watch(localeProvider),
      // Disusun manual, bukan AppLocalizations.localizationsDelegates:
      // Flutter 3.50.0/3.50.1 masih menghasilkan delegate lama yang tidak
      // cocok dengan package material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
