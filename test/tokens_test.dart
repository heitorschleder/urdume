import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

void main() {
  test('icon sizes follow the 14/16/20/24 scale', () {
    expect([UrdumeTokens.iconSm, UrdumeTokens.iconMd, UrdumeTokens.iconLg, UrdumeTokens.iconXl], [14, 16, 20, 24]);
    expect([for (final s in UrdumeIconSize.values) s.px], [14, 16, 20, 24]);
  });

  test('avatar sizes, full radius, tap target and motion', () {
    expect([UrdumeTokens.avatarSm, UrdumeTokens.avatarMd, UrdumeTokens.avatarLg], [24, 32, 40]);
    expect(UrdumeTokens.radiusFull, 999);
    expect(UrdumeTokens.minTap, 48);
    expect(UrdumeTokens.durationFast, const Duration(milliseconds: 150));
  });

  test('two elevation levels, each two neutral shadows', () {
    expect(UrdumeTokens.shadow1, hasLength(2));
    expect(UrdumeTokens.shadow2, hasLength(2));
    for (final s in [...UrdumeTokens.shadow1, ...UrdumeTokens.shadow2]) {
      expect(s.color.r, 0);
      expect(s.color.a, lessThan(0.15));
    }
  });
}
