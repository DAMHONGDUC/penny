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
