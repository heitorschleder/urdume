import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urdume/urdume.dart';

// Keeps the README's usage example compiling and rendering.
void main() {
  testWidgets('README example renders', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildUrdumeTheme(UrdumePalette.balaio),
      home: Scaffold(
        appBar: const ScreenAppBar(title: Text('Orders'), badge: SandboxLabel()),
        body: Builder(
          builder: (context) => ListView(
            padding: contentPadding(context),
            children: const [
              SectionLabel('Today'),
              Panel(
                padding: EdgeInsets.zero,
                child: AmountRow(title: 'Order 1042', amountMinor: 8990, direction: AmountDirection.incoming),
              ),
            ],
          ),
        ),
      ),
    ));
    expect(find.text('+ R\$ 89,90'), findsOneWidget);
  });
}
