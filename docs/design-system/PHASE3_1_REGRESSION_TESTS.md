# AKapex Phase 3.1 — Regression Checklist

Run on a test chart. Do not use a production chart.

## Filters

- [ ] `TF` filter: All → M1 → M5 → M15 → M30 → H1 → H4 → D1 → W1 → MN1; results match the selected timeframe.
- [ ] `DIR` filter: All → Bullish → Bearish → Neutral → Mixed; results match the selected direction.
- [ ] `STAT` filter: All → Discovered → Touched → Mitigated → Invalidated → Expired → Archived → Active; results match the selected status.
- [ ] `R` resets symbol/current, all timeframes, all directions, all statuses.
- [ ] Filter changes reset Atlas to page 0.
- [ ] Filter buttons remain readable in the footer.

## Selection

- [ ] Selected POI remains selected while it is still in the filtered set.
- [ ] Selected POI is cleared when filters exclude it.
- [ ] Selected row uses the accent bullet and `>` prefix when visible.
- [ ] Inspector hides when selection is cleared.
- [ ] Page changes preserve selection.

## Pagination

- [ ] Atlas shows three POI rows per page.
- [ ] `<<` / `>>` move one page.
- [ ] Page indicator shows `current / total`, e.g. `1 / 7`.
- [ ] `[` / `]` move pages while Atlas is active.
- [ ] First page disables previous visually; last page disables next visually.
- [ ] All POIs are reachable across pages.
- [ ] Empty filter result shows `No POIs / Adjust filters` and `0 / 0`.

## Chart focus

- [ ] Selecting an Atlas row navigates the chart toward the POI time.
- [ ] Old POIs are centered; current POIs return to the chart end.
- [ ] User chart scale is unchanged by normal focus.
- [ ] `Y` fits the selected POI price zone.
- [ ] `U` exits price focus, restores the saved scale/auto-scroll, and does not jump to the chart end.
- [ ] Focus does not run during background scans or timer updates.

## Visual hierarchy

- [ ] HTF parent zones render dashed.
- [ ] Intermediate child zones render solid.
- [ ] Entry zones use width 2 and the `E` label prefix.
- [ ] Selected POI uses width 3 and `*`.
- [ ] Touched zones use the touched token / dash-dot treatment.
- [ ] Mitigated zones use muted dotted treatment.
- [ ] Invalidated zones use subdued dotted treatment.
- [ ] Candle price action remains visible.

## Inspector

- [ ] Inspector shows POI ID.
- [ ] Inspector shows symbol and timeframe.
- [ ] Inspector shows type.
- [ ] Inspector shows direction.
- [ ] Inspector shows status and `LIVE` / `DEMO`.
- [ ] Inspector shows high / low.
- [ ] Inspector shows midpoint.
- [ ] Inspector shows lineage, e.g. `H4 > H1 > M15` or `(Root)`.
- [ ] Inspector remains inside its card at 1024/1280/1440/1920 widths.

## Data correctness

- [ ] Live POIs show `LIVE`; demo POIs show `DEMO`.
- [ ] Overview Source matches the data source.
- [ ] Events are labelled sample events.
- [ ] Real detector empty result does not silently become demo data.
- [ ] Demo fallback is used only with detection disabled or insufficient history.

## Lifecycle / engine

- [ ] New bar triggers detection; ticks between bar opens do not rebuild UI.
- [ ] Timer evaluates lifecycle without a full scan.
- [ ] Parent links remain stable.
- [ ] Stale POI objects are removed when IDs disappear.

## Chart lifecycle

- [ ] Chart resize keeps layout stable.
- [ ] Timeframe switch keeps Atlas usable and page reset behavior sensible.
- [ ] Symbol switch resets context/page appropriately.
- [ ] Removing the EA removes only APEX-owned objects.
- [ ] A manually drawn chart object survives EA removal.
- [ ] A pre-existing external hidden `Label` object is preserved.

## Performance / safety

- [ ] No UI rebuild on every tick.
- [ ] One `ChartRedraw()` per dirty update pass.
- [ ] Object count remains stable during idle periods.
- [ ] No broad chart deletion.
- [ ] Zero `OrderSend`, `CTrade`, or position-management calls.

## Phase 3.1 observed results

- Compile: MetaEditor 5.0.0.6380, 0 errors, 0 warnings.
- Atlas: `ATLAS 20`, page `1 / 7`, three rows, filters, inspector.
- Owned object count at init: 80.
- Pagination was exercised to page `3 / 7` through the MT5 focus path.
- Phase 3.2 closed the real-mouse checks: tabs, full rows, filters, and page controls were clicked at 175% DPI.
- First / middle / last pages, `Y` / `U`, EA removal and re-attach, and a narrow chart were verified.
- Acceptance results and evidence: `docs/design-system/PHASE3_2_ACCEPTANCE.md`.
- The external hidden `Label` object is not APEX-owned. Empty APEX labels now render a space, so the pagination row no longer shows a ghost `Label`.
