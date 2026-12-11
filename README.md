# AKapex MT5 Native Design System

A self-contained, native MQL5 design-system starter for MetaTrader 5.

**This demo does not trade.** It contains no `CTrade`, `OrderSend`, position modification, or execution code. The sample POIs are illustrative only and are not detected market structures.

## What is included

- Native MT5 chart-object UI (no browser, web server, DLL, or external GUI library).
- Dark and light themes, with the theme toggle in Settings.
- Compact fixed-density layout with small typography.
- Basic DPI-aware layout calculation.
- AKapex-owned chart-object registry and selective cleanup.
- Home grid with Overview, Atlas, Events, and Settings workspaces.
- Demonstration time/price overlays for all nine standard timeframes (M1, M5, M15, M30, H1, H4, D1, W1, MN1).
- Phase 1 architecture: domain models, in-memory repositories, app state with dirty flags, and a controller.
- Phase 2 engine: bounded bar-driven POI detection, H4 → H1 → M15 hierarchy, lifecycle status evaluation, and label lane allocation.
- Phase 3 Atlas browser: timeframe/direction/status filters, row selection, chart focus, and a detail/lineage inspector.
- Phase 3.1 hardening: filter-state encapsulation, selection consistency, chart price fit, and semantic parent/child/status styling.
- Phase 3.3 navigation: two-level Home/workspace model, 2x2 launcher grid, Back navigation, Settings workspace, single-card Atlas, and internal scrolling.
- Model-driven panel rows and chart overlays; live detection is used when market bars are available, with an explicit demo fallback.
- Chart-resize handling through `CHARTEVENT_CHART_CHANGE`.
- Dirty-driven updates; `OnTick()` does not rebuild the UI.

## Install

1. In MT5, open **File → Open Data Folder**.
2. Copy this package's `MQL5/Include/AKapex` directory into the terminal's `MQL5/Include/` directory.
3. Copy `MQL5/Experts/AKapex.mq5` into the terminal's matching `MQL5/Experts/` directory.
4. Open MetaEditor from MT5.
5. Open `AKapex.mq5` and compile it.
6. In MT5 Navigator, right-click **Expert Advisors → Refresh**.
7. Attach **AKapex** to a chart.
8. Enable Algo Trading only if required by your terminal policy; this demo itself does not place trades.

The include tree must end up like this:

```text
<MT5 Data Folder>/MQL5/
├── Experts/AKapex.mq5
└── Include/AKapex/
    ├── App/
    ├── Data/
    ├── Domain/
    └── DesignSystem/
```

## Use

- **HOME**: AKAPEX title and a 2x2 workspace grid: Overview, Atlas, Events, Settings.
- **OVERVIEW**: model-driven POI map summary; Source reports `Live detector`, `Demo repository`, `Mixed data`, or `No POIs`.
- **ATLAS**: single-card POI browser with timeframe/direction/status filters, selected-row emphasis, chart focus, inline details, and internal scrolling. No pagination.
- **EVENTS**: demo events linked to sample POI IDs.
- **SETTINGS**: theme and panel information; the theme toggle lives here.
- **InpEnableRealDetection**: `true` runs the real detector; `false` forces demo data.
- Atlas filters: `TF`, `DIR`, and `STAT` footer buttons; hotkeys `F` / `G` / `H`, reset with `R`.
- Atlas focus: select a row to centre its time; `Y` fits the price zone, `U` exits price focus.
- Navigation: `1` Overview, `2` Atlas, `3` Events, `4` Settings; `Esc` or `Backspace` returns Home.
- The panel is always compact; there is no density control or duplicate platform information.

The chart overlays are detected POI zones when market bars are available, with demo POI zones as an explicit fallback. They are analysis examples and not trading recommendations.

## Architecture

Phase 1 separates the application into four layers:

- `Domain/`: pure `AKapexPoi` and `AKapexEvent` models plus enums. No UI or trading dependencies.
- `Data/`: in-memory `CAKapexPoiRepository` and `CAKapexEventRepository`, including explicit demo providers.
- `Engine/`: `CAKapexPoiDetector` (bar-driven order block/FVG/swing detection) and `CAKapexPoiLifecycle` (active/touched/mitigated/invalidated).
- `App/`: `CAKapexAppState` (navigation view, selection, filters, theme, dirty flags) and `CAKapexController` (state, repositories, engine, event routing, new-bar gating).
- `DesignSystem/`: reusable presentation only.
  - `Core/AKapex_ObjectRegistry.mqh`: tracks only objects created by this EA instance.
  - `Theme/AKapex_Theme.mqh`: semantic colors.
  - `Layout/AKapex_Layout.mqh`: DPI-aware compact layout metrics.
  - `Chart/AKapex_ChartRenderer.mqh`: model-driven time/price POI renderer.
  - `Core/AKapex_UI_Manager.mqh`: panel view and dirty-state application.
  - `AKapex_DesignSystem.mqh`: public include entry point.

Data flow:

```text
market bars -> CAKapexPoiDetector -> CAKapexPoiRepository
                                      ↓
                              CAKapexAppState  ←  CAKapexController
                                      ↓
                              CAKapexUIManager  →  panel objects
                                      ↓
                              CAKapexChartRenderer  →  POI rectangles + labels
```

`AKapex.mq5` is a thin entry point. It forwards `OnInit`, `OnDeinit`, `OnTick`, `OnTimer`, and `OnChartEvent` to `CAKapexController`.

## Important integration notes

- This is a first working UI foundation, not the completed AKAPEX product interface.
- It uses native chart objects directly rather than `CAppDialog`. This keeps the initial overlay lightweight and self-contained. Standard Library dialog controls can be added later for dedicated dialog-style workflows.
- If the current EA already defines `OnChartEvent`, forward events to `CAKapexController::OnChartEvent` from the existing handler. Do not define duplicate event handlers in the same `.mq5` file.
- If the current EA already owns chart objects, keep its prefix separate from the AKAPEX prefix.
- Do not connect this demo to the execution engine. Keep UI actions separate from trade commands.
- Phase 1 is read-only: no `OrderSend`, `CTrade`, or position-management calls exist in the UI, domain, data, or controller layers.

## Verification status

- Compiled in MetaEditor 5.0.0.6380 (build 6380): **0 errors, 0 warnings**.
- Phase 2 runtime checked on a live demo chart: real detection reported 20 POIs, Source showed `Live detector`, the selected M1 order block was highlighted, and the chart rendered model-driven zones.
- Phase 3 runtime checked: `ATLAS 20`, bounded browser rows with `LIVE` tags, footer filters, selected-row marker, and the detail/lineage inspector.
- Phase 3.1 runtime checked: filter encapsulation, selection consistency, and semantic POI hierarchy. Owned object count at init: 80 before the navigation redesign.
- Phase 3.2 acceptance checked with real mouse input: full-row selection, filters, `Y` / `U`, EA removal and re-attach, and a narrow chart. Full results: `docs/design-system/PHASE3_2_ACCEPTANCE.md`.
- Phase 3.3 runtime checked: Home 2x2 grid, Back navigation, Settings, single-card Atlas without pagination, internal wheel scrolling, and 89 init objects after the redesign. Details: `docs/design-system/PHASE3_3_NAVIGATION.md`.
- Demo fallback remains available through `InpEnableRealDetection = false` or when required bars are missing.
- Remaining manual checks: DPI scales other than 175%, label-lane readability under heavy overlap, and the other resolution combinations in `docs/design-system/MT5_MANUAL_TESTS.md`.

The demo is intended for a test chart. Attach `AKapex` first; do not replace a production EA until the manual checklist passes.
