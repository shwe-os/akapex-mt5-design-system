# AKapex Phase 3.1 — Atlas Hardening

Phase 3.1 hardens the Atlas browser without changing the Phase 1/2 architecture or detector.

## Audit notes

- Prompt baseline was `27c1cdc`; the working tree was actually based on later UI refinements (`b4f6e00`, `d1c9ecc`, `f1c0a5e`).
- The repository continues to use `MQL5/Include/AKapex/`; no duplicate `APEX/` root was created.
- Phase 1/2 behavior is preserved: detector, new-bar gating, lifecycle, parent IDs, demo fallback, object registry, dirty-state rendering, and read-only boundaries.
- A pre-existing hidden chart object with the text `Label` is present on the live test chart. It is not APEX-owned and is preserved by ownership rules. Separately, empty APEX row labels used to render their default `Label` text; that ghosting is fixed in Phase 3.2, and the pagination controls are right-aligned.

## Filter state encapsulation

`CAKapexAppState` now keeps these fields private:

- `filterSymbol`
- `filterTimeframe`
- `filterDirection`
- `filterStatus`
- `atlasPage`

Public getters:

- `GetFilterSymbol()`
- `GetFilterTimeframe()`
- `GetFilterDirection()`
- `GetFilterStatus()`
- `GetAtlasPage()`

The existing setters mark `TABLE | POI_OVERLAY | INSPECTOR` only when the value changes. All filter setters reset `atlasPage` to `0`. `ResetFilters()` restores the current symbol, all timeframes, all directions, and all statuses.

## Selection consistency policy

- Filter changes reset the Atlas page to page 0.
- If the selected POI remains in the filtered set, it is preserved.
- If the selected POI is excluded by the active filters, selection is cleared deterministically in `UpdateTabData()`.
- On page changes, selection is preserved. The inspector can show a selected POI that is on another page.
- Empty filter results show the `No POIs / Adjust filters` empty state.

## Atlas pagination

- Page size: **3 POIs**.
- Row 4 of the Atlas content area is the pagination control row.
- Controls: `<<`, `1 / N`, `>>`.
- The page indicator and arrows are right-aligned to avoid the pre-existing external `Label` object on the test chart.
- The Atlas tab label still shows the total filtered count, e.g. `ATLAS 20`.
- Page clamp is applied whenever the filtered count changes.
- All repository POIs are reachable through pagination.
- Hotkeys `[` / `]` move pages while Atlas is active.
- Clicking anywhere in a visible row band selects that row, not only the small key text.
- On narrow charts the footer uses compact `T:ALL` / `D:ALL` / `S:ALL` labels.

## Chart focus

`FocusPoi()`:

- Converts the POI source time to the current chart timeframe using `iBarShift()`.
- Centers older POIs with `ChartNavigate(CHART_CURRENT_POS, ...)`.
- Uses `ChartNavigate(CHART_END, 0)` for near-current POIs.
- Does not change chart scale by default.
- Runs only on explicit Atlas row selection, never on background updates.

Optional price fit:

- `Y` applies `CHART_FIXED_MAX` / `CHART_FIXED_MIN` around the selected POI with a 35% buffer.
- `Y` enables `CHART_SCALEFIX`; without it MetaTrader keeps the automatic price scale.
- Both `ChartSetDouble` calls are validated before auto-scroll is disabled.
- `U` clears fixed limits, restores the saved chart scale and previous auto-scroll setting, and does **not** jump to the chart end. The time viewport is preserved.

## Chart visual hierarchy

Theme tokens added:

- `poiTouched`
- `poiMitigated`
- `poiInvalidated`

Renderer rules:

| State | Visual |
|---|---|
| HTF parent with children | dashed outline |
| Intermediate child | solid outline |
| Entry (child with no children) | solid outline, width 2, `E` label prefix |
| Active | direction color, width 2 |
| Touched | touched token, dash-dot outline |
| Mitigated | mitigated token, dotted outline |
| Invalidated / expired / archived | invalidated token, dotted outline |
| Selected | width 3, `*` label suffix |

Time/price coordinates are unchanged.

## Keyboard context

- `T` theme toggle, `1` / `2` / `3` tabs: global.
- `F` timeframe filter, `G` direction filter, `H` status filter: **Atlas only**.
- `R` reset filters: **Atlas only**.
- `[` / `]` page previous/next: **Atlas only**.
- `Y` price fit, `U` reset price focus: **Atlas only**.

## Data correctness

- Atlas rows show `LIVE` / `DEMO` source tags.
- Overview reports `Live detector`, `Demo repository`, `Mixed data`, or `No POIs`.
- Events remain labelled as sample events.
- If real market bars exist but the detector returns no candidates, the repository is cleared and `No POIs` is shown. Demo records are not silently substituted.
- Demo fallback is used only when real detection is disabled or required H4/H1/M15 history is unavailable.

## Performance

- Atlas renders at most 3 POI rows plus pagination controls.
- No UI rebuild on every tick.
- Dirty flags still gate update groups.
- One `ChartRedraw()` per dirty update pass.
- POI drawing uses the in-memory registry; no `ObjectFind` in the POI loop.
- Stale POI objects are removed when IDs disappear.
- Object count after Phase 3.1 initialization: **80** owned objects on the live test chart.

## Verification

- MetaEditor 5.0.0.6380: **0 errors, 0 warnings**.
- Live test: Atlas showed `ATLAS 20`, 3 rows per page, `1 / 7`, `<<` / `>>`, footer filters, and the detail inspector.
- Phase 3.2 acceptance: real mouse clicks for tabs, full rows, filters, and page controls; first / middle / last pages; `Y` / `U`; EA removal and re-attach; small chart.
- Pagination was exercised to page 3/7 and to the last page 7/7.
- Zero `OrderSend`, `CTrade`, or position-management calls.
- Full acceptance table and evidence: `docs/design-system/PHASE3_2_ACCEPTANCE.md`.

## Known limitations

- Other DPI scales (100/125/150/200%) were not exercised; 175% was verified.
- Automated mouse injection requires DPI-aware screen coordinates; real manual clicks are unaffected.
- The external hidden `Label` object is not APEX-owned and is intentionally preserved. Empty APEX labels now render a space, so they no longer add a second `Label` string.
- The inspector is a second card below the compact panel; on very short or narrow charts long values are truncated with `...`.
