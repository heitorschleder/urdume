import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';
import '../palette_test.dart' show contrast;

BoxDecoration cardBox(WidgetTester tester) => tester
    .widget<Container>(find.descendant(of: find.byType(BalanceCard), matching: find.byType(Container)).first)
    .decoration! as BoxDecoration;

void main() {
  testWidgets('shows the label and the balance, read as one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const BalanceCard(balanceMinor: 150000, caption: 'Sample account'));
    expect(find.text('Balance'), findsOneWidget);
    expect(find.text('R\$ 1.500,00'), findsOneWidget);
    expect(find.text('Sample account'), findsOneWidget);
    expect(find.bySemanticsLabel('Balance, R\$ 1.500,00, Sample account'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a null balance is loading, with no amount shown', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const BalanceCard(balanceMinor: null));
    expect(find.textContaining('R\$'), findsNothing);
    expect(find.bySemanticsLabel('Balance loading'), findsOneWidget);
    handle.dispose();
  });

  for (final (name, p) in [('vintem', UrdumePalette.vintem), ('balaio', UrdumePalette.balaio)]) {
    testWidgets('accent surface with inverse text and level-1 shadow in $name', (tester) async {
      await pumpKit(tester, const BalanceCard(balanceMinor: 2550), palette: p);
      expect(cardBox(tester).color, p.accent);
      expect(cardBox(tester).boxShadow, UrdumeTokens.shadow1);
      expect(textColor(tester, 'R\$ 25,50'), p.textInverse);
      expect(textColor(tester, 'Balance'), p.textInverse);
    });
  }

  testWidgets('a billion reais scales down instead of overflowing at 390 px', (tester) async {
    await pumpKit(tester, const BalanceCard(balanceMinor: 100000000000, trailing: SandboxLabel()));
    expect(tester.takeException(), isNull);
    expect(find.text('R\$ 1.000.000.000,00'), findsOneWidget);
  });

  for (final (name, p) in [('vintem', UrdumePalette.vintem), ('balaio', UrdumePalette.balaio)]) {
    testWidgets('the loading bar stands out from the accent (3:1) in $name', (tester) async {
      await pumpKit(tester, const BalanceCard(balanceMinor: null), palette: p);
      final bar = tester
          .widgetList<Container>(find.descendant(of: find.byType(BalanceCard), matching: find.byType(Container)))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.color != p.accent);
      expect(contrast(bar.color!, p.accent), greaterThanOrEqualTo(3));
    });
  }
}
