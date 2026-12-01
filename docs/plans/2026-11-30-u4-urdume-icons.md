# U4 — Urdume: icons, balance card, transaction tiles, quick actions Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give `urdume` (shared Flutter kit) what the U5 wallet redesign needs: one pinned outline icon set, a balance card, a transaction tile with an icon per type, quick action buttons, status chips, avatars with initials, empty states and elevation tokens, all shown in the specimen app.

**Architecture:** Same package and conventions (widgets read `UrdumePalette.of(context)`, sizes from `UrdumeTokens`, one file per widget under `lib/src/widgets/`, one test file per widget). The kit first moves to Flutter 3.50.1 and the `material_ui` / `cupertino_ui` packages, because its consumer (vintem wallet, P7) already did and Flutter 3.50 no longer exports `CupertinoPageTransitionsBuilder` from `flutter/material`. Icons come from `flutter_lucide` 1.84.0 (exact pin) — the same Lucide release Trama pins as `lucide-react` 1.84.0, so web and phone show the same glyphs. `UrdumeIcon` fixes size and accessibility; status/kind → icon maps live in the kit so apps cannot drift.

**Tech Stack:** Flutter 3.50.1 / Dart 3.14 (fvm), `material_ui`, `cupertino_ui`, `flutter_lucide` 1.84.0, flutter_test, Playwright (screenshots of the web build).

**Spec:** backlog item U4 in `docs/superpowers/plans/2026-11-29-roadmap-backlog.md`; `docs/DESIGN-RULES.md` "Visual richness"; Trama's U1 plan (`2026-11-30-u1-trama-kit.md`) for parity of names and status icons.

## Global Constraints

- Public text in English; `docs/how-it-works.pt-BR.md` in Portuguese.
- Every commit ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- One icon package (`flutter_lucide`, exact version `1.84.0`), one size scale. An icon never carries meaning alone: a text label next to it, or a semantics label.
- No emoji as icons, no decorative gradients/glows; transitions ≤ 200 ms.
- Every text/background pair a widget uses passes WCAG AA (4.5:1) in both palettes; icon/background pairs 3:1.
- `publish_to: 'none'` stays. Nothing is published.
- Every widget fits 390 px wide and the 560 px content column at 1440 px without overflow.
- The repo's `CLAUDE.md` gets the "Visual richness" section copied from DESIGN-RULES.
- Names and amounts in the specimen are sample data and say so.

## Review Focus

1. `initials` with empty/whitespace name, one word, lowercase accents (`"  élio "`), extra inner spaces, a name with brackets (`"Livraria Aurora (sample)"`, the bug trama#2 had) → `?`, `É`, `MS`, `LA` — letters only. Test in Task 3.
2. `TransactionTile` for a pending Pix out must still say "Processing" in words and keep the screen-reader label `Pix sent, <title>, processing, money out, R$ …`; a refund is money in. Test in Task 5.
3. `BalanceCard` with a balance of R$ 1.000.000.000,00 at 390 px → no overflow (amount scales down, not cut). Test in Task 4.
4. `QuickActionBar` with 4 actions at 390 px and long labels ("Statement", "Receive") → no overflow, each target ≥ 48 × 48. Disabled action (`onPressed: null`) is announced as disabled. Test in Task 4.
5. A consumer on Flutter 3.50.1 importing `material_ui` uses `buildUrdumeTheme` with its `MaterialApp` (same `ThemeData` type). Checked in Task 1 by the specimen, which imports `material_ui`.

---

### Task 1: Flutter 3.50.1 and `material_ui`

**Files:** Modify `.fvmrc` (`3.50.1`), `pubspec.yaml` (`sdk: ^3.14.0`, `flutter: ">=3.50.0"`, add `material_ui: ^1.11.1`, `cupertino_ui: ^1.1.7` — same ranges as vintem's wallet), `pubspec.lock`, `example/pubspec.yaml` (+ `material_ui`), `example/pubspec.lock`, every `lib/`, `test/`, `example/` import of `package:flutter/material.dart` → `package:material_ui/material_ui.dart`; `lib/src/theme.dart` imports `CupertinoPageTransitionsBuilder` from `package:cupertino_ui/cupertino_ui.dart`; `.github/workflows/ci.yml` (`flutter-version: 3.50.1`); README "Tests" line; `analysis_options.yaml` (exclusions if `pub get` asks).

- [ ] Step 1: `fvm use 3.50.1` then `fvm flutter analyze` → FAILS (deprecated `flutter/material.dart`, `CupertinoPageTransitionsBuilder` undefined). This is the failing check.
- [ ] Step 2: Add the packages, migrate imports.
- [ ] Step 3: `fvm flutter analyze && fvm flutter test` and the same in `example/` → "No issues found!", all pass.
- [ ] Step 4: Commit `build: Flutter 3.50.1 with material_ui and cupertino_ui`.

### Task 2: Icon package, tokens, `UrdumeIcon`, `StatusChip`

**Files:** Modify `pubspec.yaml` (`flutter_lucide: 1.84.0` exact), `lib/src/tokens.dart`, `lib/urdume.dart`. Create `lib/src/widgets/urdume_icon.dart`, `lib/src/widgets/status_chip.dart`, `test/tokens_test.dart`, `test/widgets/urdume_icon_test.dart`, `test/widgets/status_chip_test.dart`. Re-export `LucideIcons` from `lib/urdume.dart` (`export 'package:flutter_lucide/flutter_lucide.dart' show LucideIcons;`) so apps never add a second icon dependency.

**Interfaces (produces):**
- `UrdumeTokens`: `iconSm = 14.0`, `iconMd = 16.0`, `iconLg = 20.0`, `iconXl = 24.0`; `avatarSm = 24.0`, `avatarMd = 32.0`, `avatarLg = 40.0`; `radiusFull = 999.0`; `minTap = 48.0`; `durationFast = Duration(milliseconds: 150)`; `shadow1` (`List<BoxShadow>`: `Color(0x14000000)` blur 2 y 1 + `Color(0x0F000000)` blur 3 y 1), `shadow2` (`Color(0x1A000000)` blur 12 y 4 + `Color(0x0F000000)` blur 4 y 2). Neutral black with low alpha, not themed.
- `enum UrdumeIconSize { sm, md, lg, xl }` with `double get px`.
- `UrdumeIcon(IconData icon, {UrdumeIconSize size = UrdumeIconSize.md, String? label, Color? color})` → no label: `ExcludeSemantics(Icon(...))`; label: `Semantics(label: label, image: true, child: ExcludeSemantics(Icon(...)))`.
- `enum StatusTone { success, warning, danger, info, neutral }`; `IconData defaultStatusIcon(StatusTone)`: success `circle_check`, warning `triangle_exclamation_point` (Lucide 1.x name of Trama's `TriangleAlert`), danger `circle_x`, info `info`, neutral `circle_dashed`.
- `StatusChip(String label, {required StatusTone tone, IconData? icon})` → pill (`radiusFull`), tone bg/fg pair, `iconSm` icon (hidden) + label `textXs` w500; semantics = label only.

- [ ] Step 1: Failing tests: tokens values (incl. `shadow1.length == 2`, `minTap == 48`); `UrdumeIcon` without label has no semantics node (`find.bySemanticsLabel` none, `tester.getSemantics` shows no image), with label is found by `find.bySemanticsLabel('Card')` and flagged image; size `lg` → `Icon.size == 20`; StatusChip renders label, `Icon.icon == LucideIcons.circle_check` for success, `danger` uses `p.dangerFg` for text and icon and `p.dangerBg` for background in both palettes, custom icon replaces default, long label at 390 px no overflow (ellipsis).
- [ ] Step 2: Run → fail. Step 3: implement. Step 4: green. Step 5: commit `feat: Lucide icons, icon and avatar tokens, UrdumeIcon, StatusChip`.

### Task 3: `UrdumeAvatar`, `initials`, `EmptyState`

**Files:** Create `lib/src/widgets/avatar.dart`, `lib/src/widgets/empty_state.dart`, tests `test/widgets/avatar_test.dart`, `test/widgets/empty_state_test.dart`. Export.

**Interfaces (produces):**
- `String initials(String name)` — split trimmed name on whitespace; strip every non-letter character from each word (`RegExp(r'\p{L}', unicode: true)`), drop words left empty; none → `'?'`; one word → its first letter; else first letters of first and last word; `toUpperCase()`. Iterate by runes, not code units.
- `enum AvatarSize { sm, md, lg }` → `avatarSm/Md/Lg`.
- `UrdumeAvatar(String name, {AvatarSize size = AvatarSize.md, bool decorative = false})` → circle, `accentSubtle` bg, `accentHover` text, w600, font = 40 % of diameter; semantics label `name` (blank → `'Unknown'`), or excluded when decorative.
- `EmptyState({required String title, required String message, IconData? icon, Widget? action})` → centred column: icon `iconXl` in a 48 px `surfaceMuted` circle (hidden from semantics), title `titleSmall`, message `bodySmall` centred, then `action`. No panel of its own.

- [ ] Step 1: Failing tests: `initials` cases `''`→`?`, `'   '`→`?`, `'Ana'`→`A`, `'Maria da Silva'`→`MS`, `'  élio '`→`É`, `'Livraria Aurora (sample)'`→`LA`, `'(sample)'`→`S`, `'Ana  Lima'`→`AL`; avatar semantics label `Bruno Souza`, `decorative` → none, blank name → `Unknown` and shows `?`, `lg` → 40 × 40; EmptyState shows title, message, action button tappable; without icon no `Icon`; long message wraps at 390 px.
- [ ] Steps 2–5 as above; commit `feat: avatar with initials and empty state`.

### Task 4: `BalanceCard`, `QuickAction`, `QuickActionBar`

**Files:** Create `lib/src/widgets/balance_card.dart`, `lib/src/widgets/quick_action.dart`, tests. Export.

**Interfaces (produces):**
- `BalanceCard({required int? balanceMinor, String label = 'Balance', String? caption, Widget? trailing})` → accent-filled block (`p.accent` bg, `p.textInverse` text, `borderRadius`, `shadow1`), label `textSm`, amount `formatBrl` in 28 px w600 tabular inside `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)`, optional caption `textSm` (inverse at 0.85 opacity is NOT allowed — keep full `textInverse` for contrast), optional `trailing` top-right (e.g. a `SandboxLabel`). `balanceMinor == null` → a 120 × 28 rounded bar in `accentHover` and semantics `'$label loading'`. Semantics of the whole card: `'$label, ${formatBrl(balanceMinor)}'` (excludeSemantics, container).
- `QuickAction({required IconData icon, required String label, required VoidCallback? onPressed})` → `InkWell` with min `minTap` height, column: 44 px `accentSubtle` square (`borderRadius`) with `iconLg` icon in `accentHover`, then label `textSm` w500 (max 1 line, ellipsis). Semantics: button, label, enabled = `onPressed != null`; disabled colours `neutralBg` / `textMuted`. Hover/focus via InkWell overlay with `UrdumeTokens.durationFast`.
- `QuickActionBar({required List<QuickAction> actions})` → `Row` of `Expanded` children, `space2` gap.

- [ ] Step 1: Failing tests: card shows `'R\$ 1.500,00'` and label, semantics `'Balance, R\$ 1.500,00'`; null → semantics `'Balance loading'` and no amount text; `100000000000` minor at 390 px no exception; amount text colour `textInverse`, box colour `accent` in both palettes; quick action tap calls back; disabled → semantics not enabled, no callback; 4 actions with labels `Send Pix`, `Receive`, `Pix keys`, `Statement` at 390 px no overflow and each `tester.getSize` ≥ 48 high; at 1440 px inside a 560 px column no exception.
- [ ] Steps 2–5; commit `feat: balance card and quick actions`.

### Task 5: `TransactionTile`

**Files:** Modify `lib/src/widgets/amount_row.dart` (add `Widget? leading`, `String? spokenKind`), create `lib/src/widgets/transaction_tile.dart`, tests `test/widgets/transaction_tile_test.dart`; extend `test/widgets/amount_row_test.dart` (old calls unchanged). Export.

**Interfaces (produces):**
- `AmountRow` gains `leading` (placed before the text column with `space3` gap, top-aligned) and `spokenKind` (prepended to the semantics label when set). Existing output identical when both null.
- `enum TransactionKind { pixIn, pixOut, card, refund }` with `String get label` (`'Pix received'`, `'Pix sent'`, `'Card payment'`, `'Refund'`), `IconData get icon` (`arrow_down_left`, `arrow_up_right`, `credit_card`, `undo_2`), `bool get incoming` (pixIn, refund).
- `TransactionTile({required TransactionKind kind, required String title, String? subtitle, required int amountMinor, bool pending = false, String? trailingCaption})` → `AmountRow` with `leading` = 36 px circle (incoming: `successBg`/`successFg`; outgoing: `neutralBg`/`neutralFg`) holding the hidden `iconMd` icon, `spokenKind: kind.label`, direction: incoming → `incoming`; outgoing → `pending ? pending : outgoing`. `pending` on an incoming kind is ignored (assert in debug).

- [ ] Step 1: Failing tests: old `AmountRow` semantics label unchanged; pixIn shows `+ R\$ 1.500,00` and `Icon.icon == LucideIcons.arrow_down_left`; refund is `+` and incoming colours; card is `−`; pending pixOut shows `Processing · Bruno Souza` and semantics `'Pix sent, Pix to Bruno Souza, Bruno Souza, processing, money out, R\$ 10,00, 14:20'`; long title at 390 px no overflow; icon circle colours per palette.
- [ ] Steps 2–5; commit `feat: transaction tile with an icon per type`.

### Task 6: Specimen, screenshots, docs

**Files:** `example/lib/main.dart`, `example/test/specimen_test.dart`, `e2e/specimen.spec.ts`, `README.md`, `docs/adr/0002-icons-and-elevation.md`, `docs/how-it-works.pt-BR.md`, `CLAUDE.md`, `docs/screenshots/*`.

- [ ] Specimen: header area with `BalanceCard` (sample balance R\$ 1.500,00, `trailing: SandboxLabel()`), `QuickActionBar` (Send Pix, Receive, Pix keys, Statement → snack bar "Pressed …"), "Today" section of `TransactionTile`s (one per kind + a pending Pix out), status chips row (Completed/success, Processing/warning, Failed/danger, Refunded/info, Expired/neutral), avatars row (three sizes, sample names incl. "Livraria Aurora (sample)"), `EmptyState` (icon `inbox`, "No transactions yet", "Money you send or receive with Pix shows up here.", action "Receive with Pix"), a "loading" balance card. Keep existing sections.
- [ ] Specimen tests: new sections render at 390/1440 without exception; quick action tap shows snack bar; `Receive with Pix` action tap shows snack bar.
- [ ] e2e: `walk` captures enough parts to cover the longer page (loop until two consecutive screenshots are identical or part 8); still both palettes; first test waits for `Send Pix` button.
- [ ] Docs: README widget table + icons section (`LucideIcons` re-export, `UrdumeIcon`, sizes) + Flutter 3.50.1; ADR 0002 (flutter_lucide 1.84.0 = Trama's Lucide release; font glyphs have Lucide's 2 px stroke and cannot take Trama's 1.75 — accepted; status icon map shared with Trama; elevation tokens: only the balance card and menus get shadows; Flutter 3.50.1 + `material_ui`); pt-BR guide section; `CLAUDE.md` "Visual richness" copied verbatim.
- [ ] Full suite: analyze + test (kit and example), `fvm flutter build web` in example, `cd e2e && npx playwright test`; inspect screenshots at 390 and 1440; copy the chosen ones into `docs/screenshots/`; commit.
