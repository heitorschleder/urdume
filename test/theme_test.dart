import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

void main() {
  test('the theme carries its palette and maps it to the colour scheme', () {
    final theme = buildUrdumeTheme(UrdumePalette.balaio);
    expect(theme.extension<UrdumePalette>(), UrdumePalette.balaio);
    expect(theme.colorScheme.primary, UrdumePalette.balaio.accent);
    expect(theme.scaffoldBackgroundColor, UrdumePalette.balaio.bg);
    expect(theme.colorScheme.outline, UrdumePalette.balaio.borderStrong);
  });

  test('segmented buttons use the 4 px corners and the strong border, not a pill', () {
    final style = buildUrdumeTheme(UrdumePalette.balaio).segmentedButtonTheme.style!;
    final shape = style.shape!.resolve({})! as RoundedRectangleBorder;
    expect(shape.borderRadius, UrdumeTokens.borderRadius);
    expect(style.side!.resolve({})!.color, UrdumePalette.balaio.borderStrong);
  });

  test('small body text stays muted after the body colour is applied', () {
    for (final palette in [UrdumePalette.vintem, UrdumePalette.balaio]) {
      final theme = buildUrdumeTheme(palette);
      expect(theme.textTheme.bodySmall!.color, palette.textMuted);
      expect(theme.textTheme.bodyMedium!.color, palette.text);
    }
  });

  test('the default theme is Vintém', () {
    expect(buildUrdumeTheme().extension<UrdumePalette>(), UrdumePalette.vintem);
  });

  testWidgets('a widget under a plain ThemeData still gets a palette', (tester) async {
    late UrdumePalette palette;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(),
      home: Builder(builder: (context) {
        palette = UrdumePalette.of(context);
        return const SizedBox();
      }),
    ));
    expect(palette, UrdumePalette.vintem);
  });

  testWidgets('UrdumePalette.of reads the palette of the surrounding theme', (tester) async {
    late UrdumePalette palette;
    await tester.pumpWidget(MaterialApp(
      theme: buildUrdumeTheme(UrdumePalette.balaio),
      home: Builder(builder: (context) {
        palette = UrdumePalette.of(context);
        return const SizedBox();
      }),
    ));
    expect(palette, UrdumePalette.balaio);
  });
}
