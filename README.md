# Urdume

Flutter UI kit for the Vintém (payments) and Balaio (marketplace) apps: design tokens, two palettes,
a flat Material 3 theme, Lucide icons and the widgets the Vintém wallet is built from. The React counterpart is
[Trama](https://github.com/heitorschleder/trama); both use the same palettes, so a screen looks the
same on the web and on the phone.

| Vintém, 390 px | Balaio, 1440 px |
| --- | --- |
| ![Specimen in the Vintém palette at 390 px](docs/screenshots/vintem-1-390.png) | ![Specimen in the Balaio palette at 1440 px](docs/screenshots/balaio-1-1440.png) |

## What is in it

| | |
| --- | --- |
| `UrdumeTokens` | Type scale (12–20 px), 4 px spacing scale, 4 px radius, 40 px controls, icon and avatar sizes, two shadow levels, 48 px tap target, 150 ms transitions |
| `UrdumePalette` | 22 colours as a `ThemeExtension`; `UrdumePalette.vintem` (teal) and `UrdumePalette.balaio` (ochre) |
| `buildUrdumeTheme(palette)` | Material 3 theme: borders instead of shadows, buttons, inputs, dialogs, snack bars, segmented buttons |
| `ScreenAppBar`, `contentPadding` | App bar and page padding that keep content in a centred 560 px column on wide screens |
| `Panel`, `SectionLabel`, `DetailRow` | The one surface level, group headings, label/value summaries |
| `Notice` | Error, success and info feedback, announced to screen readers |
| `AmountRow` | A statement line: signed amount, "money in" / "money out" / "processing" for screen readers |
| `SandboxLabel` | Marks a sandbox environment, with a description read out and shown as a tooltip |
| `BusyLabel` | Button label with a spinner for actions in flight |
| `LucideIcons`, `UrdumeIcon` | Lucide 1.84.0 (same release as Trama) at 14/16/20/24 px; hidden from screen readers unless given a `label` |
| `BalanceCard` | The balance on an accent surface with a level-1 shadow; `null` shows a loading bar |
| `QuickAction`, `QuickActionBar` | Icon-and-label shortcuts sharing a row; 48 px targets, disabled when `onPressed` is null |
| `TransactionTile`, `TransactionKind` | A statement line with an icon per type: Pix received, Pix sent, card payment, refund, or any other account entry (direction given by the caller) |
| `StatusChip`, `StatusTone` | Status label with an icon per tone (same icons as Trama's `StatusBadge`) |
| `UrdumeAvatar`, `initials` | Initials in a circle, read as the person's name |
| `EmptyState` | Icon, what is missing, and the next step |
| `formatBrl`, `parseAmount`, `AmountInputFormatter` | Money as integer centavos; till-style amount entry |

The kit holds what the wallet uses, minus its domain models. See
[ADR 0001](docs/adr/0001-name-scope-palettes.md) and, for icons and the wallet widgets,
[ADR 0002](docs/adr/0002-icons-and-wallet-widgets.md).

| Wallet widgets, Vintém, 390 px | Balaio, 1440 px |
| --- | --- |
| ![Balance card, quick actions, transactions and status chips at 390 px](docs/screenshots/vintem-1-390.png) | ![Empty state, loading balance and buttons with icons at 1440 px](docs/screenshots/balaio-2-1440.png) |

## Icons

Use `LucideIcons` from this package (do not add another icon package) through `UrdumeIcon`, so the
size comes from the scale and screen readers skip icons that sit next to a label:

```dart
Row(children: [
  const UrdumeIcon(LucideIcons.credit_card),       // decorative: the text says it
  const SizedBox(width: UrdumeTokens.space2),
  const Text('Card'),
]);
const UrdumeIcon(LucideIcons.copy, label: 'Copy code'); // stands alone: needs a label
```

## Use it

Not published (`publish_to: none`). Needs Flutter 3.50 or newer (`material_ui`). Depend on it by
path or git, pinned to a commit:

```yaml
dependencies:
  urdume:
    git:
      url: git@github.com:heitorschleder/urdume.git
      ref: <commit sha>
```

```dart
import 'package:urdume/urdume.dart';

MaterialApp(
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
);
```

Widgets read colours with `UrdumePalette.of(context)`. Under a theme not built by
`buildUrdumeTheme` they fall back to the Vintém palette instead of failing.

To publish later: remove `publish_to: none`, add `homepage`/`repository`, and run
`flutter pub publish --dry-run`.

## Specimen

`example/` shows every widget in both palettes, with a switch between them:

```bash
cd example
fvm flutter run -d chrome
```

All names, keys and amounts in it are sample data.

## Tests

Flutter 3.50.1, pinned in `.fvmrc` (use [fvm](https://fvm.app) or a matching `flutter`).

```bash
fvm flutter analyze && fvm flutter test                 # kit
(cd example && fvm flutter analyze && fvm flutter test) # specimen
```

- Every text/background pair in both palettes is checked against WCAG AA (4.5:1); focus and input
  borders against 3:1.
- Widget tests cover colours per palette, screen reader labels, long text and large amounts at
  390 px, 48 px tap targets and the column alignment at 1440 px.
- The specimen tests render it at 390 px and 1440 px, switch palettes, type amounts and open the dialog.

Screenshots for review come from the specimen's web build with Playwright:

```bash
(cd example && fvm flutter build web)
cd e2e && npm ci && npx playwright install chromium && npx playwright test
# -> e2e/screenshots/<palette>-<part>-<width>.png
```

## Decisions

See [`docs/adr/`](docs/adr/). A study guide in Portuguese is in
[`docs/how-it-works.pt-BR.md`](docs/how-it-works.pt-BR.md).

---

Built with AI under the direction and review of Heitor Schleder.
