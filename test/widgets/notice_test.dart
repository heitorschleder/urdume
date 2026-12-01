import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

BoxDecoration noticeBox(WidgetTester tester, String message) => tester
    .widget<Container>(find.ancestor(of: find.text(message), matching: find.byType(Container)).first)
    .decoration! as BoxDecoration;

void main() {
  testWidgets('an error notice uses the danger pair and is a live region', (tester) async {
    await pumpKit(tester, const Notice('The wallet is not responding.'));
    expect(textColor(tester, 'The wallet is not responding.'), UrdumePalette.vintem.dangerFg);
    expect(noticeBox(tester, 'The wallet is not responding.').color, UrdumePalette.vintem.dangerBg);
    expect(semanticsAbove(tester, find.text('The wallet is not responding.')).liveRegion, isTrue);
  });

  testWidgets('tones map to their status pair in the current palette', (tester) async {
    await pumpKit(
      tester,
      const Column(children: [
        Notice('Saved.', tone: NoticeTone.success),
        Notice('Codes expire in 15 minutes.', tone: NoticeTone.info),
      ]),
      palette: UrdumePalette.balaio,
    );
    expect(textColor(tester, 'Saved.'), UrdumePalette.balaio.successFg);
    expect(noticeBox(tester, 'Saved.').color, UrdumePalette.balaio.successBg);
    expect(textColor(tester, 'Codes expire in 15 minutes.'), UrdumePalette.balaio.infoFg);
  });

  testWidgets('a long message wraps at 390 px', (tester) async {
    await pumpKit(tester, Notice(long(400)));
    expect(tester.takeException(), isNull);
  });
}
