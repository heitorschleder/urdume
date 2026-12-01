# 0002 — Icons, wallet widgets and Flutter 3.50

- Status: accepted
- Date: 2026-11-30

## Context

The owner asked for richer interfaces with icons (DESIGN-RULES "Visual richness"). The Vintém
wallet redesign (U5) needs a balance card, quick actions, statement lines with an icon per type,
status chips, avatars and empty states. Trama (React) got the same vocabulary in its 0.2.0
(`Icon`, `StatusBadge` with icons, `Avatar`, `EmptyState`, elevation tokens), with Lucide icons.

The wallet moved to Flutter 3.50.1 in P7. In 3.50, Material and Cupertino ship as the
`material_ui` and `cupertino_ui` packages; `package:flutter/material.dart` is deprecated and no
longer exports `CupertinoPageTransitionsBuilder`, which `buildUrdumeTheme` uses.

## Decision

- **Flutter 3.50.1** (`.fvmrc`, CI), Dart `^3.14.0`, imports from `material_ui` and
  `cupertino_ui`. The wallet passes its `ThemeData` straight from `buildUrdumeTheme`.
- **Icons: `flutter_lucide` 1.84.0, pinned exactly.** It is built from Lucide 1.84.0, the same
  release Trama pins as `lucide-react`, so a status, a payment method or a nav item has the same
  glyph on the web and on the phone. `lib/urdume.dart` re-exports `LucideIcons`, so apps do not add
  their own icon dependency.
- `UrdumeIcon` fixes the size scale (14/16/20/24 px, as Trama) and accessibility: without a label
  it is hidden from screen readers (a text label sits next to it); with one it is an image with
  that name.
- Status icons are the same map as Trama's `StatusBadge`: success `circle-check`, warning
  `triangle-exclamation-point` (Lucide 1.x name of `triangle-alert`), danger `circle-x`, info
  `info`, neutral `circle-dashed`.
- `initials()` follows Trama's rule (words that start with a letter or digit; first and last).
- **Elevation tokens** `shadow1` / `shadow2` (neutral black, low alpha, not themed). Only the
  balance card uses `shadow1`; `shadow2` is for menus and sheets. Panels stay flat with a border.
- `TransactionTile` is an `AmountRow` with a leading icon and the kind read first by screen
  readers ("Pix sent, …"). Money in (Pix received, refund) gets the success pair; money out the
  neutral pair. The sign and the words carry the direction; colour reinforces it. Entries that are
  none of these (an opening deposit, a fee) use `TransactionKind.other` ("Account entry") and pass
  their direction as `incoming`, because the wallet API reports them as `OTHER` with a direction.
- `QuickAction` gets its tap and focus semantics from its `InkWell` (screen readers can activate
  it) and draws a 2 px focus-colour outline on its tile when focused from the keyboard.

## Consequences

- Lucide is an icon font in Flutter, so the stroke is Lucide's 2 px and cannot be set to Trama's
  1.75. At 16–20 px the difference is hard to see; accepted.
- Apps on Flutter older than 3.50 cannot use this version of the kit.
- The wallet keeps mapping its own models (`StatementLine.kind`) to `TransactionKind`; the kit does
  not know the API.
