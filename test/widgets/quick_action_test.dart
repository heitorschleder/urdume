import 'dart:ui' show Tristate;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

List<QuickAction> wallet(void Function(String) pressed) => [
      QuickAction(icon: LucideIcons.send, label: 'Send Pix', onPressed: () => pressed('Send Pix')),
      QuickAction(icon: LucideIcons.qr_code, label: 'Receive', onPressed: () => pressed('Receive')),
      QuickAction(icon: LucideIcons.key_round, label: 'Pix keys', onPressed: () => pressed('Pix keys')),
      QuickAction(icon: LucideIcons.receipt_text, label: 'Statement', onPressed: () => pressed('Statement')),
    ];

void main() {
  testWidgets('a tap runs the action', (tester) async {
    final pressed = <String>[];
    await pumpKit(tester, QuickActionBar(actions: wallet(pressed.add)));
    await tester.tap(find.text('Receive'));
    expect(pressed, ['Receive']);
  });

  testWidgets('four actions fit 390 px with 48 px targets', (tester) async {
    await pumpKit(tester, QuickActionBar(actions: wallet((_) {})));
    expect(tester.takeException(), isNull);
    for (final action in tester.widgetList<QuickAction>(find.byType(QuickAction))) {
      final size = tester.getSize(find.byWidget(action));
      expect(size.height, greaterThanOrEqualTo(UrdumeTokens.minTap));
      expect(size.width, greaterThanOrEqualTo(UrdumeTokens.minTap));
    }
  });

  testWidgets('fits the content column at 1440 px', (tester) async {
    await pumpKit(tester, QuickActionBar(actions: wallet((_) {})), size: desktop);
    expect(tester.takeException(), isNull);
  });

  testWidgets('is a button named by its label, with the icon in the accent pair', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, QuickActionBar(actions: wallet((_) {})), palette: UrdumePalette.balaio);
    final node = tester.getSemantics(find.bySemanticsLabel('Send Pix'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.flagsCollection.isEnabled, Tristate.isTrue);
    expect(tester.widget<Icon>(find.byIcon(LucideIcons.send)).color, UrdumePalette.balaio.accentHover);
    handle.dispose();
  });

  testWidgets('without onPressed it is announced as disabled and does nothing', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const QuickActionBar(actions: [QuickAction(icon: LucideIcons.send, label: 'Send Pix', onPressed: null)]));
    final node = tester.getSemantics(find.bySemanticsLabel('Send Pix'));
    expect(node.flagsCollection.isEnabled, Tristate.isFalse);
    expect(tester.widget<Icon>(find.byIcon(LucideIcons.send)).color, UrdumePalette.vintem.textMuted);
    await tester.tap(find.text('Send Pix'));
    handle.dispose();
  });

  testWidgets('screen readers can activate it and focus it', (tester) async {
    final handle = tester.ensureSemantics();
    final pressed = <String>[];
    await pumpKit(tester, QuickActionBar(actions: wallet(pressed.add)));
    final node = tester.getSemantics(find.bySemanticsLabel('Pix keys'));
    expect(node.flagsCollection.isFocused, isNot(Tristate.none)); // focusable
    tester.semantics.tap(find.semantics.byLabel('Pix keys'));
    expect(pressed, ['Pix keys']);
    handle.dispose();
  });

  testWidgets('keyboard focus draws a focus-colour outline on the tile', (tester) async {
    await pumpKit(tester, QuickActionBar(actions: wallet((_) {})));
    BoxDecoration tile() => tester
        .widget<AnimatedContainer>(find.descendant(of: find.byType(QuickAction).first, matching: find.byType(AnimatedContainer)))
        .decoration! as BoxDecoration;
    expect((tile().border as Border?)?.top.width ?? 0, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump(const Duration(milliseconds: 200));
    final border = tile().border! as Border;
    expect(border.top.color, UrdumePalette.vintem.focus);
    expect(border.top.width, 2);
  });
}
