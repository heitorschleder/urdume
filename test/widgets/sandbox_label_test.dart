import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows "Sandbox" and tells screen readers what it means', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const SandboxLabel());
    expect(find.text('Sandbox'), findsOneWidget);
    expect(find.bySemanticsLabel('Sandbox. Sandbox environment: no real money moves'), findsOneWidget);
    expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'Sandbox environment: no real money moves');
    handle.dispose();
  });

  testWidgets('takes a product-specific description', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpKit(tester, const SandboxLabel(description: 'Sandbox environment: orders are never shipped'));
    expect(find.bySemanticsLabel('Sandbox. Sandbox environment: orders are never shipped'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('uses the warning pair of the palette', (tester) async {
    await pumpKit(tester, const SandboxLabel(), palette: UrdumePalette.balaio);
    expect(textColor(tester, 'Sandbox'), UrdumePalette.balaio.warningFg);
  });
}
