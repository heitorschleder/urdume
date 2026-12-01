import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

BoxDecoration chipBox(WidgetTester tester) => tester
    .widget<Container>(find.descendant(of: find.byType(StatusChip), matching: find.byType(Container)).first)
    .decoration! as BoxDecoration;

void main() {
  test('each tone has the same default icon as Trama', () {
    expect(defaultStatusIcon(StatusTone.success), LucideIcons.circle_check);
    expect(defaultStatusIcon(StatusTone.warning), LucideIcons.triangle_exclamation_point);
    expect(defaultStatusIcon(StatusTone.danger), LucideIcons.circle_x);
    expect(defaultStatusIcon(StatusTone.info), LucideIcons.info);
    expect(defaultStatusIcon(StatusTone.neutral), LucideIcons.circle_dashed);
  });

  testWidgets('shows its label beside the tone icon', (tester) async {
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: StatusChip('Completed', tone: StatusTone.success)));
    expect(find.text('Completed'), findsOneWidget);
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.circle_check);
    expect(tester.widget<Icon>(find.byType(Icon)).size, UrdumeTokens.iconSm);
  });

  for (final (name, p) in [('vintem', UrdumePalette.vintem), ('balaio', UrdumePalette.balaio)]) {
    testWidgets('danger uses the danger pair in $name', (tester) async {
      await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: StatusChip('Failed', tone: StatusTone.danger)), palette: p);
      expect(textColor(tester, 'Failed'), p.dangerFg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, p.dangerFg);
      expect(chipBox(tester).color, p.dangerBg);
    });
  }

  testWidgets('a custom icon replaces the default', (tester) async {
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: StatusChip('Shipped', tone: StatusTone.info, icon: LucideIcons.truck)));
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.truck);
  });

  testWidgets('screen readers hear the label once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: StatusChip('Expired', tone: StatusTone.neutral)));
    expect(find.bySemanticsLabel('Expired'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a long label is cut, not overflowed, at 390 px', (tester) async {
    await pumpKit(tester, StatusChip(long(300), tone: StatusTone.warning));
    expect(tester.takeException(), isNull);
  });
}
