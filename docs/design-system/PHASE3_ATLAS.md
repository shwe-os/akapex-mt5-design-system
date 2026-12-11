# AKapex Phase 3 — Interactive Atlas Browser

Phase 3 turns the Atlas tab into a bounded POI browser with filters, row selection, chart focus, and a detail/lineage inspector.

## Filter state

`CAKapexAppState` already stores:

- `filterSymbol`
- `filterTimeframe` (`PERIOD_CURRENT` = all timeframes)
- `filterDirection` (`-1` = all directions)
- `filterStatus` (`-1` = all statuses)

Each setter marks:

```text
TABLE | POI_OVERLAY | INSPECTOR
```

only when the value actually changes. `ResetFilters()` restores the current symbol, all timeframes, all directions, and all statuses.

`CAKapexPoiRepository::CopyFilteredPois()` applies all four filters. The Atlas list and chart overlay use the same filtered set.

## Atlas browser

When Atlas is active:

- The tab label shows the filtered POI count (`ATLAS 20`).
- Up to four POI rows are shown.
- Each row shows timeframe, type, status, and `LIVE` / `DEMO`.
- The selected POI appears first and is prefixed with `>`.
- Row direction color is used for the bullet.
- Clicking a row key or value:
  1. Sets `selectedPoiId` in `CAKapexAppState`.
  2. Marks `POI_OVERLAY | TABLE | INSPECTOR`.
  3. Focuses the chart on the POI time.

## Filter controls

Three footer buttons are shown only in Atlas:

- `TF:` cycles All → M1 → M5 → M15 → M30 → H1 → H4 → D1 → W1 → MN1.
- `DIR:` cycles All → Bullish → Bearish → Neutral → Mixed.
- `STAT:` cycles All → Discovered → Touched → Mitigated → Invalidated → Expired → Archived → Active.

Keyboard helpers:

- `F` cycles timeframe filter
- `G` cycles direction filter
- `H` cycles status filter
- `R` resets filters

## Chart highlight and focus

- The selected POI uses a thicker outline (`width = 3`) and a `*` label suffix.
- The row value is prefixed with `>`.
- `FocusPoi()` uses `iBarShift()` and `ChartNavigate(CHART_CURRENT_POS, ...)` to bring the selected POI time into view; near-current POIs use `ChartNavigate(CHART_END, 0)`.
- Focus runs only on explicit row selection, not on initialization or timer updates.
- `ChartRedraw()` remains batched once per dirty update.

## Detail / lineage inspector

A separate inspector card appears below the compact panel when Atlas is active and a POI is selected. It shows:

- POI ID (card title)
- Symbol and timeframe
- Type
- Direction
- Status and `LIVE` / `DEMO`
- Price high / low and midpoint
- Parent lineage, for example `H4 > H1 > M15`, or `M15 (Root)`

The inspector uses the same theme, fonts, and object registry. It is hidden for Overview/Events and when no POI is selected.

## Layout constraints

- The main panel remains compact.
- The Atlas list is bounded to four rows.
- The inspector is a second card below the panel; on short charts it is clamped upward but may cover more chart area.
- The inspector width matches the main panel.
- Filters live in the footer to avoid adding another list row.

## Boundaries

- No `OrderSend`, `CTrade`, or position-management calls.
- Domain/data/engine layers are unchanged by the browser; the browser only reads state and repositories.
- Live detection, demo fallback, new-bar gating, hierarchy, and lifecycle behavior from Phase 2 are preserved.
