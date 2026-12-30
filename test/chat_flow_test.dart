import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrolin/app/app.dart';
import 'package:obrolin/app/router.dart';
import 'package:obrolin/core/constants/routes.dart';

void main() {
  testWidgets('buka chat lalu kirim pesan', (tester) async {
    final container = ProviderContainer.test();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ObrolinApp(),
      ),
    );
    container.read(routerProvider).go(Routes.chats);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rina Kartika'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Halo');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Halo'), findsOneWidget);
  });
}
