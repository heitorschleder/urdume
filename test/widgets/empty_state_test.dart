import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  testWidgets('explains what is missing and offers the next step', (tester) async {
    var pressed = 0;
    await pumpKit(
      tester,
      EmptyState(
        icon: LucideIcons.inbox,
        title: 'No transactions yet',
        message: 'Money you send or receive with Pix shows up here.',
        action: OutlinedButton(onPressed: () => pressed++, child: const Text('Receive with Pix')),
      ),
    );
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('Money you send or receive with Pix shows up here.'), findsOneWidget);
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.inbox);
    expect(tester.widget<Icon>(find.byType(Icon)).size, UrdumeTokens.iconXl);
    await tester.tap(find.text('Receive with Pix'));
    expect(pressed, 1);
  });

  testWidgets('without an icon or action shows only the text', (tester) async {
    await pumpKit(tester, const EmptyState(title: 'No keys', message: 'Add a Pix key to receive money.'));
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.text('No keys'), findsOneWidget);
  });

  testWidgets('a long message wraps at 390 px', (tester) async {
    await pumpKit(tester, EmptyState(icon: LucideIcons.inbox, title: 'Nothing here', message: long(500)));
    expect(tester.takeException(), isNull);
  });
}
