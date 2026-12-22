# Penny – design

| Path | What it is |
|---|---|
| `penny-design.html` | Standalone page with every screen, light and dark (Sáng / Tối switch). Open it in a browser. Generated — do not edit by hand |
| `src/screens/*.dc.html` | One file per screen, the source of truth. `XxxDark.dc.html` only wraps `Xxx` with `dark = true` |
| `src/screens/canvas.json` | Board positions, titles and notes for the design canvas |
| `src/make.js` | Builds `penny-design.html` from the screens |

## Rebuild the page

```bash
node docs/design/src/make.js docs/design/src/screens docs/design/penny-design.html
```

Needs Node 18+ and nothing else. A new screen also needs a line in the `order` list at the top of `make.js` (file name → `NN · title`).

## Conventions

- Frames are 390 × 844; content stays inside the top 56 px and bottom 36 px padding.
- Colours come only from the theme variables in each screen's `themeVars()` (`--bg`, `--surface`, `--ink`, `--muted`, `--accent`, …); the orange primary is `#C2410C` light / `#F2884B` dark.
- Be Vietnam Pro, 4 sizes (44 / 20 / 15 / 12), 2 weights (400 / 600), tabular figures for amounts.
- Touch targets ≥ 44 px, text contrast ≥ 4.5 : 1 in both themes.
- **Bottom actions**: a screen's buttons are pinned to the bottom, under the scrolling body, never inside it (owner's rule) — in the app, `AppBottomActions`. Buttons sit 20 px apart, side by side or stacked, everywhere: screens, cards, sheets and dialogs (`AppSpacing.actionGap`). Quiet text links (delete, turn off) and per-item buttons inside a card stay where they are.
- **Add buttons**: a screen that adds something does it with a round plus floating at the bottom right (owner's rule), above the tab bar on a tab — `AppFloatingAdd`; never a bottom action. Home is the exception: adding stays one of its three quick tiles. A form's own submit, a sheet's button and an "add" chip inside a picker stay as they are.
- **Dividers**: a 0.5 px hairline in `line` across the card's whole width (`AppDivider`), only between rows or parts of one card, never after the last. Transaction lists have no dividers; their icons set the rows apart.
- **Button styles**: the main action is filled with the brand colour; a side action (cancel, replace, not this) is outlined in the brand colour on no fill; a delete is outlined red, no fill (owner's rule) — `AppButtonVariant.primary` / `.secondary` / `.danger`, one height for all. Under Liquid Glass the same three become glass: the filled one tinted, the outlined ones clear with their outline.
- **Bottom edge**: the bottom nav sits right on the safe area inset, no extra gap; every bottom actions block sits the safe area inset + 4 px above the screen bottom (owner's rule) — `AppSpacing.bottomEdge` inside a `SafeArea`; sheets end the same way. While the keyboard is open a screen's bottom actions stay behind it and the body takes the space; only a sheet's buttons rise, 16 px above it (`AppSpacing.keyboardGap`). The nav bar is 56 px tall with a 44 px scan button.
- **Amount colours**: money out is red (`expense`), money in green (`income`), a payment of a fixed bill yellow (`fixedBill`) (owner's rule). The sign (− / +) and the fixed bill icon carry the same meaning without colour.
- **Category colours**: only the category icon is coloured (orange, blue, pink, violet, amber, red, teal, green, neutral), picked by its icon key (`CategoryTones`); its circle stays neutral. Charts colour each category's slice, bar and swatch the same, so a category looks alike everywhere.
