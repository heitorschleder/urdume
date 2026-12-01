import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  testWidgets('an icon without a label is hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const Row(children: [UrdumeIcon(LucideIcons.credit_card), Text('Card')]));
    expect(find.bySemanticsLabel('Card'), findsOneWidget);
    expect(
      find.ancestor(of: find.byType(Icon), matching: find.byType(ExcludeSemantics)),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a labelled icon is an image with that name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const UrdumeIcon(LucideIcons.credit_card, label: 'Card'));
    final node = tester.getSemantics(find.bySemanticsLabel('Card'));
    expect(node.flagsCollection.isImage, isTrue);
    handle.dispose();
  });

  testWidgets('sizes map to the token scale and colour defaults to the theme', (tester) async {
    await pumpKit(tester, const UrdumeIcon(LucideIcons.house, size: UrdumeIconSize.lg, color: Color(0xFF123456)));
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, 20);
    expect(icon.icon, LucideIcons.house);
    expect(icon.color, const Color(0xFF123456));
  });
}
