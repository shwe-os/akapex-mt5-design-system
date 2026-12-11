# AKapex Phase 3.2 — Final Acceptance

> Historical note: Atlas pagination described here was replaced by the single-card scroll layout in `PHASE3_3_NAVIGATION.md`. The Phase 3.2 results remain as the acceptance record for the version tested.

Phase 3.2 is the acceptance gate for the Phase 3 Atlas design system. No new product features were added beyond defects found while running the manual tests.

## Environment

| Item | Value |
|---|---|
| Terminal | MetaTrader 5 build 6380 |
| Compiler | MetaEditor 5.0.0.6380 |
| Symbol / timeframe | XAUUSDm / M30 |
| Data mode | Demo account, live detector |
| Display | 2560 x 1600, Windows scaling 175% (168 DPI) |
| Test chart width | 2181 px (maximized); 740 px (1280 x 800 window) |

## Results

| # | Test | Result | Evidence |
|---|---|---|---|
| 1 | Real mouse interaction: Atlas tab, row background, filter button, page buttons | PASS | `02-atlas-final.png`, `03-atlas-row-selected.png`, `04-filter-m1-page-reset.png` |
| 2 | Pagination first page | PASS | `07-page-first-1of7.png` |
| 3 | Pagination middle page | PASS | `06-page-middle-4of7.png` |
| 4 | Pagination last page | PASS | `05-page-last-7of7.png` |
| 5 | Filter change resets page to 1 | PASS | `04-filter-m1-page-reset.png` (`ATLAS 4`, `1 / 2`, `TF:M1`) |
| 6 | Selection cleared when filtered out | PASS | `04-filter-m1-page-reset.png` (H4 selection and inspector gone after `TF:M1`) |
| 7 | Selection preserved while still visible / across page changes | NOT RUN | implementation retains `selectedPoiId`; not separately captured in this run |
| 8 | Price focus `Y` fits the selected POI price zone | PASS | `08-price-fit-Y.png` (axis narrowed to the POI zone) |
| 9 | Price reset `U` restores scale, auto-scroll, and scale mode without jumping | PASS | `09-price-reset-U.png` (full price range restored, same focused time window) |
| 10 | Chart focus preserves horizontal scale | PASS | `CHART_SCALE` 4 before and after focus; no scale change |
| 11 | Restart cleanup / no stale APEX objects | PASS | `10-ea-removed.png`, `11-ea-reattached.png`; init reports 80 objects after every restart |
| 12 | APEX-owned objects removed on EA removal | PASS | `10-ea-removed.png` (panel, POIs, inspector all gone) |
| 13 | Non-APEX chart state preserved | PASS | `10-ea-removed.png` (chart remains; no broad object deletion); registry deletes only registered APEX names |
| 14 | User-drawn object survival across EA removal | NOT RUN | no new user object was drawn in this run; registry-only deletion was code-reviewed |
| 15 | Small chart layout | PASS | `12-small-chart-atlas.png`, `13-small-chart-inspector.png` |
| 16 | Compact footer filters on narrow chart | PASS | `12-small-chart-atlas.png` (`T:ALL`, `D:ALL`, `S:ALL`) |
| 17 | LIVE / DEMO source correctness | PASS | `01-overview-final.png`, `02-atlas-final.png` (`LIVE`, `Source: Live detector`) |
| 18 | Visual hierarchy: dashed parent, solid child, entry `E`, selected `*`, status styling | PASS | `02-atlas-final.png`, `08-price-fit-Y.png` |
| 19 | Atlas-only shortcuts `F/G/H/R`, `[`/`]`, `Y`/`U` | PASS | exercised during the run; `2` switches tabs, `R` resets filters, `[`/`]` page only in Atlas |
| 20 | Final compile | PASS | `compile.log`, `compile-terminal.log` — 0 errors, 0 warnings |
| 21 | Other DPI scales (100/125/150/200%) | NOT RUN | only 175% was available in this environment |
| 22 | Separate 1024/1440/1920 width passes | NOT RUN | 740 px (small) and 2181 px (maximized) were tested |

## Defects found and fixed during acceptance

1. **Ghost `Label` text in the pagination row.**
   Empty `OBJ_LABEL` text was rendered as the default label text, so `row_key_3` and `row_value_3` produced overlapping `Label` strings. `SetLabel()` now writes a single space for empty text.

2. **Key/value column overlap in Overview.**
   `Selected` overflowed into `None` because the key width was calculated from the point size instead of actual font pixels. Key width and `FitKey()` now use the DPI-scaled font height.

3. **Atlas row background clicks fell through to the panel.**
   Only the small key label was reliably clickable. A chart-click row hit-test now maps clicks in the three visible row bands to the row POI, so the full row selects and focuses.

4. **`Y` set fixed limits but the price scale did not change.**
   `CHART_FIXED_MAX/MIN` are ignored unless `CHART_SCALEFIX` is enabled. `Y` now enables fixed scale; `U` clears it, restores the previous fixed-scale state, auto-scroll, and chart scale.

5. **Footer filters clipped on narrow charts.**
   `TF:ALL`, `DIR:ALL`, `STAT:ALL` were clipped to `F:ALL`, `IR:ALL`, `AT:ALL`. Narrow layouts now use `T:ALL`, `D:ALL`, `S:ALL` and the small font.

## Known limitations

- DPI matrix beyond 175% has not been run.
- Selection preservation while still filtered, and selection across page changes, were code-reviewed but not separately captured as screenshots.
- A new user-drawn object was not created during this run; ownership is enforced by the registry and non-APEX chart state remained after removal.
- The inspector is intentionally bounded; at very narrow widths long values end with `...`.
- Label lanes can still stack when many POIs share the same time and price band.
- Automated mouse injection depends on the active Windows DPI mapping; manual clicks behave normally.
- Changes remain uncommitted and unpushed.

## Evidence archive

All images and compile logs are in:

```text
docs/design-system/evidence/phase31/
```
