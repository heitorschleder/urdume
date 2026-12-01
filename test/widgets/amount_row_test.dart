import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  testWidgets('money in has a plus sign, the success colour and says so', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const AmountRow(title: 'Pix from Bruno Souza', amountMinor: 150000, direction: AmountDirection.incoming, trailingCaption: '14:05'),
    );
    expect(find.text('+ R\$ 1.500,00'), findsOneWidget);
    expect(textColor(tester, '+ R\$ 1.500,00'), UrdumePalette.vintem.successFg);
    expect(find.bySemanticsLabel('Pix from Bruno Souza, money in, R\$ 1.500,00, 14:05'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('money out has a minus sign and the text colour', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const AmountRow(title: 'Pix to Ana Lima', subtitle: 'Ana Lima', amountMinor: 2550, direction: AmountDirection.outgoing),
    );
    expect(find.text('− R\$ 25,50'), findsOneWidget);
    expect(textColor(tester, '− R\$ 25,50'), UrdumePalette.vintem.text);
    expect(find.bySemanticsLabel('Pix to Ana Lima, Ana Lima, money out, R\$ 25,50'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a pending amount says "Processing" in words and reads as money out once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(
      tester,
      const AmountRow(
        title: 'Pix to Bruno Souza',
        subtitle: 'Bruno Souza',
        amountMinor: 1000,
        direction: AmountDirection.pending,
        trailingCaption: '14:20',
      ),
      palette: UrdumePalette.balaio,
    );
    expect(find.text('− R\$ 10,00'), findsOneWidget);
    expect(textColor(tester, '− R\$ 10,00'), UrdumePalette.balaio.textMuted);
    expect(find.text('Processing · Bruno Souza'), findsOneWidget);
    expect(find.bySemanticsLabel('Pix to Bruno Souza, Bruno Souza, processing, money out, R\$ 10,00, 14:20'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a pending amount without a subtitle still shows "Processing"', (tester) async {
    await pumpKit(tester, const AmountRow(title: 'Pix to Bruno Souza', amountMinor: 1000, direction: AmountDirection.pending));
    expect(find.text('Processing'), findsOneWidget);
  });

  testWidgets('the amount sits flush with the right padding', (tester) async {
    await pumpKit(
      tester,
      const AmountRow(title: 'Pix from Ana Lima', amountMinor: 100, direction: AmountDirection.incoming, trailingCaption: '09:12'),
    );
    expect(tester.getTopRight(find.text('+ R\$ 1,00')).dx, 390 - UrdumeTokens.space4);
    expect(tester.getTopRight(find.text('09:12')).dx, 390 - UrdumeTokens.space4);
  });

  testWidgets('a long caption is cut instead of overflowing at 390 px', (tester) async {
    await pumpKit(
      tester,
      const AmountRow(
        title: 'Pix to Bruno Souza',
        amountMinor: 123456789,
        direction: AmountDirection.outgoing,
        trailingCaption: 'Scheduled for tomorrow morning at 09:00 local time',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('long title and subtitle are cut with an ellipsis at 390 px', (tester) async {
    await pumpKit(
      tester,
      AmountRow(title: long(200), subtitle: long(200), amountMinor: 123456789, direction: AmountDirection.outgoing, trailingCaption: '23:59'),
    );
    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.text(long(200)).first).overflow, TextOverflow.ellipsis);
  });
}
