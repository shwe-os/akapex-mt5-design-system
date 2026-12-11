# AKapex MT5 Native Design System

A self-contained, native MQL5 design-system starter for MetaTrader 5.

**This demo does not trade.** It contains no `CTrade`, `OrderSend`, position modification, or execution code. The sample POIs are illustrative only and are not detected market structures.

## What is included

- Native MT5 chart-object UI (no browser, web server, DLL, or external GUI library).
- Dark and light themes, with the theme toggle in the footer.
- Compact fixed-density layout with small typography.
- Basic DPI-aware layout calculation.
- AKapex-owned chart-object registry and selective cleanup.
- Overview, Atlas, and Events tabs.
- Demonstration time/price overlays for all nine standard timeframes (M1, M5, M15, M30, H1, H4, D1, W1, MN1).
- Chart-resize handling through `CHARTEVENT_CHART_CHANGE`.
- Empty `OnTick()` by design: the UI does not redraw on every tick.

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
└── Include/AKapex/DesignSystem/...
```

## Use

- **OVERVIEW**: compact POI map summary — range, band count, anchor, and line style.
- **ATLAS**: shows the nine-timeframe POI map summary.
- **EVENTS**: shows a mock event sequence.
- **DARK/LIGHT**: compact footer button that switches the UI theme.
- The panel is always compact; there is no density control or duplicate platform information.

The chart overlays are demo POI bands for M1, M5, M15, M30, H1, H4, D1, W1, and MN1. They are visual examples only. They do not represent a valid SMC signal or trading recommendation.

## Architecture

- `Core/AKapex_ObjectRegistry.mqh`: tracks only objects created by this EA instance and deletes only those objects.
- `Theme/AKapex_Theme.mqh`: semantic colors for dark and light themes.
- `Layout/AKapex_Layout.mqh`: chart-size and DPI-aware layout metrics.
- `Chart/AKapex_ChartRenderer.mqh`: time/price-anchored chart overlays.
- `Core/AKapex_UI_Manager.mqh`: native chart UI, event routing, and rendering orchestration.
- `AKapex_DesignSystem.mqh`: public include entry point.

## Important integration notes

- This is a first working UI foundation, not the completed AKAPEX product interface.
- It uses native chart objects directly rather than `CAppDialog`. This keeps the initial overlay lightweight and self-contained. Standard Library dialog controls can be added later for dedicated dialog-style workflows.
- If the current EA already defines `OnChartEvent`, forward events to `CAKapexUIManager::OnChartEvent` from the existing handler. Do not define duplicate event handlers in the same `.mq5` file.
- If the current EA already owns chart objects, keep its prefix separate from the AKAPEX prefix.
- Do not connect this demo to the execution engine. Keep UI actions separate from trade commands.

## Verification status

- Compiled in MetaEditor 5.0.0.6380 (build 6380): **0 errors, 0 warnings**.
- Visually checked on a live demo chart at 150% Windows scaling: the compact panel renders without a header, the footer theme button is visible, the solid-outline POI bands render, and the panel stays above the POI layer.
- Remaining manual checks: click interaction, object cleanup after removal, and the other DPI/resolution combinations in `docs/design-system/MT5_MANUAL_TESTS.md`.

The demo is intended for a test chart. Attach `AKapex` first; do not replace a production EA until the manual checklist passes.
