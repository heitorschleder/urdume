# S4 — Flutter UI kit (Urdume) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extract the tokens, theme and widgets of the Vintém wallet app (P6, `vintem/apps/mobile`) into a Flutter package, `urdume`, in a new private repo `urdume`, with a Vintém and a Balaio palette.

**Architecture:** One Flutter package. Structure tokens (type, space, shape) are `static const` on `UrdumeTokens`; colours live in a `UrdumePalette` `ThemeExtension`, so an app picks a palette once in `buildUrdumeTheme(palette)` and widgets read it with `UrdumePalette.of(context)`. Widgets are copied from P6 with app-specific bits (statement models, fixed Sandbox wording) turned into parameters. An `example/` app renders every widget in both palettes; its web build gives the 390/1440 px screenshots.

**Tech Stack:** Flutter 3.35.7 (fvm, `.fvmrc`), Dart 3.9, `intl` (only runtime dependency), `flutter_test`, `flutter_lints`. Playwright (Node) only for screenshots of the example's web build; not in CI.

**Spec:** `docs/superpowers/specs/2026-11-29-portfolio-roadmap-design.md` (Satellites: "UI kit Flutter"); backlog item S4. Sibling: S3 Trama (`trama/docs/adr/0002-name-and-themes.md`) for palette values and the WCAG border fix.

## Source of truth (what is being extracted)

`vintem/apps/mobile/lib/` on `main`: `theme.dart` (Tokens + `buildTheme`), `widgets/layout.dart`
(`contentPadding`, `ScreenAppBar`, `Panel`, `SectionLabel`, `DetailRow`, `BusyLabel`), `widgets/notice.dart`,
`widgets/sandbox_label.dart`, `widgets/statement_list.dart` (`_MovementRow` only, the rest depends on wallet
models), `money.dart` + `test/money_test.dart`. It is the only Flutter app in the portfolio, so "what both apps use"
(S3's rule) becomes "what P6 uses, minus wallet models". Keep its visual language: 4px radius, 40px controls,
4px spacing scale, 12–20px type, one accent, status colour always with words.

## Global Constraints

- Public text in English. No reference-company brand names, logos or visuals.
- `docs/DESIGN-RULES.md` binds (ships as `CLAUDE.md` from `repo-template`); §10 self-review before the PR.
- Not published: `pubspec.yaml` keeps `publish_to: none`; README states the change needed to publish.
- Money is integer minor units (centavos); no `double` anywhere in money code.
- Palettes use Trama's values, including the darker `borderStrong` (Vintém `#858E8E`, Balaio `#948C81`) from Trama ADR 0002.
- Every commit ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Palette contrast: every text/background pair in both palettes meets WCAG AA 4.5:1; focus and `borderStrong` vs surface ≥ 3:1. Pinned by Task 1 contrast test.
2. Widget used under a plain `ThemeData` (app forgot `buildUrdumeTheme`) → `UrdumePalette.of` falls back to `UrdumePalette.vintem` instead of a null crash. Pinned by Task 1 test.
3. Colour is never the only signal: `AmountRow` semantics say "money in"/"money out"/"processing" and the visible amount carries `+`/`−`. Pinned by Task 3 test.
4. Long text at 390 px (long title, long counterparty, long DetailRow value) → ellipsis or wrap, no overflow error. Pinned by Task 3 and Task 4 tests.
5. Amount field: typing more than 9 digits, pasting `R$ 1.234,56`, deleting to empty → capped / parsed as `123456` / empty text. Pinned by Task 2 tests (copied from P6).

---

### Task 1: Repo, tokens, palettes, theme

**Files:**
- Create repo: `gh repo create heitorschleder/urdume --private --template heitorschleder/repo-template --clone` (from `~/projects/portfolio`), branch `s4-flutter-ui-kit`.
- Create: `pubspec.yaml`, `analysis_options.yaml` (P6's), `.fvmrc`, `.github/workflows/ci.yml`, `lib/urdume.dart` (barrel), `lib/src/tokens.dart`, `lib/src/palette.dart`, `lib/src/theme.dart`
- Test: `test/palette_test.dart`, `test/theme_test.dart`
- Create: `docs/adr/0001-name-scope-palettes.md`

**Interfaces:**
- Produces: `abstract final class UrdumeTokens` with P6's non-colour constants (`textXs..textXl`, `space1..space8`, `radius`, `borderRadius`, `controlHeight`, `contentMax`, `dialogMax`, `tabular`).
- `class UrdumePalette extends ThemeExtension<UrdumePalette>` with fields `bg, surface, surfaceMuted, border, borderStrong, text, textMuted, textInverse, accent, accentHover, accentSubtle, focus, successBg, successFg, warningBg, warningFg, dangerBg, dangerFg, infoBg, infoFg, neutralBg, neutralFg` (all `Color`), `static const vintem`, `static const balaio`, `static UrdumePalette of(BuildContext)` (falls back to `vintem`), `copyWith`, `lerp` (per field `Color.lerp`).
- `ThemeData buildUrdumeTheme([UrdumePalette palette = UrdumePalette.vintem])` — P6's `buildTheme` with `Tokens.<colour>` → `palette.<colour>`, and `extensions: [palette]`.

- [ ] Step 1: `test/palette_test.dart`: `contrast(Color a, Color b)` (WCAG relative luminance); for each of `vintem`, `balaio` assert ≥ 4.5 for text/bg, text/surface, textMuted/surface, textMuted/bg, textInverse/accent, textInverse/accentHover, accent/surface, each status fg/bg, dangerFg/surface, warningFg/warningBg; ≥ 3 for focus/surface and borderStrong/surface. `lerp(balaio, 0)` equals vintem's fields, `lerp(balaio, 1)` balaio's. `test/theme_test.dart`: `buildUrdumeTheme(UrdumePalette.balaio).extension<UrdumePalette>() == balaio`, `colorScheme.primary == balaio.accent`; a widget under `ThemeData()` gets `UrdumePalette.of(context) == vintem`.
- [ ] Step 2: `fvm flutter test` → FAIL (missing files).
- [ ] Step 3: implement. Vintém = P6 values with `borderStrong 0xFF858E8E`; Balaio = Trama `balaio.css`.
- [ ] Step 4: `fvm flutter analyze && fvm flutter test` → PASS. CI: subosito/flutter-action 3.35.7 → `flutter pub get`, `analyze`, `test`, then same in `example/` and `flutter build web` there (added in Task 4). Commit.

### Task 2: Money

**Files:** `lib/src/money.dart`, `test/money_test.dart` (copied from P6, imports changed)

**Interfaces:** `String formatBrl(int minor)`, `String formatAmount(int minor)`, `int parseAmount(String text)`, `class AmountInputFormatter extends TextInputFormatter` (`maxDigits = 9`) — verbatim from P6.

- [ ] Step 1: copy test; add cases: 10 digits typed → `9.999.999,99` capped at 9 digits; `parseAmount('R\$ 1.234,56') == 123456`; deleting all → `''`.
- [ ] Step 2: run → FAIL. Step 3: copy implementation. Step 4: PASS; commit.

### Task 3: Display widgets

**Files:** `lib/src/widgets/{notice,sandbox_label,panel,section_label,detail_row,busy_label,amount_row}.dart`, tests `test/widgets/*_test.dart`, helper `test/helpers.dart` (`pumpKit(tester, Widget, {palette, Size size = phone})` wraps in `MaterialApp(theme: buildUrdumeTheme(palette), home: Scaffold(body: ListView(children:[w])))`).

**Interfaces:**
- `enum NoticeTone { error, success, info }`; `Notice(String message, {NoticeTone tone = error})` → `Semantics(liveRegion: true)`.
- `SandboxLabel({String description = 'Sandbox environment: no real money moves'})` → visible "Sandbox", `Tooltip(message: description)`, and `Semantics(label: 'Sandbox. $description')`.
- `Panel({required Widget child, EdgeInsetsGeometry padding = all(space4)})`, `SectionLabel(String)` (`header: true`), `DetailRow(String label, {required List<Widget> children, double labelWidth = 96})`, `BusyLabel(String)`.
- `enum AmountDirection { incoming, outgoing, pending }`; `AmountRow({required String title, String? subtitle, required int amountMinor, required AmountDirection direction, String? trailingCaption})` — P6's `_MovementRow`: sign `+` incoming, `−` otherwise; colour successFg / text / textMuted; semantics `[title, subtitle?, 'money in'|'money out'|'processing', formatBrl(amountMinor), trailingCaption?].join(', ')`. Pending shows the subtitle as given (callers pass "Processing").
- All colours from `UrdumePalette.of(context)`.

- [ ] Step 1: tests: Notice error → bg/fg from palette dangerBg/dangerFg and `liveRegion` true; under balaio palette success Notice uses balaio.successFg. SandboxLabel → `find.text('Sandbox')`, `find.bySemanticsLabel(RegExp('no real money'))`, custom description passed through. SectionLabel has header semantics. AmountRow incoming 150000 → text `+ R\$ 1.500,00`, semantics contains `money in`; outgoing → `− R\$ 1.500,00`, `money out`; pending → colour `textMuted`, semantics `processing`; 200-char title and subtitle at 390 px → `tester.takeException()` is null. DetailRow with 300-char value at 390 px → no exception.
- [ ] Step 2: run → FAIL. Step 3: implement. Step 4: PASS; commit.

### Task 4: Layout widgets and the example app

**Files:** `lib/src/widgets/screen_app_bar.dart` (`contentPadding`, `ScreenAppBar`), test `test/widgets/screen_app_bar_test.dart`; `example/` (Flutter app, `pubspec.yaml` with `urdume: {path: ..}`, `lib/main.dart`, `test/example_test.dart`, `web/`); `e2e/` (package.json, `screenshots.spec.ts`, playwright config serving `example/build/web`); README.md, `docs/how-it-works.pt-BR.md`.

**Interfaces:**
- `EdgeInsets contentPadding(BuildContext, {double maxWidth = UrdumeTokens.contentMax})` (P6).
- `ScreenAppBar({required Widget title, Widget? trailing, Widget? badge, bool automaticallyImplyLeading = true})` — P6's, but the Sandbox label becomes the optional `badge` (apps pass `const SandboxLabel()`).
- Example: one screen "Urdume specimen" with a `SegmentedButton` (Vintém | Balaio) that swaps the theme; sections: buttons (filled, outlined, text, disabled, busy), text field with `AmountInputFormatter` + error state, notices (3 tones), panel with DetailRows, AmountRows (in/out/pending) under a SectionLabel, dialog opener. Sample text labelled as sample (DESIGN-RULES "Seed data").

- [ ] Step 1: tests: ScreenAppBar at 1440 px → title's left edge equals `(1440 - contentMax)/2` ±1 (bar aligned with content column); `badge` null → no "Sandbox" text; `contentPadding` at 390 → 16 side, at 1440 → 440. Example test: at 390 and 1440 pumps without exception; tapping "Balaio" → `Theme.of(...).colorScheme.primary == UrdumePalette.balaio.accent`; typing `12345` in amount field → `123,45`.
- [ ] Step 2: run → FAIL. Step 3: implement; barrel exports everything. Step 4: `fvm flutter analyze` + tests in root and example PASS; `cd example && fvm flutter build web` ok. Screenshots via `e2e` (390, 1440 × both palettes) into `docs/screenshots/`, inspect each. README: what it is, install (git/path dependency), usage snippet, palettes, publish note, "Built with AI under the direction and review of Heitor Schleder". Commit.
