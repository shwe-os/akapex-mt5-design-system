# AKAPEX Design System — MT5 Manual Test Checklist

Run this checklist in the actual MetaTrader 5 terminal after compiling the demo EA.

## Installation and compile

- [ ] Include folder copied to `<Data Folder>/MQL5/Include/AKapex/DesignSystem/`.
- [ ] Demo EA copied to `<Data Folder>/MQL5/Experts/`.
- [ ] MetaEditor compiles the demo EA with zero errors.
- [ ] No unexplained compiler warnings remain.

## Runtime

- [ ] Attach to a chart with sufficient history loaded.
- [ ] AKAPEX panel appears at the top-left of the chart.
- [ ] No duplicate symbol/timeframe/theme/demo labels are shown.
- [ ] Overview tab displays the compact POI map summary.
- [ ] Atlas tab displays the nine-timeframe POI summary.
- [ ] Events tab displays sample events.
- [ ] Footer theme button switches between Dark and Light.
- [ ] Panel stays in compact mode with the small typography.
- [ ] Chart shows solid-outline demo POI bands for M1, M5, M15, M30, H1, H4, D1, W1, and MN1.

## Chart lifecycle

- [ ] Resize chart; panel repositions and resizes.
- [ ] Switch timeframe; panel remains usable.
- [ ] Switch symbol; panel remains usable.
- [ ] Remove EA; only AKAPEX-owned objects are deleted.
- [ ] Manually draw a line or rectangle; remove EA; manual object remains.
- [ ] Reattach EA; objects are recreated without duplicates.

## Phase 2 engine

- [ ] `InpEnableRealDetection = true` produces live POIs on a symbol with sufficient H4/H1/M15 history.
- [ ] Overview Source reports `Live detector` when real POIs are present.
- [ ] Atlas counts report `live` when real POIs are present.
- [ ] Selected POI uses a thicker outline and `*` label suffix.
- [ ] Labels do not stack on top of one another in dense POI clusters.
- [ ] A new bar triggers detection; ticks between bar opens do not rebuild the UI.
- [ ] `InpEnableRealDetection = false` falls back to the demo repository.
- [ ] A symbol with insufficient history falls back to demo data.
- [ ] Touched/mitigated/invalidated states update on the timer without a full rescan.

## Phase 3 Atlas browser

- [ ] Atlas tab label shows the filtered POI count.
- [ ] Atlas rows show timeframe, type, status, and `LIVE` / `DEMO`.
- [ ] The selected POI is shown first with a `>` marker.
- [ ] `TF`, `DIR`, and `STAT` footer filters cycle correctly.
- [ ] Hotkeys `F`, `G`, `H`, and `R` work when the chart is focused.
- [ ] Clicking an Atlas row selects the POI and updates the inspector.
- [ ] Selecting a POI focuses the chart near its time.
- [ ] Inspector shows ID, symbol/timeframe, type, direction, status, price high/low/mid, and lineage.
- [ ] Inspector hides on Overview/Events or when no POI is selected.

## Visual quality

- [ ] Test chart widths around 1024, 1280, 1440, and 1920 pixels.
- [ ] Test Windows display scaling at 100%, 125%, 150%, and 200% where available.
- [ ] Confirm no controls overlap at the smallest supported chart size.
- [ ] Confirm text is readable at the selected density.
- [ ] Confirm chart price action remains visible.

## Safety and performance

- [ ] Confirm there is no `OrderSend`, `CTrade`, or position-management call in the demo EA or its includes.
- [ ] Confirm `OnTick()` does not trigger UI redraws.
- [ ] Confirm removing the EA leaves no AKAPEX objects behind.
- [ ] Confirm user-created chart objects are not removed.
- [ ] Observe CPU use and object count during an extended chart session.

Record MetaEditor build number, compile output, screenshots, and any defects found.

## Current compile record

- MetaEditor 5.0.0.6380 (build 6380).
- `AKapex.mq5`: 0 errors, 0 warnings.
- Runtime visual checks remain open.
