import 'package:flutter/painting.dart';

/// Structure tokens shared by every palette: type scale, 4 px spacing scale,
/// shape and widths. Colours live in `UrdumePalette`, so an app changes its
/// look by picking a palette, not by editing these.
abstract final class UrdumeTokens {
  // Type
  static const textXs = 12.0;
  static const textSm = 13.0;
  static const textMd = 14.0;
  static const textLg = 16.0;
  static const textXl = 20.0;

  // Space (4 px scale)
  static const space1 = 4.0;
  static const space2 = 8.0;
  static const space3 = 12.0;
  static const space4 = 16.0;
  static const space5 = 20.0;
  static const space6 = 24.0;
  static const space8 = 32.0;

  // Shape
  static const radius = 4.0;
  static const borderRadius = BorderRadius.all(Radius.circular(radius));
  static const controlHeight = 40.0;

  /// Widest the content column gets on tablets and desktop browsers.
  static const contentMax = 560.0;

  /// Widest a dialog gets, so its text stays a readable measure on desktop.
  static const dialogMax = 400.0;

  /// Digits of equal width so amounts line up in columns.
  static const tabular = [FontFeature.tabularFigures()];
}
