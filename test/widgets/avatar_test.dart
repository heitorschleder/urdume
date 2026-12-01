import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  group('initials', () {
    final cases = {
      '': '?',
      '   ': '?',
      'Ana': 'A',
      'Maria da Silva': 'MS',
      '  élio ': 'É',
      'Ana  Lima': 'AL',
      'Livraria Aurora (sample)': 'LA',
      '(sample)': '?',
      '— 42': '4',
      'Ícaro Øster': 'ÍØ',
    };
    for (final MapEntry(key: name, value: expected) in cases.entries) {
      test('"$name" → $expected', () => expect(initials(name), expected));
    }
  });

  testWidgets('shows initials and is read by the full name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: UrdumeAvatar('Bruno Souza')));
    expect(find.text('BS'), findsOneWidget);
    expect(find.bySemanticsLabel('Bruno Souza'), findsOneWidget);
    expect(tester.getSize(find.byType(UrdumeAvatar)), const Size(32, 32));
    handle.dispose();
  });

  testWidgets('a decorative avatar is hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: UrdumeAvatar('Bruno Souza', decorative: true)));
    expect(find.bySemanticsLabel('Bruno Souza'), findsNothing);
    expect(find.bySemanticsLabel('BS'), findsNothing);
    handle.dispose();
  });

  testWidgets('a blank name shows ? and is read as Unknown', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const Align(alignment: Alignment.centerLeft, child: UrdumeAvatar('  ')));
    expect(find.text('?'), findsOneWidget);
    expect(find.bySemanticsLabel('Unknown'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('sizes follow the avatar tokens and colours the accent pair', (tester) async {
    await pumpKit(
      tester,
      const Row(children: [UrdumeAvatar('Ana Lima', size: AvatarSize.sm), UrdumeAvatar('Ana Lima', size: AvatarSize.lg)]),
      palette: UrdumePalette.balaio,
    );
    final avatars = find.byType(UrdumeAvatar);
    expect(tester.getSize(avatars.first), const Size(24, 24));
    expect(tester.getSize(avatars.last), const Size(40, 40));
    expect(tester.widget<Text>(find.text('AL').first).style?.color, UrdumePalette.balaio.accentHover);
  });
}
