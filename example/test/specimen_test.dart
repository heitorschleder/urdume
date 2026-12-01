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

/// Drags the page until [finder] is built, then brings it fully on screen
/// and lays the page out again so taps land where it is drawn.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.ensureVisible(finder);
  await tester.pump();
}

/// The busy button's spinner never stops, so pumpAndSettle would time out;
/// pump past theme, route and dialog transitions instead.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Color primary(WidgetTester tester) => Theme.of(tester.element(find.text('Palette'))).colorScheme.primary;

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets('renders without overflow at ${size.width.toInt()} px', (tester) async {
      await pumpSpecimen(tester, size);
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.text('Open dialog'));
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
    await scrollTo(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(find.text('123,45'), findsOneWidget);
    expect(find.text('Reads as 12345 centavos.'), findsOneWidget);
  });

  testWidgets('an amount above the sample balance shows an error', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await scrollTo(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), '150001');
    await tester.pump();
    expect(find.text('More than the sample balance of R\$ 1.500,00.'), findsOneWidget);
  });

  testWidgets('buttons say what they did', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await scrollTo(tester, find.text('Copy code'));
    await tester.tap(find.text('Copy code'));
    await tester.pump();
    expect(find.text('Pressed "Copy code". The specimen sends nothing.'), findsOneWidget);
  });

  testWidgets('shows the wallet widgets with sample data', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    expect(find.text('R\$ 1.500,00'), findsOneWidget);
    expect(find.descendant(of: find.byType(BalanceCard).first, matching: find.byType(SandboxLabel)), findsOneWidget);
    expect(find.byType(QuickAction), findsNWidgets(4));
    for (final kind in TransactionKind.values) {
      expect(find.byWidgetPredicate((w) => w is TransactionTile && w.kind == kind), findsWidgets);
    }
    await scrollTo(tester, find.text('Status chips'));
    expect(find.byType(StatusChip), findsNWidgets(5));
    expect(find.byType(UrdumeAvatar), findsNWidgets(3));
    await scrollTo(tester, find.text('No transactions yet'));
    await scrollTo(tester, find.text('Balance loading'));
    final loading = find.byType(BalanceCard).last;
    expect(tester.widget<BalanceCard>(loading).balanceMinor, isNull);
    expect(find.descendant(of: loading, matching: find.textContaining('R\$')), findsNothing);
  });

  testWidgets('quick actions say what they did', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await tester.tap(find.text('Statement'));
    await tester.pump();
    expect(find.text('Pressed "Statement". The specimen sends nothing.'), findsOneWidget);
  });

  testWidgets('the empty state action says what it did', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await scrollTo(tester, find.text('Receive with Pix'));
    await tester.tap(find.text('Receive with Pix'));
    await tester.pump();
    expect(find.text('Pressed "Receive with Pix". The specimen sends nothing.'), findsOneWidget);
  });

  testWidgets('the dialog opens and closes', (tester) async {
    await pumpSpecimen(tester, const Size(390, 844));
    await scrollTo(tester, find.text('Open dialog'));
    await tester.tap(find.text('Open dialog'));
    await settle(tester);
    expect(find.text('Leave without confirming?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await settle(tester);
    expect(find.text('Leave without confirming?'), findsNothing);
  });
}
