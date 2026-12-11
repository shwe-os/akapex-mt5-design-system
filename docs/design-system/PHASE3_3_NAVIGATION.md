# AKapex — Navigation Home & Single-Workspace UI

This change replaces the persistent OVERVIEW / ATLAS / EVENTS tabs with a two-level navigation model:

1. **Home** — AKAPEX title and a 2x2 workspace grid.
2. **Workspace** — Back button, title, summary, and content.

No detector, repository, lifecycle, or trading code changed.

## Home

- Product title: **AKAPEX**.
- Subtitle: **Select a workspace**.
- 2-column grid, titles only:
  - Overview | Atlas
  - Events | Settings
- Each cell is a full half-width card with an accent bar and `>` indicator.
- No horizontal tabs.
- No footer theme button.

## Workspaces

Every workspace has:

- `< Back` at the top-left.
- Workspace title.
- A short summary: POI count/source, sample event count, or settings note.
- Workspace content.

`Settings` contains:

- Theme (DARK / LIGHT).
- Panel: Compact.
- Scale: DPI auto.
- Home: 2-column.

The theme toggle lives in Settings. `T` remains a keyboard shortcut.

## Atlas — one card, no pagination

Atlas is now a single card:

```text
Back | Atlas | 20 POIs
──────────────────────
H4 ORDER BLOCK · ACTIVE · LIVE
H4 ORDER BLOCK · MITIGATED · LIVE
...
POI #... | Details
Symbol   XAUUSDm · H4
Type     ORDER BLOCK
Dir      BEARISH · ACTIVE · LIVE
Price    ...
Mid      ...
Lineage  H4 (Root)
──────────────────────
TF:ALL  DIR:ALL  STAT:ALL
```

- Pagination controls and page state are removed from the UI.
- POIs and the selected-POI details share one scrollable content area.
- The filter footer remains fixed at the bottom of the card.
- The card can grow up to the chart height cap; longer lists scroll inside.

## Height and scrolling

- The panel is content-driven but never exceeds the chart.
- Tall charts allow up to 10 visible rows; short charts reduce the visible rows first, then reduce the metric scale.
- The panel is capped at roughly 75% of chart height.
- Mouse wheel over the panel scrolls the content.
- Clicking the thin scrollbar track jumps to that position.
- Chart mouse-wheel scrolling is disabled while the EA is attached and restored on removal, so wheel input does not move the price chart behind the card.
- A thin scrollbar indicates the position when the list is longer than the viewport.
- The filter footer and header stay fixed while content scrolls.
- Home has no scroll; Overview and Settings fit; Events and Atlas scroll when needed.

## Performance

- Fixed object pool: at most 10 row slots, created once.
- Scroll only re-renders the visible slice; no object create/delete per wheel event.
- Filtered POIs and events are cached on data-dirty passes.
- Scrolling uses a separate `AKAPEX_DIRTY_SCROLL` flag.
- One `ChartRedraw()` per dirty pass.
- No timers added; mouse-wheel events are event-driven.
- No repository query on scroll.
- POI rendering still uses the registry; no `ObjectFind` loop.

## State

Navigation is separate from domain state.

- `homeView` controls Home vs workspace.
- `activeTab` identifies the workspace.
- Filters, selected POI, and per-view scroll positions are preserved when navigating away and back.
- Back/Home does not call `ResetFilters()`, `SetAtlasPage()`, or clear the selected POI.
- If data changes and the selected POI is no longer valid, the existing `UpdateTabData()` policy clears it.

## Keyboard

| Key | Action |
|---|---|
| `1` | Overview |
| `2` | Atlas |
| `3` | Events |
| `4` | Settings |
| `Esc` / `Backspace` | Home |
| `T` | Theme |
| `F/G/H/R` | Atlas filters |
| `Y/U` | Atlas price focus |

`[` / `]` page navigation was removed with pagination.

## Chart safety

- The EA disables MT5's One Click Trading panel while attached and restores the previous setting on removal. This prevents the built-in trade panel from overlapping the AKAPEX card.
- Chart mouse-wheel scrolling is saved, disabled while attached, and restored on removal.
- Mouse-wheel event subscription is saved and restored on removal.
- Object ownership is unchanged: only registered APEX names are deleted.

## Verification

- MetaEditor 5.0.0.6380: **0 errors, 0 warnings**.
- Home 2x2 grid renders with titles only.
- Atlas is one card, no pagination, 10 visible rows, fixed filters.
- Wheel scrolling reaches the inline POI details.
- Settings opens with Back and no footer theme button.
- Object count at init after the redesign: **89**.
- No `OrderSend`, `CTrade`, or position-management calls.

## Known limitations

- Settings theme row uses the chart-click row hit-test; the automated environment can produce duplicate mouse events. `T` is the deterministic alternative.
- DPI scales other than 175% were not exercised.
- Long POI lists and details are scroll-only; there is no page jump or search.
- The card can cover more chart area while Atlas is active, by design.

## Evidence

```text
docs/design-system/evidence/navigation/
```

- `01-home-2x2.png`
- `02-atlas-single-card.png`
- `03-atlas-scroll-bottom.png`
- `04-settings.png`
- `05-events.png`
- `06-back-home.png`
- `compile.log` / `compile-terminal.log`
