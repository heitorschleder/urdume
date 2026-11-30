# 0001 — Name, scope and palettes

- Status: accepted
- Date: 2026-11-29

## Context

The Vintém wallet (P6, `vintem/apps/mobile`) is the only Flutter app in the portfolio. Its
`theme.dart` and `widgets/` hold a small design system: tokens mirrored from the merchant dashboard,
a flat Material 3 theme, and the panels, notices, Sandbox label and amount rows every screen uses.
Trama (S3) already extracted the same visual language for React, with a Vintém and a Balaio palette.

## Decision

- Name: **Urdume** ("warp" in Portuguese). Trama is the weft; the warp is the other set of threads
  on the same loom. Package `urdume`, `publish_to: none` until the owner decides to publish.
- Scope: what the wallet already uses, minus its domain models. `StatementRow` and
  `ProcessingTransferRow` take wallet types, so the kit ships the row they share (`AmountRow`) and
  the wallet keeps the mapping. The Sandbox label stops being hard-wired into the app bar; apps pass
  it as `ScreenAppBar.badge`. Nothing speculative (no date picker, no bottom sheet).
- Colours live in `UrdumePalette`, a `ThemeExtension`, so an app chooses a palette once in
  `buildUrdumeTheme(palette)` and widgets read it with `UrdumePalette.of(context)`. Structure tokens
  (type, space, shape) are plain constants on `UrdumeTokens` and are not themable: both products share
  them, as in Trama.
- Palette values are Trama's, colour for colour, so a Vintém screen looks the same on the web and on
  the phone. That includes Trama's darker `borderStrong` (Vintém `#858E8E`, Balaio `#948C81`), which
  brings input outlines to 3:1 against white (WCAG 1.4.11; see Trama ADR 0002).
- A theme built without Urdume still works: `UrdumePalette.of` falls back to the Vintém palette
  instead of throwing.

## Consequences

- When the wallet adopts the kit its input borders get darker (about 1.9:1 → 3.6:1).
- Changing a palette value means changing it in Trama too. A test in each repo checks contrast;
  nothing checks that the two repos agree. That is acceptable for two palettes of 22 colours.
