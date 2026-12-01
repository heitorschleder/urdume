import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  testWidgets('Panel is a bordered surface from the palette', (tester) async {
    await pumpKit(tester, const Panel(child: Text('Balance')), palette: UrdumePalette.balaio);
    final box = tester
        .widget<DecoratedBox>(find.ancestor(of: find.text('Balance'), matching: find.byType(DecoratedBox)).first)
        .decoration as BoxDecoration;
    expect(box.color, UrdumePalette.balaio.surface);
    expect((box.border! as Border).top.color, UrdumePalette.balaio.border);
    expect(box.borderRadius, UrdumeTokens.borderRadius);
  });

  testWidgets('SectionLabel is a header for screen readers', (tester) async {
    await pumpKit(tester, const SectionLabel('Today'));
    expect(semanticsAbove(tester, find.text('Today')).header, isTrue);
    expect(textColor(tester, 'Today'), UrdumePalette.vintem.textMuted);
  });

  testWidgets('DetailRow lines values up after a fixed label column', (tester) async {
    await pumpKit(
      tester,
      const Column(children: [
        DetailRow('To', children: [Text('Bruno Souza')]),
        DetailRow('Key', children: [Text('bruno@example.com')]),
      ]),
    );
    expect(tester.getTopLeft(find.text('Bruno Souza')).dx, tester.getTopLeft(find.text('bruno@example.com')).dx);
    expect(tester.getTopLeft(find.text('Bruno Souza')).dx, 96 + UrdumeTokens.space3);
  });

  testWidgets('DetailRow wraps a long value at 390 px', (tester) async {
    await pumpKit(tester, DetailRow('Code', children: [Text(long(300))]));
    expect(tester.takeException(), isNull);
  });

  testWidgets('BusyLabel shows a spinner beside its text', (tester) async {
    await pumpKit(tester, FilledButton(onPressed: null, child: const BusyLabel('Sending')));
    expect(find.text('Sending'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
