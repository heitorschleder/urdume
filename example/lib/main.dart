import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:urdume/urdume.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // On the web the semantics tree is what browsers and Playwright see as
  // labelled fields and buttons; build it from the start.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(const SpecimenApp());
}

enum Product { vintem, balaio }

/// Every Urdume widget on one page, with a switch between the two palettes.
class SpecimenApp extends StatefulWidget {
  const SpecimenApp({super.key});

  @override
  State<SpecimenApp> createState() => _SpecimenAppState();
}

class _SpecimenAppState extends State<SpecimenApp> {
  var _product = Product.vintem;

  @override
  Widget build(BuildContext context) {
    final palette = switch (_product) {
      Product.vintem => UrdumePalette.vintem,
      Product.balaio => UrdumePalette.balaio,
    };
    return MaterialApp(
      title: 'Urdume specimen',
      debugShowCheckedModeBanner: false,
      theme: buildUrdumeTheme(palette),
      home: SpecimenPage(product: _product, onProduct: (product) => setState(() => _product = product)),
    );
  }
}

class SpecimenPage extends StatefulWidget {
  const SpecimenPage({super.key, required this.product, required this.onProduct});

  final Product product;
  final ValueChanged<Product> onProduct;

  @override
  State<SpecimenPage> createState() => _SpecimenPageState();
}

class _SpecimenPageState extends State<SpecimenPage> {
  static const _sampleBalance = 150000;

  final _amount = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _pressed(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Pressed "$label". The specimen sends nothing.')));
  }

  Future<void> _openDialog() {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave without confirming?'),
        content: const Text('The transfer has not been confirmed. If you leave, check the statement before sending it again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Leave')),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Stay')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minor = parseAmount(_amount.text);
    const gap = SizedBox(height: UrdumeTokens.space6);
    return Scaffold(
      appBar: const ScreenAppBar(title: Text('Urdume specimen'), badge: SandboxLabel()),
      body: ListView(
        padding: contentPadding(context),
        children: [
          const SectionLabel('Palette'),
          SegmentedButton<Product>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Product.vintem, label: Text('Vintém')),
              ButtonSegment(value: Product.balaio, label: Text('Balaio')),
            ],
            selected: {widget.product},
            onSelectionChanged: (selection) => widget.onProduct(selection.single),
          ),
          gap,
          const SectionLabel('Buttons'),
          Wrap(
            spacing: UrdumeTokens.space2,
            runSpacing: UrdumeTokens.space2,
            children: [
              FilledButton(onPressed: () => _pressed('Send Pix'), child: const Text('Send Pix')),
              OutlinedButton(onPressed: () => _pressed('Copy code'), child: const Text('Copy code')),
              TextButton(onPressed: () => _pressed('Cancel'), child: const Text('Cancel')),
              const FilledButton(onPressed: null, child: Text('Disabled')),
              const FilledButton(onPressed: null, child: BusyLabel('Sending')),
            ],
          ),
          gap,
          const SectionLabel('Amount field'),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [AmountInputFormatter()],
            decoration: InputDecoration(
              labelText: 'Amount (R\$)',
              helperText: 'Digits fill from the right, as on a till.',
              errorText: minor > _sampleBalance ? 'More than the sample balance of ${formatBrl(_sampleBalance)}.' : null,
            ),
          ),
          const SizedBox(height: UrdumeTokens.space2),
          Text('Reads as $minor centavos.', style: Theme.of(context).textTheme.bodySmall),
          gap,
          const SectionLabel('Notices'),
          const Notice('The wallet is not responding. Your transfer was not sent; try again.'),
          const SizedBox(height: UrdumeTokens.space2),
          const Notice('Pix sent to Bruno Souza.', tone: NoticeTone.success),
          const SizedBox(height: UrdumeTokens.space2),
          const Notice('Pix codes expire after 15 minutes.', tone: NoticeTone.info),
          gap,
          const SectionLabel('Summary'),
          const Panel(
            child: Column(
              children: [
                DetailRow('To', children: [Text('Bruno Souza'), Text('CPF •••.444.777-••')]),
                DetailRow('Key', children: [Text('bruno.souza@example.com')]),
                DetailRow('Amount', children: [Text('R\$ 25,50', style: TextStyle(fontFeatures: UrdumeTokens.tabular))]),
              ],
            ),
          ),
          gap,
          const SectionLabel('Today'),
          const Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AmountRow(
                  title: 'Pix to Bruno Souza',
                  subtitle: 'Bruno Souza',
                  amountMinor: 1000,
                  direction: AmountDirection.pending,
                  trailingCaption: '14:20',
                ),
                Divider(),
                AmountRow(
                  title: 'Pix from Ana Lima',
                  subtitle: 'Ana Lima',
                  amountMinor: 150000,
                  direction: AmountDirection.incoming,
                  trailingCaption: '09:12',
                ),
                Divider(),
                AmountRow(
                  title: 'Pix to Bruno Souza',
                  subtitle: 'Bruno Souza',
                  amountMinor: 2550,
                  direction: AmountDirection.outgoing,
                  trailingCaption: '08:47',
                ),
              ],
            ),
          ),
          gap,
          const SectionLabel('Dialog'),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(onPressed: _openDialog, child: const Text('Open dialog')),
          ),
          gap,
          Text(
            'Names, keys and amounts on this page are sample data.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
