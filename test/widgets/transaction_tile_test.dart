import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

BoxDecoration iconCircle(WidgetTester tester) => tester
    .widget<Container>(find.ancestor(of: find.byType(Icon), matching: find.byType(Container)).first)
    .decoration! as BoxDecoration;

void main() {
  test('each kind has a label, an icon and a default direction', () {
    expect(
      [for (final k in TransactionKind.values) k.label],
      ['Pix received', 'Pix sent', 'Card payment', 'Refund', 'Account entry'],
    );
    expect(
      [for (final k in TransactionKind.values) k.icon],
      [
        LucideIcons.arrow_down_left,
        LucideIcons.arrow_up_right,
        LucideIcons.credit_card,
        LucideIcons.undo_2,
        LucideIcons.arrow_left_right,
      ],
    );
    expect([for (final k in TransactionKind.values) k.incoming], [true, false, false, true, false]);
  });

  testWidgets('an account entry takes its direction from the caller', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const Column(children: [
        TransactionTile(kind: TransactionKind.other, incoming: true, title: 'Sample opening deposit', amountMinor: 100000),
        TransactionTile(kind: TransactionKind.other, incoming: false, title: 'Sample fee', amountMinor: 150),
      ]),
    );
    expect(find.text('+ R\$ 1.000,00'), findsOneWidget);
    expect(find.text('− R\$ 1,50'), findsOneWidget);
    expect(find.bySemanticsLabel('Account entry, Sample opening deposit, money in, R\$ 1.000,00'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a Pix received is money in with its icon', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const TransactionTile(kind: TransactionKind.pixIn, title: 'Pix from Ana Lima', amountMinor: 150000, trailingCaption: '09:12'));
    expect(find.text('+ R\$ 1.500,00'), findsOneWidget);
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.arrow_down_left);
    expect(find.bySemanticsLabel('Pix received, Pix from Ana Lima, money in, R\$ 1.500,00, 09:12'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a refund is money in, a card payment money out', (tester) async {
    await pumpKit(
      tester,
      const Column(children: [
        TransactionTile(kind: TransactionKind.refund, title: 'Refund from Livraria Aurora', amountMinor: 1000),
        TransactionTile(kind: TransactionKind.card, title: 'Livraria Aurora', amountMinor: 4990),
      ]),
    );
    expect(find.text('+ R\$ 10,00'), findsOneWidget);
    expect(find.text('− R\$ 49,90'), findsOneWidget);
  });

  testWidgets('a pending Pix sent says Processing in words and when read', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const TransactionTile(
        kind: TransactionKind.pixOut,
        title: 'Pix to Bruno Souza',
        subtitle: 'Bruno Souza',
        amountMinor: 1000,
        pending: true,
        trailingCaption: '14:20',
      ),
    );
    expect(find.text('Processing · Bruno Souza'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Pix sent, Pix to Bruno Souza, Bruno Souza, processing, money out, R\$ 10,00, 14:20'),
      findsOneWidget,
    );
    handle.dispose();
  });

  for (final (name, p) in [('vintem', UrdumePalette.vintem), ('balaio', UrdumePalette.balaio)]) {
    testWidgets('icon circle: success pair for money in, neutral pair for money out in $name', (tester) async {
      await pumpKit(tester, const TransactionTile(kind: TransactionKind.refund, title: 'Refund', amountMinor: 100), palette: p);
      expect(iconCircle(tester).color, p.successBg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, p.successFg);

      await pumpKit(tester, const TransactionTile(kind: TransactionKind.card, title: 'Card', amountMinor: 100), palette: p);
      expect(iconCircle(tester).color, p.neutralBg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, p.neutralFg);
    });
  }

  testWidgets('a long title is cut at 390 px', (tester) async {
    await pumpKit(tester, TransactionTile(kind: TransactionKind.pixOut, title: long(300), subtitle: long(300), amountMinor: 123456789, trailingCaption: '23:59'));
    expect(tester.takeException(), isNull);
  });
}
