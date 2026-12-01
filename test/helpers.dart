import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

/// Phone (390 px) and desktop browser (1440 px) widths the kit must fit.
const phone = Size(390, 844);
const desktop = Size(1440, 900);

void useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps [child] in a scrolling page under the Urdume theme for [palette].
Future<void> pumpKit(
  WidgetTester tester,
  Widget child, {
  UrdumePalette palette = UrdumePalette.vintem,
  Size size = phone,
}) async {
  useViewport(tester, size);
  await tester.pumpWidget(MaterialApp(
    theme: buildUrdumeTheme(palette),
    home: Scaffold(body: ListView(children: [child])),
  ));
}

/// Colour the [Text] showing [text] is painted with.
Color? textColor(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style?.color;

/// Semantics flags of the nearest [Semantics] widget above [finder].
SemanticsProperties semanticsAbove(WidgetTester tester, Finder finder) =>
    tester.widget<Semantics>(find.ancestor(of: finder, matching: find.byType(Semantics)).first).properties;

String long(int length) => List.filled(length, 'a').join().replaceAllMapped(RegExp('a{9}'), (m) => '${m[0]} ');
