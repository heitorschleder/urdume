import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

Future<void> pumpScreen(WidgetTester tester, {required Size size, Widget? badge, Widget? trailing}) async {
  useViewport(tester, size);
  await tester.pumpWidget(MaterialApp(
    theme: buildUrdumeTheme(),
    home: Builder(
      builder: (context) => Scaffold(
        appBar: ScreenAppBar(title: const Text('Statement'), badge: badge, trailing: trailing),
        body: ListView(padding: contentPadding(context), children: const [Text('First line')]),
      ),
    ),
  ));
}

void main() {
  testWidgets('on desktop the title lines up with the content column', (tester) async {
    await pumpScreen(tester, size: desktop);
    const column = (1440 - UrdumeTokens.contentMax) / 2;
    expect(tester.getTopLeft(find.text('First line')).dx, column);
    expect(tester.getTopLeft(find.text('Statement')).dx, closeTo(column, 1));
  });

  testWidgets('on a phone content sits 16 px from the edges', (tester) async {
    await pumpScreen(tester, size: phone);
    expect(tester.getTopLeft(find.text('First line')).dx, UrdumeTokens.space4);
    expect(tester.getTopLeft(find.text('Statement')).dx, closeTo(UrdumeTokens.space4, 1));
  });

  testWidgets('shows the badge only when given one', (tester) async {
    await pumpScreen(tester, size: phone);
    expect(find.text('Sandbox'), findsNothing);
    await pumpScreen(tester, size: phone, badge: const SandboxLabel());
    expect(find.text('Sandbox'), findsOneWidget);
  });

  testWidgets('the trailing action ends at the content edge on desktop', (tester) async {
    await pumpScreen(
      tester,
      size: desktop,
      badge: const SandboxLabel(),
      trailing: IconButton(tooltip: 'Sign out', onPressed: () {}, icon: const Icon(Icons.logout)),
    );
    const right = 1440 - (1440 - UrdumeTokens.contentMax) / 2;
    // IconButton's 48 px tap target hangs 8 px past the 40 px visual edge.
    expect(tester.getTopRight(find.byType(IconButton)).dx, closeTo(right + UrdumeTokens.space2, 2));
  });

  testWidgets('contentPadding keeps a 560 px column centred', (tester) async {
    late EdgeInsets narrow;
    late EdgeInsets wide;
    useViewport(tester, phone);
    await tester.pumpWidget(Builder(builder: (context) {
      narrow = contentPadding(context);
      return const SizedBox();
    }));
    useViewport(tester, desktop);
    await tester.pumpWidget(Builder(builder: (context) {
      wide = contentPadding(context);
      return const SizedBox();
    }));
    expect(narrow.left, 16);
    expect(wide.left, 440);
    expect(wide.right, 440);
  });
}
