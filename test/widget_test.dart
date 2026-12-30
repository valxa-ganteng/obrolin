// Nama berkas sengaja widget_test.dart supaya `flutter create .` tidak
// menambahkan test bawaan yang merujuk MyApp.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrolin/app/app.dart';
import 'package:obrolin/app/dev/route_index_screen.dart';
import 'package:obrolin/app/router.dart';
import 'package:obrolin/core/constants/routes.dart';
import 'package:obrolin/shared/widgets/input_bar.dart';
import 'package:obrolin/shared/widgets/not_found_screen.dart';

void main() {
  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    final container = ProviderContainer.test();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ObrolinApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('semua route bisa dibuka tanpa crash', (tester) async {
    final container = await pumpApp(tester);
    final router = container.read(routerProvider);

    for (final location in RouteIndexScreen.sampleLocations) {
      router.go(location);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: location);
      expect(find.byType(NotFoundScreen), findsNothing, reason: location);
    }
  });

  testWidgets('route tak dikenal menampilkan halaman not found', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go('/tidak-ada');
    await tester.pumpAndSettle();

    expect(find.byType(NotFoundScreen), findsOneWidget);
  });

  testWidgets('dark mode mengikuti sistem', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    final context = tester.element(find.byType(RouteIndexScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  for (final brightness in Brightness.values) {
    testWidgets('galeri widget tampil: ${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final container = await pumpApp(tester);
      container.read(routerProvider).go(Routes.devWidgets);
      // Bukan pumpAndSettle: animasi mengetik berulang terus.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(find.byType(InputBar), findsOneWidget);
    });
  }
}
