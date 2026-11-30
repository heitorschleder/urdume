import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  double channel(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) => 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final (la, lb) = (luminance(a), luminance(b));
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('contrast helper matches known values', () {
    expect(contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)), closeTo(21, 0.01));
    expect(contrast(const Color(0xFF777777), const Color(0xFFFFFFFF)), closeTo(4.48, 0.01));
  });

  for (final (name, p) in [('vintem', UrdumePalette.vintem), ('balaio', UrdumePalette.balaio)]) {
    group('$name palette', () {
      final text = <String, (Color, Color)>{
        'text/bg': (p.text, p.bg),
        'text/surface': (p.text, p.surface),
        'text/surfaceMuted': (p.text, p.surfaceMuted),
        'textMuted/surface': (p.textMuted, p.surface),
        'textMuted/bg': (p.textMuted, p.bg),
        'textInverse/accent': (p.textInverse, p.accent),
        'textInverse/accentHover': (p.textInverse, p.accentHover),
        'textInverse/text (snack bar)': (p.textInverse, p.text),
        'accent/surface': (p.accent, p.surface),
        'accentHover/accentSubtle': (p.accentHover, p.accentSubtle),
        'successFg/successBg': (p.successFg, p.successBg),
        'successFg/surface': (p.successFg, p.surface),
        'warningFg/warningBg': (p.warningFg, p.warningBg),
        'dangerFg/dangerBg': (p.dangerFg, p.dangerBg),
        'dangerFg/surface': (p.dangerFg, p.surface),
        'infoFg/infoBg': (p.infoFg, p.infoBg),
        'neutralFg/neutralBg': (p.neutralFg, p.neutralBg),
        'textMuted/neutralBg (disabled button)': (p.textMuted, p.neutralBg),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in text.entries) {
        test('$pair meets 4.5:1', () => expect(contrast(fg, bg), greaterThanOrEqualTo(4.5)));
      }
      final ui = <String, (Color, Color)>{
        'focus/surface': (p.focus, p.surface),
        'borderStrong/surface': (p.borderStrong, p.surface),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in ui.entries) {
        test('$pair meets 3:1', () => expect(contrast(fg, bg), greaterThanOrEqualTo(3)));
      }
    });
  }

  test('lerp goes from one palette to the other', () {
    expect(UrdumePalette.vintem.lerp(UrdumePalette.balaio, 0), UrdumePalette.vintem);
    expect(UrdumePalette.vintem.lerp(UrdumePalette.balaio, 1), UrdumePalette.balaio);
    expect(UrdumePalette.vintem.lerp(null, 0.5), UrdumePalette.vintem);
  });

  test('copyWith replaces only the named colour', () {
    final p = UrdumePalette.vintem.copyWith(accent: const Color(0xFF000000));
    expect(p.accent, const Color(0xFF000000));
    expect(p.copyWith(accent: UrdumePalette.vintem.accent), UrdumePalette.vintem);
  });
}
