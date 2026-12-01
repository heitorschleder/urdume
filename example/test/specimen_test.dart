import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';
import 'package:urdume_example/main.dart';

Future<void> pumpSpecimen(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SpecimenApp());
  await settle(tester);
}

/// The busy button's spinner never stops, so pumpAndSettle would time out;
/// pump past theme, route and dialog transitions instead.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Color primary(WidgetTester tester) => Theme.of(tester.element(find.text('Buttons'))).colorScheme.primary;

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets('renders without overflow at ${size.width.toInt()} px', (tester) async {
      await pumpSpecimen(tester, size);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('Open dialog'), 300, scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('switches between the Vintém and Balaio palettes', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    expect(primary(tester), UrdumePalette.vintem.accent);
    await tester.tap(find.text('Balaio'));
    await settle(tester);
    expect(primary(tester), UrdumePalette.balaio.accent);
    await tester.tap(find.text('Vintém'));
    await settle(tester);
    expect(primary(tester), UrdumePalette.vintem.accent);
  });

  testWidgets('the amount field fills from the right and reads as centavos', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(find.text('123,45'), findsOneWidget);
    expect(find.text('Reads as 12345 centavos.'), findsOneWidget);
  });

  testWidgets('an amount above the sample balance shows an error', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await tester.enterText(find.byType(TextField), '150001');
    await tester.pump();
    expect(find.text('More than the sample balance of R\$ 1.500,00.'), findsOneWidget);
  });

  testWidgets('buttons say what they did', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await tester.tap(find.widgetWithText(FilledButton, 'Send Pix').first);
    await tester.pump();
    expect(find.text('Pressed "Send Pix". The specimen sends nothing.'), findsOneWidget);
  });

  testWidgets('the dialog opens and closes', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await tester.scrollUntilVisible(find.text('Open dialog'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Open dialog'));
    await settle(tester);
    expect(find.text('Leave without confirming?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await settle(tester);
    expect(find.text('Leave without confirming?'), findsNothing);
  });
}
